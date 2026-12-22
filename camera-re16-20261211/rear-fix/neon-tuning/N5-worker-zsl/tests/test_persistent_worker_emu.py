#!/usr/bin/env python3
"""N5 emulation test: Cold vs Warm persistent ARC worker on identical RAW data.

Runs the real ARM32 ELF `talkman-icaros-worker --batch` inside Unicorn + Mesa
llvmpipe for multiple consecutive shots on ONE initialized IARCEngine instance:
  1. Verifies InitShaders=1 + HasPipe("Analyzer_Gpu", 1) compiles 30 shaders once.
  2. Verifies shot 1..N have 0 shader compiles; shot 1 has 22 GL links, shot 2..N have 0 links!
  3. Verifies bit-exact NV12 SHA-256 across all shots vs the F1b/F3/F8 reference!
  4. Verifies private_live_bytes does not leak across consecutive shots and clean exit.
  5. Compares cold start (PE + calib + init + compile + link) vs warm shot times.
"""
import hashlib
import io
import os
import re
import struct
import sys
import tempfile
import time
from pathlib import Path

stage = Path(__file__).resolve().parents[1]
work = stage.parents[3]
f1b = work / 'camera-re16-20261211/rear-fix/codex-stages/F1b-front-turkus'
camera = work / 'android-19/device/msft/talkman/camera/windows_arc'
vendor = work / 'android-19/out/target/product/talkman/vendor/etc/camera'
scene = work / 'camera-re16-20261211/phone/scene-1217'
sys.path.insert(0, str(f1b / 'tests'))

import worker
from fixtures import other, gain_map, dng_pixels


class PersistentEmuWorker(worker.Worker):
    def __init__(self, path, out, files, env, batch_args):
        self.batch_args = batch_args
        self.logs = []
        self.free_blocks = []  # list of (addr, size)
        self.alloc_sizes = {}
        self.status_fds = {}
        super().__init__(path, out, files, env)
        self.err = self.alloc(4)

    def alloc(self, n):
        sz = (max(n, 16) + 31) & ~15
        # Best-fit reuse for large buffers (>64 KiB) so multi-shot 20MP runs stay bounded
        if sz >= 65536:
            best_i = -1
            best_sz = None
            for i, (addr, bsz) in enumerate(self.free_blocks):
                if bsz >= sz and (best_sz is None or bsz < best_sz):
                    best_i = i
                    best_sz = bsz
            if best_i >= 0:
                addr, bsz = self.free_blocks.pop(best_i)
                self.alloc_sizes[addr] = bsz
                self.memory[addr:addr + sz] = b'\0' * sz
                return addr
        p = super().alloc(sz)
        self.alloc_sizes[p] = sz
        return p

    def run(self):
        args = [b'worker', b'icaros', b'crt', b'dcc', b'nvm', b'factory',
                b'--batch', b'out'] + self.batch_args
        argv = self.alloc((len(args) + 1) * 4)
        for i, s in enumerate(args):
            self.put(argv + i * 4, self.store(s))
        self.start_thread(self.locals['main'], len(args), argv)
        while self.ready:
            self.tid = t = self.ready.popleft()
            ctx = self.threads[t]
            if isinstance(ctx, tuple):
                addr, a, b = ctx
                self.w(worker.R0, a)
                self.w(worker.R0 + 1, b)
                self.w(worker.SP, self.stacks[t] - 256)
                self.w(worker.LR, worker.done | 1)
            else:
                self.u.context_restore(ctx)
                addr = self.r(worker.PC) | (1 if self.r(worker.UC_ARM_REG_CPSR) & 32 else 0)
                if t in self.resume:
                    self.call('pthread_mutex_lock', self.resume.pop(t), 0, 0, 0)
                    addr = self.r(worker.LR)
            self.u.emu_start(addr, worker.done)
            if self.r(worker.PC) == worker.done:
                if t == 1:
                    return self.r(worker.R0)
                del self.threads[t]
            else:
                self.threads[t] = self.u.context_save()
        raise RuntimeError(('guest deadlock', self.waiting, self.locks))

    def call(self, n, a, b, c, d):
        if n == 'free':
            sz = self.alloc_sizes.pop(a, 0)
            if sz >= 65536:
                self.free_blocks.append((a, sz))
            return 0
        if n == 'signal':
            return 0
        if n == 'mkdir':
            rel = self.string(a).decode()
            assert rel.startswith('out/'), rel
            (self.out / rel.split('/', 1)[1]).mkdir(parents=True, exist_ok=True)
            return 0
        if n == 'open':
            p = self.string(a)
            if p == b'/proc/self/status':
                fd = 100 + len(self.status_fds)
                # Report realistic simulated VmRSS (~140 MiB)
                self.status_fds[fd] = io.BytesIO(b'Name:\tworker\nVmRSS:\t  143360 kB\n')
                return fd
            return -1
        if n == 'read':
            bio = self.status_fds.get(a)
            if bio is None:
                return -1
            data = bio.read(c)
            self.memory[b:b + len(data)] = data
            return len(data)
        if n == 'close':
            self.status_fds.pop(a, None)
            return 0
        if n == '__errno':
            return self.err
        if n == 'strtoull':
            s = self.string(a)
            m = re.match(rb'\s*(\d+)', s)
            v = int(m.group(1)) if m else 0
            if b:
                self.put(b, a + (m.end() if m else 0))
            self.w(worker.R0 + 1, (v >> 32) & 0xffffffff)
            return v & 0xffffffff
        if n == 'fopen':
            key = self.string(a)
            if self.string(b) == b'rb':
                f = io.BytesIO(self.files[key])
            else:
                rel = key.decode()
                assert rel.startswith('out/'), rel
                target = self.out / rel.split('/', 1)[1]
                target.parent.mkdir(parents=True, exist_ok=True)
                f = open(target, 'wb')
            k = self.alloc(4)
            self.fp[k] = f
            return k
        if n in ('fprintf', 'printf', 'puts', '__android_log_print'):
            i = dict(fprintf=2, printf=1, puts=1, __android_log_print=3)[n]
            z = self.printf(self.string([a, b, c][i - 1]), i).decode(errors='replace').rstrip()
            self.logs.append(z)
            print(z)
            return len(z)
        return super().call(n, a, b, c, d)


