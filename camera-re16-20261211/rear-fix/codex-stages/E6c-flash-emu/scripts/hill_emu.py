#!/usr/bin/env python3
"""hill_emu.py - E6b: emulacja (Unicorn, Thumb-2) funkcji qccamflash8992.sys (Windows 10 Mobile, Lumia 950)
dla sterownika lampy Hill (ID 0x16, adres 8-bit 0x60).

Wlasne narzedzie badawcze: wczytuje ORYGINALNY plik .sys z MainOS (tylko do odczytu, SHA-256 sprawdzane) i wykonuje jego kod.
Funkcje zalezne od jadra/I2C/zegara sa zastapione atrapami (HOOKS), a kazde zapisy do rejestrow ukladu Hill sa rejestrowane.
Nie kopiuje kodu Microsoft do repozytorium - tylko uruchamia lokalna kopie i zapisuje WARTOSCI (rejestry, tabele).
"""
import hashlib, struct, sys
from pathlib import Path
import pefile
from unicorn import *
from unicorn.arm_const import *

SYS_SHA256 = '33d5fd3cb455b2c8392904f0dfc4da3c5486eda144ba9e7540157b085272a379'
HERE = Path(__file__).resolve().parent
SYS_PATH = HERE.parent / 'inputs' / 'qccamflash8992.sys'
BASE = 0x400000
STACK, STACK_SZ = 0x50000000, 0x100000
HEAP = 0x60000000
STOP = 0x70000000

# adresy funkcji / danych (VA) - wyniki dekompilacji Ghidra + dezasemblacji
F = dict(
    log=0x403930, i2c_read=0x405888, i2c_write=0x4059c8, i2c_burst=0x405958, delay=0x404198, systime=0x403b7c,
    fuel=0x4095a8, platform=0x404228, assert_=0x40e748, hwinit=0x404c3c, regread=0x42fdd8, palloc=0x403bf0, pfree=0x403c58,
    hill_torch=0x409a00, hill_setflash=0x409b10, calc_chan=0x40859c, budget=0x40967c, limits=0x408504,
    chan_scale=0x4086b8, reg6bits=0x4087dc, tcode=0x408450, pulse_norm=0x408474, thermal=0x406b1c, storage=0x406c9c,
    validate_generic=0x40756c, nvm_read=0x408878, nvm_expand=0x4089f4, nvm_default=0x408dec, dfc_name=0x408fd4,
    hill_info=0x409dc0, dispatch=0x4053a4, commit=0x405b34, queue=0x405aac, measure=0x409480, b_init=0x409370,
    b_reset=0x4092d4,
)
D = dict(  # dane (VA)
    addr60=0x4449f7, b_ptr=0x444790, fault=0x444795, cached=0x44478a, cur_a=0x444797, cur_b=0x444794, cur_c=0x44478b,
    hist=0x444cc0, hist_idx=0x43d0d5, hist_full=0x4447a0, nvm_default_flag=0x444796, nvm=0x444aa0, nvm_exp_ptr=0x444798,
    chiptype=0x444c14, slot_torch=0x444970, slot_setflash=0x444974, cookie=0x43d004, fmflag=0x444788,
)


