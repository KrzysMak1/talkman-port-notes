"""Run a built ARM32 vendor daemon (the very binary that goes on the phone) inside Unicorn.

libc/liblog imports are Python stubs, math imports come from the bionic libm.so of the same
build, the original Windows image is mmap'ed by the daemon itself at 0x400000, and a Python
generator plays the client on the daemon's SOCK_SEQPACKET loop. Offline only: the owner NVM is
read locally and never leaves this machine. No device access.
"""
import pathlib, re, struct, subprocess

from unicorn import Uc, UcError, UC_ARCH_ARM, UC_MODE_ARM, UC_HOOK_CODE, UC_HOOK_INTR, UC_HOOK_MEM_INVALID, UC_PROT_ALL
from unicorn.arm_const import *

W = pathlib.Path('$WORK')
A = W / 'android-19'
TOOLS = A / 'prebuilts/clang/host/linux-x86/clang-r416183b1/bin'
LIBM = A / 'out/target/product/talkman/system/lib/bootstrap/libm.so'
CAMETC = A / 'vendor/msft/talkman/proprietary/vendor/etc/camera'

FILES = {
    '/vendor/etc/camera/windows-iq-mapped.bin': CAMETC / 'windows-iq-mapped.bin',
    '/vendor/etc/camera/windows-rear.dcc': CAMETC / 'windows-rear.dcc',
    '/vendor/etc/camera/windows-front.dcc': CAMETC / 'windows-front.dcc',
    '/data/vendor/camera/windows-owner-parsed-nvm.bin': W / 'camera-resume-20261104/nvm/original-parsed-nvm.bin',
    '/data/vendor/camera/windows-owner-front-parsed-nvm.bin': W / 'camera-lsc-20261105/private/front-owner-parsed-nvm.bin',
}

BIN_BASE, LIBM_BASE = 0x10000000, 0x12000000
STUB, HEAP, STACK, STOP, DATA = 0x30000000, 0x40000000, 0x50000000, 0x60000000, 0x60010000
HEAP_SIZE = 0x08000000


def _run(*cmd):
    return subprocess.run([str(c) for c in cmd], capture_output=True, text=True, check=True).stdout


class Elf:
    def __init__(self, path):
        self.path = pathlib.Path(path)
        self.raw = self.path.read_bytes()
        ph = _run(TOOLS / 'llvm-readelf', '-lW', path)
        self.loads = [(int(m[1], 16), int(m[2], 16), int(m[3], 16), int(m[4], 16)) for m in re.finditer(
            r'^\s*LOAD\s+(0x\w+)\s+(0x\w+)\s+0x\w+\s+(0x\w+)\s+(0x\w+)', ph, re.M)]
        self.syms = {}
        for line in _run(TOOLS / 'llvm-readelf', '--dyn-syms', '-W', path).splitlines():
            f = line.split()
            if len(f) >= 8 and f[0].endswith(':') and f[0][:-1].isdigit():
                self.syms[int(f[0][:-1])] = (int(f[1], 16), f[3], f[6], f[7].split('@')[0])
        self.relocs = []
        for line in _run(TOOLS / 'llvm-readelf', '-rW', path).splitlines():
            f = line.split()
            if len(f) >= 3 and re.fullmatch(r'[0-9a-f]{8}', f[0]) and f[2].startswith('R_ARM_'):
                self.relocs.append((int(f[0], 16), f[2], int(f[1], 16) >> 8))
        sec = _run(TOOLS / 'llvm-readelf', '-SW', path)
        self.sections = {m[1]: (int(m[2], 16), int(m[3], 16)) for m in re.finditer(
            r'\]\s+(\S+)\s+\S+\s+([0-9a-f]+)\s+[0-9a-f]+\s+([0-9a-f]+)', sec)}
        self.entry = int(re.search(r'Entry point address:\s+(0x\w+)', _run(TOOLS / 'llvm-readelf', '-h', path))[1], 16)


class Stop(Exception):
    pass