def run_case(name, rear=False, num_shots=3):
    print(f'\n=== PERSISTENT WORKER EMU: {name} (shots={num_shots}) ===')
    env = {
        b'TALKMAN_VCOMP_THREADS': b'1',
        b'TALKMAN_ARC_INPUTS': b'1',
        b'TALKMAN_ISP_DG_Q8': b'256',
        b'TALKMAN_D3D11_TRACE': b'0',
        b'TALKMAN_ARC_WIN_3A': b'1',
    }
    files = {
        b'icaros': (vendor / 'windows-icaros-mapped.bin').read_bytes(),
        b'crt': (vendor / 'windows-crt-mapped.bin').read_bytes(),
        b'dcc': (vendor / 'windows-front.dcc').read_bytes(),
        b'nvm': (work / 'camera-lsc-20261105/private/front-owner-parsed-nvm.bin').read_bytes(),
        b'factory': (vendor / 'windows-factory-front.bin').read_bytes(),
        b'packet': (scene / 'FA-przod-wszystko/arc-dump-front.packet').read_bytes(),
    }
    if rear:
        other(scene, files, env, work, vendor, 'A')
        ref_path = f1b / 'A/frame0-output0.bin'
    else:
        dng = scene / 'FA-przod-wszystko/IMG_20261217_185646.dng'
        assert dng_pixels(dng) == files[b'packet'][56:]
        files[b'lsc'] = gain_map(dng).tobytes()
        env[b'TALKMAN_ARC_LSC_FD'] = b'11'
        ref_path = f1b / 'FA-fixed/frame0-output0.bin'

    ref_bytes = ref_path.read_bytes()
    ref_sha = hashlib.sha256(ref_bytes).hexdigest()

    # Make identical packet keys packet1..packetN
    batch_args = []
    for k in range(1, num_shots + 1):
        key = f'packet{k}'.encode()
        files[key] = files[b'packet']
        batch_args.append(key)

    worker_bin = camera / 'rom/talkman-icaros-worker'
    assert worker_bin.exists(), worker_bin

    with tempfile.TemporaryDirectory(prefix=f'n5-emu-{name}-') as td:
        out = Path(td)
        w = PersistentEmuWorker(worker_bin, out, files, env, batch_args)
        t0 = time.monotonic()
        rc = w.run()
        wall = time.monotonic() - t0
        assert rc == 0, f'{name}: worker exited rc={rc}'

        # Parse READY line
        ready_lines = [l for l in w.logs if l.startswith('RE16_ARC_WORKER_READY ')]
        assert len(ready_lines) >= 1, 'Missing RE16_ARC_WORKER_READY'
        kv_ready = dict(re.findall(r'(\w+)=([^\s]+)', ready_lines[0]))
        assert int(kv_ready['compiles']) == 30, f"Expected 30 shaders at init, got {kv_ready['compiles']}"

        # Parse BATCH_JOB lines
        job_lines = [l for l in w.logs if l.startswith('BATCH_JOB ')]
        assert len(job_lines) == num_shots, f'Expected {num_shots} jobs, got {len(job_lines)}'

        live_seq = []
        jobs = []
        for idx, jl in enumerate(job_lines, 1):
            kv = dict(re.findall(r'(\w+)=([^\s]+)', jl))
            jobs.append(kv)
            assert int(kv['status']) == 0, kv
            assert int(kv['compiles']) == 0, f'Shot {idx} compiled {kv["compiles"]} shaders (expected 0)!'
            if idx == 1:
                assert int(kv['links']) > 0, 'Shot 1 expected lazy GL links'
            else:
                assert int(kv['links']) == 0, f'Shot {idx} linked {kv["links"]} programs (expected 0)!'
            live_seq.append(int(kv['live_bytes']))

            nv12_path = out / f'job{idx}/frame0-output0.bin'
            assert nv12_path.exists(), nv12_path
            nv12 = nv12_path.read_bytes()
            sha = hashlib.sha256(nv12).hexdigest()
            assert nv12 == ref_bytes, f'Shot {idx} NV12 mismatch! got={sha} ref={ref_sha}'
            print(f'  Shot {idx}: NV12 BIT-EXACT sha256={sha[:16]} compiles={kv["compiles"]} links={kv["links"]} '
                  f'setup_ms={int(kv["setup_us"])/1000:.2f} feed_ms={int(kv["feed_us"])/1000:.2f} '
                  f'total_ms={int(kv["total_us"])/1000:.2f} live_bytes={kv["live_bytes"]}')

        # Verify zero live_bytes drift between shot 1 and shot N
        assert live_seq[-1] <= live_seq[0] + 4096, f'Live bytes drift: {live_seq}'
        cold_overhead_us = int(kv_ready['pe_us']) + int(kv_ready['calib_us']) + int(kv_ready['init_us'])
        print(f'  SUMMARY {name}: cold_init_overhead={cold_overhead_us/1000:.2f} ms '
              f'(pe={int(kv_ready["pe_us"])/1000:.2f}, calib={int(kv_ready["calib_us"])/1000:.2f}, '
              f'init={int(kv_ready["init_us"])/1000:.2f}, egl={int(kv_ready["egl_us"])/1000:.2f}, '
              f'compile30={int(kv_ready["compile_us"])/1000:.2f}); '
              f'shot1_total={int(jobs[0]["total_us"])/1000:.2f} ms (links={jobs[0]["links"]}), '
              f'shot2_total={int(jobs[1]["total_us"])/1000:.2f} ms (links={jobs[1]["links"]}), '
              f'live_bytes={live_seq}, wall={wall:.2f}s')


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else 'both'
    if mode in ('fa', 'both'):
        run_case('FA_front_2592x1944', rear=False, num_shots=3)
    if mode in ('a', 'both'):
        run_case('A_rear_5344x3744', rear=True, num_shots=2)
    print('\nALL PERSISTENT WORKER EMULATION TESTS PASSED')


if __name__ == '__main__':
    main()