class HillEmu:
    def __init__(self, platform_class=0x14, log=False):
        data = SYS_PATH.read_bytes()
        assert hashlib.sha256(data).hexdigest() == SYS_SHA256, 'zly plik qccamflash8992.sys'
        pe = pefile.PE(data=data)
        img = pe.get_memory_mapped_image()
        self.uc = uc = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
        uc.ctl_set_cpu_model(UC_CPU_ARM_CORTEX_A15)
        uc.reg_write(UC_ARM_REG_C1_C0_2, 0xf00000)
        uc.reg_write(UC_ARM_REG_FPEXC, 0x40000000)
        uc.mem_map(BASE, pe.OPTIONAL_HEADER.SizeOfImage)
        uc.mem_write(BASE, img)
        uc.mem_map(STACK, STACK_SZ)
        uc.mem_map(HEAP, 0x1000000)
        uc.mem_map(STOP, 0x1000)
        uc.mem_write(STOP, b'\x70\x47')
        self.heap_ptr = HEAP + 0x1000
        self.platform_class = platform_class       # wynik 0x404228 (0x14 = MSM8992 wg tablicy 0xfb)
        self.log_on = log
        self.logs = []
        self.writes = []            # zapisy I2C: (reg, val)
        self.reads = []
        self.regs = {}              # model rejestrow ukladu (odczyt)
        self.nvm_bytes = None       # 64 B NVM ukladu (odczyt stronami)
        self.now100ns = 1_000_000_000
        self.fuel_samples = []
        self.fuel_i = 0
        self.hits = {}
        self.iat = {}
        self._patch_iat(pe)
        self._install_hooks()

    def _patch_iat(self, pe):
        # importy jadra (ntoskrnl/WDF): kazdy wpis IAT -> atrapa 'bx lr' zwracajaca 0 i zapisujaca nazwe
        k = 0
        for m in getattr(pe, 'DIRECTORY_ENTRY_IMPORT', []):
            for i in m.imports:
                a = STOP + 0x800 + 16 * k; k += 1
                name = i.name.decode() if i.name else '#%d' % i.ordinal
                self.uc.mem_write(a, b'\x70\x47')
                self.uc.mem_write(i.address, struct.pack('<I', a | 1))
                self.iat[a] = name

    # --- pamiec
    def r8(self, a): return self.uc.mem_read(a, 1)[0]
    def r32(self, a): return struct.unpack('<I', bytes(self.uc.mem_read(a, 4)))[0]
    def w8(self, a, v): self.uc.mem_write(a, bytes([v & 0xff]))
    def w32(self, a, v): self.uc.mem_write(a, struct.pack('<I', v & 0xffffffff))
    def cstr(self, a, n=200):
        b = bytes(self.uc.mem_read(a, n)); return b.split(b'\0')[0].decode('latin1')
    def alloc(self, n):
        p = self.heap_ptr; self.heap_ptr += (n + 15) & ~15; return p

    # --- hooki
    def _install_hooks(self):
        uc = self.uc
        stubs = {
            F['log']: self._h_log, F['i2c_read']: self._h_i2c_read, F['i2c_write']: self._h_i2c_write,
            F['i2c_burst']: self._h_i2c_burst, F['delay']: self._h_ret0, F['systime']: self._h_time,
            F['fuel']: self._h_fuel, F['platform']: self._h_platform, F['assert_']: self._h_assert,
            F['hwinit']: self._h_one, F['regread']: self._h_ret0, F['palloc']: self._h_alloc, F['pfree']: self._h_ret0,
        }
        self.stubs = stubs
        for a in stubs:
            uc.mem_write(a, b'\x70\x47')                # bx lr (hook zadziala przed wykonaniem)
        # E6c: hooki tylko na adresach atrap (poprzednio hook na kazdej instrukcji = ~100x wolniej)
        for a in stubs:
            uc.hook_add(UC_HOOK_CODE, self._code_hook, begin=a, end=a)
        for a in self.iat:
            uc.hook_add(UC_HOOK_CODE, self._code_hook, begin=a, end=a)

    def _code_hook(self, uc, addr, size, ud):
        if addr in self.iat:
            nm = self.iat[addr]
            if nm == '__chkstk':                       # ARM Windows: R4 = slowa -> bajty
                uc.reg_write(UC_ARM_REG_R4, (uc.reg_read(UC_ARM_REG_R4) * 4) & 0xffffffff); return
            self.logs.append('IMPORT ' + nm); uc.reg_write(UC_ARM_REG_R0, 0); return
        h = self.stubs.get(addr)
        if h:
            self.hits[addr] = self.hits.get(addr, 0) + 1
            r = h(uc)
            if r is not None:
                uc.reg_write(UC_ARM_REG_R0, r & 0xffffffff)

    def _h_ret0(self, uc): return 0
    def _h_one(self, uc): return 1
    def _h_alloc(self, uc):
        n = uc.reg_read(UC_ARM_REG_R1); return self.alloc(max(n, 16) + 64)
    def _h_assert(self, uc):
        self.logs.append('ASSERT 0x40e748'); return 0
    def _h_log(self, uc):
        s = self.cstr(uc.reg_read(UC_ARM_REG_R1))
        self.logs.append(s)
        if self.log_on: print('  [log]', s)
        return 0
    def _h_platform(self, uc): return self.platform_class
    def _h_time(self, uc):
        p = uc.reg_read(UC_ARM_REG_R0)
        self.w32(p, self.now100ns & 0xffffffff); self.w32(p + 4, self.now100ns >> 32)
        return 1
    def _h_fuel(self, uc):
        # 0x4095a8: pomiar baterii (IRP do fuel gauge) -> dopisuje probke do historii DAT_00444cc0 (mA obciazenia)
        if self.fuel_i < len(self.fuel_samples):
            v = self.fuel_samples[self.fuel_i]; self.fuel_i += 1
        else:
            v = 0
        idx = (self.r8(D['hist_idx']) + 1)
        if idx > 0x13: idx = 0
        self.w8(D['hist_idx'], idx)
        self.w32(D['hist'] + 4 * idx, v if -10000 <= v <= 10000 else 0)
        if idx == 0x13: self.w8(D['hist_full'], 1)
        return 0
    def _h_i2c_read(self, uc):
        reg, outp = uc.reg_read(UC_ARM_REG_R1), uc.reg_read(UC_ARM_REG_R2)
        v = self.regs.get(reg, 0)
        self.reads.append((reg, v)); self.w8(outp, v)
        return 1
    def _h_i2c_write(self, uc):
        reg, val = uc.reg_read(UC_ARM_REG_R1), uc.reg_read(UC_ARM_REG_R2) & 0xff
        self.writes.append((reg, val)); self.regs[reg] = val
        return 1
    def _h_i2c_burst(self, uc):
        # (addr, reg_start, dest, count) - strona NVM: model zwraca kolejne 16 B ostatnio wybranej strony
        start, dest, cnt = uc.reg_read(UC_ARM_REG_R1), uc.reg_read(UC_ARM_REG_R2), uc.reg_read(UC_ARM_REG_R3)
        lo = self.regs.get(0x0a, 0)
        base = lo - 0x10                                   # E6c: rejestr 0x0a = adres poczatku strony 0x10/0x20/0x30/0x40 -> bajty NVM 0..63
        data = bytes((self.nvm_bytes[base + i] if self.nvm_bytes and 0 <= base + i < len(self.nvm_bytes) else 0) for i in range(cnt))
        self.uc.mem_write(dest, data)
        return 1

    # --- wywolanie funkcji
    def call(self, addr, args=(), max_insn=2_000_000):
        uc = self.uc
        sp = STACK + STACK_SZ - 0x1000
        stack_args = list(args[4:])
        sp -= 4 * len(stack_args)
        sp &= ~7
        for i, v in enumerate(stack_args):
            self.w32(sp + 4 * i, v)
        for i, r in enumerate((UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3)):
            uc.reg_write(r, (args[i] if i < len(args) else 0) & 0xffffffff)
        uc.reg_write(UC_ARM_REG_SP, sp)
        uc.reg_write(UC_ARM_REG_LR, STOP | 1)
        try:
            uc.emu_start(addr | 1, STOP, count=max_insn)
        except UcError as ex:
            raise RuntimeError(f'emulacja: {ex} PC=0x{uc.reg_read(UC_ARM_REG_PC):x} LR=0x{uc.reg_read(UC_ARM_REG_LR):x}')
        pc = uc.reg_read(UC_ARM_REG_PC) & ~1
        if pc != STOP:
            # E6c: PRZYCZYNA bledu E6b - emu_start(count=N) konczy sie CICHO po N instrukcjach.
            raise RuntimeError(f'limit instrukcji ({max_insn}) wyczerpany, funkcja 0x{addr:x} nie zakonczona (PC=0x{pc:x})')
        return uc.reg_read(UC_ARM_REG_R0)

    def call_raw(self, addr, args=(), max_insn=2_000_000):
        return self.call(addr, args, max_insn)

    # --- inicjalizacja stanu sterownika
    def init_state(self, b_currents_mA=(1000, 1000, 1000), module_regs=None):
        """Ustawia stan jak po starcie: adres ukladu 0x60, magazyn konfiguracji (domyslny), wskaznik struktury 'B' z pradami mA."""
        self.w8(D['addr60'], 0x60)
        self.call(F['storage'], (0, 0x2b, self.alloc(4)))          # domyslne wartosci magazynu (case 0x2b)
        self.set_b_currents(b_currents_mA)
        self.w8(D['hist_idx'], 0xff)                                # DAT_0043d0d5 == -1 -> sciezka "brak historii"
        self.w32(D['chiptype'], 0xfb)                               # id SoC (MSM8992 = 251 -> klasa 0x14)
        if module_regs: self.regs.update(module_regs)

    def set_b_currents(self, mA):
        """Struktura 'B' (rozmiar 0xac): +0x98 -> kanal C(reg04), +0x9c -> kanal A(reg02), +0xa0 -> kanal B(reg03) [mA]."""
        if not self.r32(D['b_ptr']):
            p = self.alloc(0xac); self.w32(D['b_ptr'], p)
        p = self.r32(D['b_ptr'])
        a, b, c = mA                                                # a->reg02, b->reg03, c->reg04
        self.w32(p + 0x9c, a); self.w32(p + 0xa0, b); self.w32(p + 0x98, c)

    def storage_get(self, idx):
        buf = self.alloc(4); self.call(F['storage'], (1, idx, buf)); return self.r8(buf)
    def storage_put(self, idx, val):
        buf = self.alloc(4); self.w8(buf, val); self.call(F['storage'], (0, idx, buf))


if __name__ == '__main__':
    e = HillEmu(log=True)
    e.init_state()
    print('OK', hex(e.r32(D['b_ptr'])))


def b_solve(e, rg, bg, max_insn=400_000_000):
    """Wywoluje 0x42dcfc (B algorithm, krok 'preflash'): s0=rg, s1=bg, r0=struktura B. Zwraca (mA_reg02, mA_reg03, mA_reg04, f_a4, f_a8)."""
    uc = e.uc
    uc.reg_write(UC_ARM_REG_S0, struct.unpack('<I', struct.pack('<f', rg))[0])
    uc.reg_write(UC_ARM_REG_S1, struct.unpack('<I', struct.pack('<f', bg))[0])
    bp = e.r32(D['b_ptr'])
    e.call_raw(0x42dcfc, (bp,), max_insn)
    f = lambda o: struct.unpack('<f', struct.pack('<I', e.r32(bp + o)))[0]
    return (e.r32(bp + 0x9c), e.r32(bp + 0xa0), e.r32(bp + 0x98), f(0xa4), f(0xa8))