class Daemon:
    def __init__(self, binary, front, props=None, files=None, script=None):
        self.front = front
        self.props = dict(props or {})
        self.files = dict(FILES)
        self.files.update(files or {})
        self.logs = []
        self.now_us = 1_000_000_000
        self.script = script
        self.written = {}
        self.handles = {}
        self.next_handle = 1
        self.live = {}            # heap pointer -> size
        self.freelist = {}
        self.heap_top = HEAP + 16
        self.errors = []
        u = self.u = Uc(UC_ARCH_ARM, UC_MODE_ARM)
        u.ctl_set_cpu_model(UC_CPU_ARM_CORTEX_A15)
        u.reg_write(UC_ARM_REG_C1_C0_2, u.reg_read(UC_ARM_REG_C1_C0_2) | (0xf << 20))
        u.reg_write(UC_ARM_REG_FPEXC, 0x40000000)
        u.mem_map(STUB, 0x10000)
        u.mem_map(HEAP, HEAP_SIZE)
        u.mem_map(STACK - 0x400000, 0x400000)
        u.mem_map(STOP, 0x20000)
        self.stubs = {}
        self.stub_names = {}
        self.data_top = DATA
        self.binary = Elf(binary)
        self.libm = Elf(LIBM)
        self._load(self.libm, LIBM_BASE)
        self.libm_exports = {n: LIBM_BASE + v for v, t, ndx, n in self.libm.syms.values()
                             if ndx != 'UND' and t == 'FUNC'}
        self._relocate(self.libm, LIBM_BASE, {})
        self._load(self.binary, BIN_BASE)
        self._relocate(self.binary, BIN_BASE, self.libm_exports)
        u.hook_add(UC_HOOK_CODE, self._stub_hook, begin=STUB, end=STUB + 0xffff)
        u.hook_add(UC_HOOK_MEM_INVALID, self._bad_memory)
        u.hook_add(UC_HOOK_INTR, self._syscall)

    # ---- loader ----
    def _load(self, elf, base):
        lo = min(v for o, v, fs, ms in elf.loads) & ~0xfff
        hi = (max(v + ms for o, v, fs, ms in elf.loads) + 0xfff) & ~0xfff
        self.u.mem_map(base + lo, hi - lo, UC_PROT_ALL)
        for off, vaddr, filesz, memsz in elf.loads:
            self.u.mem_write(base + vaddr, elf.raw[off:off + filesz])

    def _stub(self, name):
        if name not in self.stubs:
            a = STUB + 4 * len(self.stubs)
            self.u.mem_write(a, struct.pack('<I', 0xe12fff1e))   # bx lr
            self.stubs[name] = a
            self.stub_names[a] = name
        return self.stubs[name]

    def _object(self, name):
        a = self.data_top
        self.data_top += 16
        self.u.mem_write(a, struct.pack('<I', 0x5a17c0de if name == '__stack_chk_guard' else 0x100))
        return a

    def _relocate(self, elf, base, exports):
        objects = {}
        for offset, kind, index in elf.relocs:
            where = base + offset
            if kind == 'R_ARM_RELATIVE':
                self.w32(where, self.r32(where) + base)
                continue
            value, typ, ndx, name = elf.syms[index]
            if ndx != 'UND':
                target = base + value
            elif name in exports:
                target = exports[name]
            elif typ == 'OBJECT' or name in ('__stack_chk_guard', 'stderr', 'stdout'):
                objects.setdefault(name, self._object(name))
                target = objects[name]
            else:
                target = self._stub(name)
            if kind in ('R_ARM_GLOB_DAT', 'R_ARM_JUMP_SLOT'):
                self.w32(where, target)
            elif kind == 'R_ARM_ABS32':
                self.w32(where, target + self.r32(where))
            else:
                raise AssertionError('relocation ' + kind)

    # ---- memory ----
    def r32(self, a):
        return struct.unpack('<I', self.u.mem_read(a, 4))[0]

    def r8(self, a):
        return self.u.mem_read(a, 1)[0]

    def w32(self, a, v):
        self.u.mem_write(a, struct.pack('<I', v & 0xffffffff))

    def read(self, a, n):
        return bytes(self.u.mem_read(a, n))

    def cstr(self, a):
        out = b''
        while True:
            chunk = self.u.mem_read(a, 64 - (a & 63))
            if 0 in chunk:
                return out + bytes(chunk[:chunk.index(0)])
            out += bytes(chunk)
            a += len(chunk)

    def malloc(self, n, zero=True):
        size = (max(n, 1) + 15) & ~15
        if self.freelist.get(size):
            p = self.freelist[size].pop()
        else:
            p = self.heap_top
            self.heap_top += size + 16
            assert self.heap_top < HEAP + HEAP_SIZE, 'heap exhausted'
        self.live[p] = size
        if zero:
            self.u.mem_write(p, b'\0' * size)
        return p

    def free(self, p):
        if not p:
            return
        if p not in self.live:
            self.errors.append('invalid or double free %#x' % p)
            raise Stop()
        size = self.live.pop(p)
        self.u.mem_write(p, b'\xdd' * size)
        self.freelist.setdefault(size, []).append(p)

    # ---- call helpers ----
    def arg(self, i):
        if i < 4:
            return self.u.reg_read(UC_ARM_REG_R0 + i)
        return self.r32(self.u.reg_read(UC_ARM_REG_SP) + 4 * (i - 4))

    def _format(self, fmt, getw):
        out, i = [], 0
        state = [0]

        def word():
            v = getw(state[0])
            state[0] += 1
            return v

        def wide():
            if state[0] & 1:
                state[0] += 1
            lo = word()
            return lo | (word() << 32)
        for m in re.finditer(r'%([-+ #0]*)(\*|\d+)?(\.(?:\*|\d+))?(hh|h|ll|l|z)?([diuoxXcspfFeEgGa%])', fmt):
            out.append(fmt[i:m.start()])
            i = m.end()
            flags, width, prec, length, conv = m.groups()
            if conv == '%':
                out.append('%')
                continue
            width = str(word()) if width == '*' else (width or '')
            if prec == '.*':
                prec = '.' + str(word())
            spec = '%' + flags + width + (prec or '')
            if conv in 'fFeEgGa':
                out.append((spec + ('f' if conv == 'a' else conv)) % struct.unpack('<d', struct.pack('<Q', wide()))[0])
            elif conv == 's':
                p = word()
                out.append((spec + 's') % (self.cstr(p).decode('latin1') if p else '(null)'))
            elif conv == 'c':
                out.append(chr(word() & 255))
            elif conv == 'p':
                out.append('0x%x' % word())
            else:
                v = wide() if length == 'll' else word()
                bits = 64 if length == 'll' else 32
                if conv in 'di' and v >> (bits - 1):
                    v -= 1 << bits
                out.append((spec + ('d' if conv in 'iu' else conv)) % v)
        out.append(fmt[i:])
        return ''.join(out)

    def _bad_memory(self, u, access, address, size, value, data):
        self.errors.append('invalid memory access %#x size %d pc %#x lr %#x' % (
            address, size, u.reg_read(UC_ARM_REG_PC), u.reg_read(UC_ARM_REG_LR)))
        return False

    def _syscall(self, u, intno, data):
        nr = u.reg_read(UC_ARM_REG_R7)
        if intno == 2 and nr == 0xf0002:        # ARM cacheflush (__builtin___clear_cache)
            u.reg_write(UC_ARM_REG_R0, 0)
            return
        self.errors.append('unexpected syscall/interrupt %d r7=%#x' % (intno, nr))
        u.emu_stop()

    def _ret(self, v):
        self.u.reg_write(UC_ARM_REG_R0, v & 0xffffffff)

    def _stub_hook(self, u, address, size, data):
        name = self.stub_names.get(address)
        try:
            handler = getattr(self, 'f_' + name.lstrip('_'), None)
            if handler is None:
                raise AssertionError('unstubbed import ' + name)
            v = handler()
            if v is not None:
                self._ret(v)
        except Stop:
            u.emu_stop()
        except Exception as exc:
            self.errors.append('%s: %r' % (name, exc))
            u.emu_stop()

    # ---- libc ----
    def f_libc_init(self):
        main = self.arg(2)
        argv = [b'talkman-stock-awbd',
                (b'/data/vendor/camera/windows-awb-front.sock' if self.front else b'/data/vendor/camera/windows-awb-rear.sock'),
                b'%d' % self.front]
        table = self.malloc(64)
        for i, s in enumerate(argv):
            p = self.malloc(len(s) + 1)
            self.u.mem_write(p, s)
            self.w32(table + 4 * i, p)
        self.u.reg_write(UC_ARM_REG_LR, STOP)
        self.u.reg_write(UC_ARM_REG_R0, len(argv))
        self.u.reg_write(UC_ARM_REG_R1, table)
        self.u.reg_write(UC_ARM_REG_PC, main | 1)

    def f_memcpy(self):
        d, s, n = self.arg(0), self.arg(1), self.arg(2)
        if n:
            self.u.mem_write(d, self.read(s, n))
        return d

    f_memmove = f_memcpy
    f_aeabi_memcpy = f_memcpy

    def f_memset(self):
        d, c, n = self.arg(0), self.arg(1), self.arg(2)
        if n:
            self.u.mem_write(d, bytes([c & 255]) * n)
        return d

    def f_memcmp(self):
        a, b, n = self.read(self.arg(0), self.arg(2)), self.read(self.arg(1), self.arg(2)), 0
        return (a > b) - (a < b)

    def f_strlen(self):
        return len(self.cstr(self.arg(0)))

    def f_strnlen(self):
        return min(len(self.cstr(self.arg(0))), self.arg(1))

    def f_strcmp(self):
        a, b = self.cstr(self.arg(0)), self.cstr(self.arg(1))
        return (a > b) - (a < b)

    def f_strncmp(self):
        n = self.arg(2)
        a, b = self.cstr(self.arg(0))[:n], self.cstr(self.arg(1))[:n]
        return (a > b) - (a < b)

    def f_strncpy(self):
        d, n = self.arg(0), self.arg(2)
        s = self.cstr(self.arg(1))[:n]
        self.u.mem_write(d, s + b'\0' * (n - len(s)))
        return d

    def f_strcpy_chk(self):
        d = self.arg(0)
        self.u.mem_write(d, self.cstr(self.arg(1)) + b'\0')
        return d

    def f_atoi(self):
        return int(self.cstr(self.arg(0)) or b'0')

    def f_malloc(self):
        return self.malloc(self.arg(0))

    def f_calloc(self):
        return self.malloc(self.arg(0) * self.arg(1))

    def f_free(self):
        self.free(self.arg(0))

    def f_abort(self):
        self.errors.append('abort() lr=%#x' % self.u.reg_read(UC_ARM_REG_LR))
        raise Stop()

    def f_stack_chk_fail(self):
        self.errors.append('stack check failed')
        raise Stop()

    def f_errno(self):
        if not hasattr(self, 'errno_at'):
            self.errno_at = self.malloc(4)
        return self.errno_at

    def f_system_property_get(self):
        v = self.props.get(self.cstr(self.arg(0)).decode(), '').encode()
        self.u.mem_write(self.arg(1), v + b'\0')
        return len(v)

    def f_android_log_print(self):
        tag = self.cstr(self.arg(1)).decode('latin1')
        msg = self._format(self.cstr(self.arg(2)).decode('latin1'), lambda i: self.arg(3 + i))
        self.logs.append((tag, msg))
        return 0

    def f_printf(self):
        self.logs.append(('stdout', self._format(self.cstr(self.arg(0)).decode('latin1'), lambda i: self.arg(1 + i))))
        return 0

    def f_fprintf(self):
        self.logs.append(('stderr', self._format(self.cstr(self.arg(1)).decode('latin1'), lambda i: self.arg(2 + i))))
        return 0

    def f_vsnprintf(self):
        d, n, va = self.arg(0), self.arg(1), self.arg(3)
        s = self._format(self.cstr(self.arg(2)).decode('latin1'), lambda i: self.r32(va + 4 * i)).encode('latin1')
        if n:
            self.u.mem_write(d, s[:n - 1] + b'\0')
        return len(s)

    def f_clock_gettime(self):
        p = self.arg(1)
        self.w32(p, self.now_us // 1000000)
        self.w32(p + 4, (self.now_us % 1000000) * 1000)
        return 0

    # ---- files ----
    def _open(self, path):
        src = self.files.get(path)
        if src is None:
            return None
        data = src if isinstance(src, bytes) else pathlib.Path(src).read_bytes()
        h = self.next_handle
        self.next_handle += 1
        self.handles[h] = [data, 0, path]
        return h

    def f_fopen(self):
        h = self._open(self.cstr(self.arg(0)).decode())
        return 0 if h is None else 0x70000000 + h

    def _file(self, p):
        return self.handles[p - 0x70000000]

    def f_fread(self):
        d, size, n = self.arg(0), self.arg(1), self.arg(2)
        f = self._file(self.arg(3))
        chunk = f[0][f[1]:f[1] + size * n]
        f[1] += len(chunk)
        if chunk:
            self.u.mem_write(d, chunk)
        return len(chunk) // size

    def f_fgetc(self):
        f = self._file(self.arg(0))
        if f[1] >= len(f[0]):
            return -1
        f[1] += 1
        return f[0][f[1] - 1]

    def f_fseek(self):
        f = self._file(self.arg(0))
        off = self.arg(1)
        off -= (off >> 31) << 32
        f[1] = [0, f[1], len(f[0])][self.arg(2)] + off
        return 0

    def f_ftell(self):
        return self._file(self.arg(0))[1]

    def f_fclose(self):
        self.handles.pop(self.arg(0) - 0x70000000, None)
        return 0

    def f_open(self):
        path = self.cstr(self.arg(0)).decode()
        if self.arg(1) & 0o100:                 # O_CREAT: capture writes
            h = self.next_handle
            self.next_handle += 1
            self.handles[h] = [b'', 0, path]
            return 100 + h
        h = self._open(path)
        return -1 if h is None else 100 + h

    f_open_2 = f_open

    def f_fstat(self):
        h = self.handles[self.arg(0) - 100]
        p = self.arg(1)
        self.u.mem_write(p, b'\0' * 104)
        self.w32(p + 16, 0o100644)
        self.u.mem_write(p + 48, struct.pack('<Q', len(h[0])))
        return 0

    def f_read(self):
        fd, d, n = self.arg(0), self.arg(1), self.arg(2)
        h = self.handles[fd - 100]
        chunk = h[0][h[1]:h[1] + n]
        h[1] += len(chunk)
        if chunk:
            self.u.mem_write(d, chunk)
        return len(chunk)

    f_read_chk = f_read

    def f_pwrite(self):
        fd, s, n = self.arg(0), self.arg(1), self.arg(2)
        self.written[self.handles[fd - 100][2]] = self.read(s, n)
        return n

    def f_close(self):
        fd = self.arg(0)
        if fd >= 1000:
            self.closed.add(fd)
        else:
            self.handles.pop(fd - 100, None)
        return 0

    # ---- process/socket ----
    def f_mmap(self):
        hint, n = self.arg(0), (self.arg(1) + 0xfff) & ~0xfff
        assert hint == 0x400000, 'unexpected mmap'
        self.u.mem_map(hint, n, UC_PROT_ALL)
        for hook in getattr(self, 'on_image', []):
            hook(self)
        return hint

    def f_mprotect(self):
        return 0

    def f_munmap(self):
        return 0

    def f_setvbuf(self):
        return 0

    def f_geteuid(self):
        return 1006

    def f_getpid(self):
        return 42

    def f_setgid(self):
        return 0

    f_setuid = f_setgroups = f_setgid

    def f_socket(self):
        return 3

    def f_bind(self):
        return 0

    f_listen = f_unlink = f_umask_chk = f_bind

    def f_getsockopt(self):
        p = self.arg(3)
        self.u.mem_write(p, struct.pack('<III', 7, 0, 0))
        return 0

    def f_accept4(self):
        return self.pending_fd

    def f_poll(self):
        fds = self.arg(0)
        for i in range(9):
            self.u.mem_write(fds + 8 * i + 6, b'\0\0')
        try:
            action = self.script.send(self.reply)
        except StopIteration:
            self.finished = True
            raise Stop()
        self.reply = None
        kind, cid = action[0], action[1]
        fd = 1000 + cid
        if kind == 'connect':
            self.pending_fd = fd
            self.u.mem_write(fds + 6, struct.pack('<H', 1))
            return 1
        self.inbox[fd] = action[2] if kind == 'send' else b''
        for i in range(1, 9):
            if self.r32(fds + 8 * i) == fd:
                self.u.mem_write(fds + 8 * i + 6, struct.pack('<H', 1))
                return 1
        self.errors.append('client %d is not connected (closed by the daemon)' % cid)
        raise Stop()

    def f_recvfrom(self):
        fd, d, cap = self.arg(0), self.arg(1), self.arg(2)
        data = self.inbox.pop(fd)
        if data:
            self.u.mem_write(d, data[:cap])
        return len(data)

    def f_sendto(self):
        self.reply = self.read(self.arg(1), self.arg(2))
        return len(self.reply)

    f_sendto_chk = f_sendto

    # ---- run ----
    def run(self, script, timeout_insn=0):
        """script: generator yielding ('connect',id) | ('send',id,bytes) | ('close',id);
        the value of the yield expression is the daemon's reply to the previous action."""
        self.script = script
        self.reply = None
        self.inbox = {}
        self.closed = set()
        self.pending_fd = 0
        self.finished = False
        self.u.reg_write(UC_ARM_REG_SP, STACK - 0x100)
        entry = BIN_BASE + self.binary.entry
        # ELF entry (_start) calls __libc_init, which is stubbed to enter main directly.
        try:
            self.u.emu_start(entry, STOP, count=timeout_insn)
        except UcError as exc:
            self.errors.append('emulation: %s pc=%#x lr=%#x' % (
                exc, self.u.reg_read(UC_ARM_REG_PC), self.u.reg_read(UC_ARM_REG_LR)))
        if not self.finished:
            raise AssertionError('daemon stopped early: %s | log tail %s' % (self.errors, self.logs[-5:]))
        assert not self.errors, self.errors
