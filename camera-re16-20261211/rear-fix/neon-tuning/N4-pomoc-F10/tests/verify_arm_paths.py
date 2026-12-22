#!/usr/bin/env python3
"""
N4 (Neon) — Weryfikacja ścieżek Windows ARM (Unicorn, ścieżka A wg COMMON.md):
  1. Icaros.dll: InitializeShaders=0 vs InitializeShaders=1 oraz HasPipe("Analyzer_Gpu", 0/1)
  2. qccamavs8992.sys: GetExtendedPhotoMode (MaxHistoryFrames=8), SetExtendedPhotoMode,
     Set/GetExtendedPhotoTriggerTime, GetNumberOfExtBuffersRequired (1 / History+5)
  3. qccamisp8992.sys: VfeMgr::ZslFindNearestFrame (0x0040cb70) na ringu ZSL LUT
"""
import hashlib
import os
import struct
import sys
from pathlib import Path

WORK = Path('$WORK')
sys.path[:0] = [
    str(WORK / 'local-resources/pythonlib'),
    str(WORK / 'windows-rear-camera-20261030/pythonlib'),
    str(WORK / 'camera-re16-20261211/.pylib'),
    str(WORK / 'camera-parity-20261113/gamma'),
    str(WORK / 'windows-rear-camera-20261030/parser-port'),
]

import pefile
from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB, UC_HOOK_CODE, UC_HOOK_MEM_INVALID
from unicorn.arm_const import *
from icaros_decoder import Icaros


def sha256_short(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()[:16]


# ---------------------------------------------------------------------------
# 1. Icaros.dll: D3D11 shader compilation / prewarm paths
# ---------------------------------------------------------------------------
class IcarosD3DHarness(Icaros):
    """Rozszerza icaros_decoder.Icaros o atrapę D3D11CreateDevice zliczającą wywołania D3D11."""

    def __init__(self):
        super().__init__()
        self.bind_math_runtime()
        self.d3d_counts = {
            'D3D11CreateDevice': 0,
            'CreateBuffer': 0,
            'CreateTexture2D': 0,
            'CreateShaderResourceView': 0,
            'CreateUnorderedAccessView': 0,
            'CreateRenderTargetView': 0,
            'CreateInputLayout': 0,
            'CreateVertexShader': 0,
            'CreatePixelShader': 0,
            'CreateComputeShader': 0,
            'CreateSamplerState': 0,
            'DeviceOther': 0,
        }
        self.shader_sizes = {'VS': [], 'PS': [], 'CS': []}
        self._com_stubs = {}
        self._com_next = 0x71000000
        self.u.mem_map(0x71000000, 0x10000)
        self.u.hook_add(UC_HOOK_CODE, self._com_hook, begin=0x71000000, end=0x71010000)
        # TEB (TPIDRURW / c13_c0_2) dla __chkstk (0x10036158): [TEB+4]=StackBase, [TEB+8]=StackLimit
        self.teb = 0x72000000
        self.u.mem_map(self.teb, 0x1000)
        self.w32(self.teb + 4, 0x20100000)
        self.w32(self.teb + 8, 0x20000000)
        self.u.reg_write(UC_ARM_REG_CP_REG, (15, 0, 0, 13, 0, 0, 2, self.teb))
        self._device_obj = self._make_d3d_device()
        self._ctx_obj = self._make_com_obj('ID3D11DeviceContext', 120)

    def _reg_com_stub(self, fn):
        addr = self._com_next
        self._com_next += 4
        # BX LR (Thumb: 0x4770, NOP 0xbf00)
        self.u.mem_write(addr, b'\x70\x47\x00\xbf')
        self._com_stubs[addr] = fn
        return addr | 1

    def _com_hook(self, u, address, size, user_data):
        fn = self._com_stubs.get(address)
        if fn is not None:
            fn(u)

    def _make_com_obj(self, label, n_methods):
        obj = self.alloc(16)
        vtbl = self.alloc(n_methods * 4)
        self.w32(obj, vtbl)
        for i in range(n_methods):
            if i == 0:  # QueryInterface(this, riid, ppvObject)
                def _qi(u, self_obj=obj):
                    ppv = u.reg_read(UC_ARM_REG_R2)
                    if ppv:
                        self.w32(ppv, self_obj)
                    u.reg_write(UC_ARM_REG_R0, 0)
                stub = self._reg_com_stub(_qi)
            elif i in (1, 2):  # AddRef / Release
                stub = self._reg_com_stub(lambda u: u.reg_write(UC_ARM_REG_R0, 1))
            else:
                stub = self._reg_com_stub(lambda u: u.reg_write(UC_ARM_REG_R0, 0))
            self.w32(vtbl + i * 4, stub)
        return obj

    def _make_d3d_device(self):
        # ID3D11Device vtable indices (d3d11.h):
        # 0:QI, 1:AddRef, 2:Release, 3:CreateBuffer, 4:CreateTexture1D, 5:CreateTexture2D,
        # 6:CreateTexture3D, 7:CreateShaderResourceView, 8:CreateUnorderedAccessView,
        # 9:CreateRenderTargetView, 10:CreateDepthStencilView, 11:CreateInputLayout,
        # 12:CreateVertexShader, 13:CreateGeometryShader, 14:CreateGeometryShaderWithStreamOutput,
        # 15:CreatePixelShader, 16:CreateHullShader, 17:CreateDomainShader,
        # 18:CreateComputeShader, 19:CreateClassLinkage, 20:CreateBlendState,
        # 21:CreateDepthStencilState, 22:CreateRasterizerState, 23:CreateSamplerState
        obj = self.alloc(16)
        vtbl = self.alloc(64 * 4)
        self.w32(obj, vtbl)

        def ret_ok_out(key, out_arg_idx, shader_tag=None):
            def handler(u):
                self.d3d_counts[key] += 1
                if shader_tag is not None:
                    # (this, pShaderBytecode, BytecodeLength, pClassLinkage, ppShader)
                    blen = u.reg_read(UC_ARM_REG_R2)
                    self.shader_sizes[shader_tag].append(blen)
                if out_arg_idx < 4:
                    out_ptr = u.reg_read([UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3][out_arg_idx])
                else:
                    sp = u.reg_read(UC_ARM_REG_SP)
                    out_ptr = self.r32(sp + (out_arg_idx - 4) * 4)
                if out_ptr:
                    dummy = self._make_com_obj(key, 16)
                    self.w32(out_ptr, dummy)
                u.reg_write(UC_ARM_REG_R0, 0)
            return handler

        def get_immediate_ctx(u):
            pp = u.reg_read(UC_ARM_REG_R1)
            if pp:
                self.w32(pp, self._ctx_obj)
            u.reg_write(UC_ARM_REG_R0, 0)

        def check_format_support(u):
            # (this, Format, pFormatSupport)
            p = u.reg_read(UC_ARM_REG_R2)
            if p:
                self.w32(p, 0xffffffff)
            u.reg_write(UC_ARM_REG_R0, 0)

        def get_feature_level(u):
            u.reg_write(UC_ARM_REG_R0, 0xb000)  # D3D_FEATURE_LEVEL_11_0

        for i in range(64):
            if i == 0:
                def _dev_qi(u, self_obj=obj):
                    ppv = u.reg_read(UC_ARM_REG_R2)
                    if ppv:
                        self.w32(ppv, self_obj)
                    u.reg_write(UC_ARM_REG_R0, 0)
                fn = _dev_qi
            elif i in (1, 2):
                fn = lambda u: u.reg_write(UC_ARM_REG_R0, 1)
            elif i == 3:
                fn = ret_ok_out('CreateBuffer', 3)
            elif i == 5:
                fn = ret_ok_out('CreateTexture2D', 3)
            elif i == 7:
                fn = ret_ok_out('CreateShaderResourceView', 3)
            elif i == 8:
                fn = ret_ok_out('CreateUnorderedAccessView', 3)
            elif i == 9:
                fn = ret_ok_out('CreateRenderTargetView', 3)
            elif i == 11:
                fn = ret_ok_out('CreateInputLayout', 5)
            elif i == 12:
                fn = ret_ok_out('CreateVertexShader', 4, 'VS')
            elif i == 15:
                fn = ret_ok_out('CreatePixelShader', 4, 'PS')
            elif i == 18:
                fn = ret_ok_out('CreateComputeShader', 4, 'CS')
            elif i == 23:
                fn = ret_ok_out('CreateSamplerState', 2)
            elif i == 29:
                fn = check_format_support
            elif i == 37:
                fn = get_feature_level
            elif i == 40:
                fn = get_immediate_ctx
            else:
                def _other(u, idx=i):
                    self.d3d_counts['DeviceOther'] += 1
                    u.reg_write(UC_ARM_REG_R0, 0)
                fn = _other
            self.w32(vtbl + i * 4, self._reg_com_stub(fn))
        return obj

    def _import(self, u, address, size, user_data):
        spec = self.imports.get(address)
        if spec is None:
            return
        module, name = spec
        if name == 'D3D11CreateDevice':
            self.stats[name] += 1
            self.d3d_counts['D3D11CreateDevice'] += 1
            sp = u.reg_read(UC_ARM_REG_SP)
            pp_dev = self.r32(sp + 3 * 4)
            p_fl = self.r32(sp + 4 * 4)
            pp_ctx = self.r32(sp + 5 * 4)
            if pp_dev:
                self.w32(pp_dev, self._device_obj)
            if p_fl:
                self.w32(p_fl, 0xb000)
            if pp_ctx:
                self.w32(pp_ctx, self._ctx_obj)
            u.reg_write(UC_ARM_REG_R0, 0)
            return
        if name == 'InitializeCriticalSectionEx':
            self.stats[name] += 1
            import threading
            r0 = u.reg_read(UC_ARM_REG_R0)
            self.critical_sections[r0] = dict(lock=threading.RLock(), depth=0, owner=None)
            u.reg_write(UC_ARM_REG_R0, 1)
            return
        if name in ('GetCurrentThread', 'SetThreadPriority'):
            self.stats[name] += 1
            u.reg_write(UC_ARM_REG_R0, 0xfffffffe if name == 'GetCurrentThread' else 1)
            return
        if name in ('QueryPerformanceFrequency', 'QueryPerformanceCounter'):
            self.stats[name] += 1
            p = u.reg_read(UC_ARM_REG_R0)
            if p:
                self.u.mem_write(p, struct.pack('<Q', 19200000))
            u.reg_write(UC_ARM_REG_R0, 1)
            return
        return super()._import(u, address, size, user_data)

    def cstr(self, s: str) -> int:
        b = s.encode('ascii') + b'\x00'
        p = self.alloc(len(b))
        self.u.mem_write(p, b)
        return p

    def build_config_pool(self, init_device: int, init_shaders: int) -> int:
        pool = self.call(0x100bb7e0)
        assert pool
        p_cfg = self.alloc(4)
        p_gpu = self.alloc(4)
        assert self.call(0x100bba90, pool, self.cstr('Arc.Config'), p_cfg) == 0
        cfg = self.r32(p_cfg)
        assert self.call(0x100bfe0c, cfg, self.cstr('ThreadPriority'), 1) == 0
        assert self.call(0x100bba90, pool, self.cstr('Arc.GpuAlgPipe'), p_gpu) == 0
        gpu = self.r32(p_gpu)
        assert self.call(0x100bfdb8, gpu, self.cstr('InitializeDevice'), init_device) == 0
        assert self.call(0x100bfdb8, gpu, self.cstr('InitializeShaders'), init_shaders) == 0
        return pool


def run_icaros_tests():
    icaros_path = WORK / 'w10m-emulator-20261214/inputs/windows-user-pipeline/Icaros.dll'
    print(f'=== [TEST 1] Icaros.dll (ARM, sha256={sha256_short(icaros_path)}) ===')

    # 1A + 1B: Windows LumiaDeviceMFT 2-stage flow (InitializeShaders=0 -> HasPipe("Analyzer_Gpu", 0) -> HasPipe("Analyzer_Gpu", 1))
    h1 = IcarosD3DHarness()
    p_eng = h1.alloc(4)
    assert h1.call(0x100b7964, p_eng) == 0
    eng = h1.r32(p_eng)
    pool0 = h1.build_config_pool(init_device=1, init_shaders=0)
    rc_init0 = h1.call(0x100b7c98, eng, pool0)
    c_after_init0 = dict(h1.d3d_counts)
    print(f'  [1A] Initialize(InitDevice=1, InitShaders=0): rc={rc_init0} | D3D11CreateDevice={c_after_init0["D3D11CreateDevice"]} VS={c_after_init0["CreateVertexShader"]} PS={c_after_init0["CreatePixelShader"]} CS={c_after_init0["CreateComputeShader"]}')
    assert rc_init0 == 0
    assert c_after_init0['D3D11CreateDevice'] == 1
    assert c_after_init0['CreateVertexShader'] == 0
    assert c_after_init0['CreatePixelShader'] == 0
    assert c_after_init0['CreateComputeShader'] == 0

    pipe_name = h1.cstr('Analyzer_Gpu')
    rc_has0 = h1.call(0x100b7f4c, eng, pipe_name, 0)
    c_after_has0 = dict(h1.d3d_counts)
    print(f'  [1A+] HasPipe("Analyzer_Gpu", aInitPipe=0):   rc={rc_has0} | VS={c_after_has0["CreateVertexShader"]} PS={c_after_has0["CreatePixelShader"]} CS={c_after_has0["CreateComputeShader"]}')
    assert rc_has0 == 0 and c_after_has0['CreateVertexShader'] == 0 and c_after_has0['CreatePixelShader'] == 0

    # Stage 2: LumiaDeviceMFT::InitializeShaders -> HasPipe("Analyzer_Gpu", 1)
    rc_has1 = h1.call(0x100b7f4c, eng, pipe_name, 1)
    c_after_has1 = dict(h1.d3d_counts)
    tot_1b = c_after_has1['CreateVertexShader'] + c_after_has1['CreatePixelShader'] + c_after_has1['CreateComputeShader']
    print(f'  [1B] HasPipe("Analyzer_Gpu", aInitPipe=1):    rc={rc_has1} | VS={c_after_has1["CreateVertexShader"]} PS={c_after_has1["CreatePixelShader"]} CS={c_after_has1["CreateComputeShader"]} (total={tot_1b})')
    assert rc_has1 == 0 and tot_1b > 0

    # Ponowne HasPipe("Analyzer_Gpu", 1) — sprawdzenie cache potoku w ARCFramework::InitializePipe (0x100c5c80)
    rc_has1_again = h1.call(0x100b7f4c, eng, pipe_name, 1)
    c_after_again = dict(h1.d3d_counts)
    delta_again = (c_after_again['CreateVertexShader'] - c_after_has1['CreateVertexShader']) + \
                  (c_after_again['CreatePixelShader'] - c_after_has1['CreatePixelShader']) + \
                  (c_after_again['CreateComputeShader'] - c_after_has1['CreateComputeShader'])
    print(f'  [1B+] HasPipe("Analyzer_Gpu", 1) 2nd call:    rc={rc_has1_again} | delta_shaders={delta_again} (cached in ARCFramework)')
    assert rc_has1_again == 0 and delta_again == 0

    # [1B++] Sprawdzenie dodatkowego potoku (CaptureConfirmation_Gpu na osobnej instancji z InitShaders=0)
    h1c = IcarosD3DHarness()
    p_eng1c = h1c.alloc(4)
    assert h1c.call(0x100b7964, p_eng1c) == 0
    eng1c = h1c.r32(p_eng1c)
    assert h1c.call(0x100b7c98, eng1c, h1c.build_config_pool(1, 0)) == 0
    rc_cc = h1c.call(0x100b7f4c, eng1c, h1c.cstr('CaptureConfirmation_Gpu'), 1)
    c_cc = dict(h1c.d3d_counts)
    print(f'  [1B++] HasPipe("CaptureConfirmation_Gpu", 1): rc={rc_cc} | VS={c_cc["CreateVertexShader"]} PS={c_cc["CreatePixelShader"]} CS={c_cc["CreateComputeShader"]}')

    # 1C: Nasz obecny port (test_hdr_framework.c: InitializeDevice=1, InitializeShaders=1)
    h2 = IcarosD3DHarness()
    p_eng2 = h2.alloc(4)
    assert h2.call(0x100b7964, p_eng2) == 0
    eng2 = h2.r32(p_eng2)
    pool1 = h2.build_config_pool(init_device=1, init_shaders=1)
    rc_init1 = h2.call(0x100b7c98, eng2, pool1)
    c_init1 = dict(h2.d3d_counts)
    tot_1c = c_init1['CreateVertexShader'] + c_init1['CreatePixelShader'] + c_init1['CreateComputeShader']
    print(f'  [1C] Initialize(InitDevice=1, InitShaders=1): rc={rc_init1} | D3D11CreateDevice={c_init1["D3D11CreateDevice"]} VS={c_init1["CreateVertexShader"]} PS={c_init1["CreatePixelShader"]} CS={c_init1["CreateComputeShader"]} (total={tot_1c})')
    assert rc_init1 == 0 and tot_1c > 0
    print('  PASS TEST 1 (Icaros.dll)')


# ---------------------------------------------------------------------------
# 2. qccamavs8992.sys: PhotoMode (MaxHistoryFrames=8), PhotoTriggerTime, ExtBuffers
# ---------------------------------------------------------------------------
class MiniArmDriver:
    def __init__(self, path: Path):
        self.path = path
        self.pe = pefile.PE(str(path))
        self.base = self.pe.OPTIONAL_HEADER.ImageBase
        self.u = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
        self.u.ctl_set_cpu_model(UC_CPU_ARM_CORTEX_A15)
        img = self.pe.get_memory_mapped_image()
        sz = (len(img) + 4095) & ~4095
        self.u.mem_map(self.base, sz)
        self.u.mem_write(self.base, img)
        self.stack = 0x20000000
        self.u.mem_map(self.stack, 0x20000)
        self.heap = 0x30000000
        self.heap_next = self.heap
        self.u.mem_map(self.heap, 0x400000)
        self.stub_base = 0x70000000
        self.stub_next = self.stub_base
        self.u.mem_map(self.stub_base, 0x10000)
        self.stubs = {}
        self.u.hook_add(UC_HOOK_CODE, self._on_stub, begin=self.stub_base, end=self.stub_base + 0x10000)
        self.sentinel = 0x7000f000
        self.u.mem_write(self.sentinel, b'\x00\xbf\x00\xbf')
        self._patch_imports()

    def alloc(self, n, zero=True):
        p = (self.heap_next + 7) & ~7
        self.heap_next = p + n
        if zero:
            self.u.mem_write(p, b'\x00' * n)
        return p

    def w32(self, a, v):
        self.u.mem_write(a, struct.pack('<I', v & 0xffffffff))

    def r32(self, a):
        return struct.unpack('<I', self.u.mem_read(a, 4))[0]

    def w64(self, a, v):
        self.u.mem_write(a, struct.pack('<Q', v & 0xffffffffffffffff))

    def r64(self, a):
        return struct.unpack('<Q', self.u.mem_read(a, 8))[0]

    def _patch_imports(self):
        if not hasattr(self.pe, 'DIRECTORY_ENTRY_IMPORT'):
            return
        for ent in self.pe.DIRECTORY_ENTRY_IMPORT:
            mod = ent.dll.decode('ascii', 'ignore')
            for imp in ent.imports:
                name = imp.name.decode('ascii', 'ignore') if imp.name else f'ord_{imp.ordinal}'
                addr = self.stub_next
                self.stub_next += 4
                self.u.mem_write(addr, b'\x70\x47\x00\xbf')  # BX LR
                self.stubs[addr] = (mod, name)
                self.w32(imp.address, addr | 1)

    def _on_stub(self, u, address, size, user_data):
        spec = self.stubs.get(address)
        if not spec:
            return
        mod, name = spec
        # Minimalne stuby KS/WDM (bez logowania WPP/ETW)
        if name in ('KsGetFilterFromIrp', 'KsFilterGetFirstChildPin', 'KsGenerateEvents'):
            u.reg_write(UC_ARM_REG_R0, 0)
            return
        if name in ('DbgPrintEx', 'WmiTraceMessage', 'KeGetCurrentIrql', 'ExFreePoolWithTag', 'ExFreePool'):
            u.reg_write(UC_ARM_REG_R0, 0)
            return
        if name == 'ExAllocatePoolWithTag':
            sz = u.reg_read(UC_ARM_REG_R1)
            u.reg_write(UC_ARM_REG_R0, self.alloc(sz if sz else 16))
            return
        if name in ('_vsnprintf', '_vsnprintf_s', 'RtlStringCbVPrintfA'):
            u.reg_write(UC_ARM_REG_R0, 0)
            return
        raise RuntimeError(f'Unhandled import {mod}!{name} lr=0x{u.reg_read(UC_ARM_REG_LR):x}')

    def call(self, addr, *args, max_ins=50000):
        sp = self.stack + 0x18000
        if len(args) > 4:
            for i, val in enumerate(args[4:]):
                self.w32(sp + i * 4, val)
        for i, reg in enumerate([UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3]):
            self.u.reg_write(reg, (args[i] if i < len(args) else 0) & 0xffffffff)
        self.u.reg_write(UC_ARM_REG_SP, sp)
        self.u.reg_write(UC_ARM_REG_LR, self.sentinel | 1)
        self.u.emu_start(addr | 1, self.sentinel, count=max_ins)
        return self.u.reg_read(UC_ARM_REG_R0)


def run_avs_tests():
    avs_path = WORK / 'local-resources/extracted/windows-camera-audio/qccamavs8992.sys'
    print(f'=== [TEST 2] qccamavs8992.sys (ARM, sha256={sha256_short(avs_path)}) ===')
    d = MiniArmDriver(avs_path)

    # Pobierz GUID KSPROPERTYSETID_ExtendedCameraControl z DAT_00446130
    guid = bytes(d.u.mem_read(0x00446130, 16))

    # Obiekt CCaptureFilter (0x1000 B) + fake IRP (0x80 B) + IO_STACK_LOCATION (0x40 B)
    flt = d.alloc(0x1000)
    irp = d.alloc(0x80)
    iosl = d.alloc(0x40)
    d.w32(irp + 0x60, iosl)  # CurrentStackLocation

    # [2A] GetExtendedPhotoMode (0x004ab57c), property id = 0, outbuf = 0x30 B
    ksprop = d.alloc(24)
    d.u.mem_write(ksprop, guid)
    d.w32(ksprop + 16, 0)  # KSPROPERTY_CAMERACONTROL_EXTENDED_PHOTOMODE
    d.w32(iosl + 8, 0x30)  # OutputBufferLength = 48
    outbuf = d.alloc(0x30)
    d.w32(outbuf + 4, 1)   # PinId = 1 (StillPin)
    rc = d.call(0x004ab57c, flt, irp, ksprop, outbuf)
    caps_lo, caps_hi = d.r32(outbuf + 24), d.r32(outbuf + 28)
    req_hist, max_hist = d.r32(outbuf + 32), d.r32(outbuf + 36)
    print(f'  [2A] GetExtendedPhotoMode (0x004ab57c): rc=0x{rc:08x} MaxHistoryFrames={max_hist} RequestedHistoryFrames={req_hist} Capabilities=0x{caps_hi:08x}_{caps_lo:08x}')
    assert rc == 0 and max_hist == 8 and caps_hi == 0x80000000 and caps_lo == 1

    # [2B] SetExtendedPhotoMode (0x004ab66c): RequestedHistoryFrames=5 (<=8) -> OK; 9 (>8) -> STATUS_NOT_SUPPORTED (0xC00000BB)
    inbuf = d.alloc(0x30)
    d.w32(inbuf + 0, 1)            # Version = 1
    d.w32(inbuf + 4, 1)            # PinId = 1
    d.w32(inbuf + 8, 0x30)         # Size = 48
    d.w32(inbuf + 16, 1)           # Flags = SEQUENCE (1)
    d.w32(inbuf + 20, 0)
    d.w32(inbuf + 28, 0x80000000)  # Capability bit 63 (ASYNC)
    d.w32(inbuf + 32, 5)           # RequestedHistoryFrames = 5
    d.w32(inbuf + 36, 8)           # MaxHistoryFrames = 8
    d.w32(inbuf + 40, 0)           # SubMode = 0
    rc_ok = d.call(0x004ab66c, flt, irp, ksprop, inbuf)
    stored_hist = d.r32(flt + 0xc0)
    d.w32(inbuf + 32, 9)           # RequestedHistoryFrames = 9 (> 8)
    rc_bad = d.call(0x004ab66c, flt, irp, ksprop, inbuf)
    print(f'  [2B] SetExtendedPhotoMode (0x004ab66c): req=5 -> rc=0x{rc_ok:08x} filter+0xc0={stored_hist} | req=9 -> rc=0x{rc_bad:08x} (STATUS_NOT_SUPPORTED)')
    assert rc_ok == 0 and stored_hist == 5 and rc_bad == 0xc00000bb

    # [2C] SetExtendedPhotoTriggerTime (0x004abf44) & GetExtendedPhotoTriggerTime (0x004abe68)
    d.w32(ksprop + 16, 3)          # KSPROPERTY_CAMERACONTROL_EXTENDED_PHOTOTRIGGERTIME
    d.w32(iosl + 8, 0x28)          # 40 B
    trig_in = d.alloc(0x28)
    d.w32(trig_in + 16, 1)         # Flags = 1 (timestamp valid)
    d.w32(trig_in + 20, 0)
    test_ts = 0x000000174876e800   # 100 000 000 000 (10 s w 100 ns)
    d.w64(trig_in + 0x20, test_ts)
    rc_st = d.call(0x004abf44, flt, irp, ksprop, trig_in)
    trig_out = d.alloc(0x28)
    rc_gt = d.call(0x004abe68, flt, irp, ksprop, trig_out)
    got_ts = d.r64(trig_out + 0x20)
    print(f'  [2C] Set/GetExtendedPhotoTriggerTime (0x004abf44/0x004abe68): set=0x{rc_st:x} get=0x{rc_gt:x} stored=0x{d.r64(flt+0x1c0):x} readback=0x{got_ts:x}')
    assert rc_st == 0 and rc_gt == 0 and got_ts == test_ts

    # [2D] GetWarmStartCapability (0x004ac4c8) na StillPin (pin=1)
    d.w32(ksprop + 16, 4)          # KSPROPERTY_CAMERACONTROL_EXTENDED_WARMSTART
    d.w32(iosl + 8, 0x28)
    ws_out = d.alloc(0x28)
    d.w32(ws_out + 4, 1)           # PinId = 1 (StillPin)
    d.u.mem_write(flt + 0x1c8 + 1, b'\x01')
    rc_ws = d.call(0x004ac4c8, flt, irp, ksprop, ws_out)
    print(f'  [2D] GetWarmStartCapability (0x004ac4c8, pin=1): rc=0x{rc_ws:08x} flags={d.r32(ws_out+16)} caps=0x{d.r32(ws_out+28):08x}_{d.r32(ws_out+24):08x}')
    assert rc_ws == 0 and d.r32(ws_out + 16) == 1 and d.r32(ws_out + 28) == 0x80000000

    # [2E] CStillPin::GetNumberOfExtBuffersRequired (0x004b3e54)
    pin = d.alloc(0x100)
    d.w32(pin + 0x5c, flt)
    # Single still (PhotoMode=0)
    d.w64(flt + 0xb0, 0)
    n_single = d.call(0x004b3e54, pin)
    # PhotoSequence (PhotoMode=1), VPS=0, History=0 / 5 / 8
    d.w64(flt + 0xb0, 1)
    d.u.mem_write(flt + 0xc4, b'\x00')
    d.w32(flt + 0xc0, 0); n_ps0 = d.call(0x004b3e54, pin)
    d.w32(flt + 0xc0, 5); n_ps5 = d.call(0x004b3e54, pin)
    d.w32(flt + 0xc0, 8); n_ps8 = d.call(0x004b3e54, pin)
    print(f'  [2E] GetNumberOfExtBuffersRequired (0x004b3e54): single={n_single}, PS(hist=0)={n_ps0}, PS(hist=5)={n_ps5}, PS(hist=8)={n_ps8}')
    assert (n_single, n_ps0, n_ps5, n_ps8) == (1, 5, 10, 13)
    print('  PASS TEST 2 (qccamavs8992.sys)')


# ---------------------------------------------------------------------------
# 3. qccamisp8992.sys: ZSL LUT timestamp matching (0x0040cb70)
# ---------------------------------------------------------------------------
def run_isp_tests():
    isp_path = WORK / 'local-resources/extracted/windows-camera-audio/qccamisp8992.sys'
    print(f'=== [TEST 3] qccamisp8992.sys (ARM, sha256={sha256_short(isp_path)}) ===')
    d = MiniArmDriver(isp_path)
    # ZSL context wskazany przez DAT_00458978; rekord LUT ma stride 0xf48, timestamp @ +0x20080
    ctx = d.alloc(0x30000)
    d.w32(0x00458978, ctx)
    # Wypełnij 8 slotów LUT (indeksy 0..7) co 33,3333 ms = 333333 jednostek 100 ns, od T0 = 10 000 000
    t0 = 10_000_000
    step = 333_333
    idx_arr = d.alloc(12 * 4)
    for i in range(8):
        d.w32(idx_arr + i * 4, i)
        d.w64(ctx + i * 0xf48 + 0x20080, t0 + i * step)

    # Przypadek A: shutter trigger na klatce 7, lag = 100 ms (100 * 10000 = 1 000 000 jednostek 100 ns) -> powinien wybrać klatkę 4 (3*33.33ms = 100ms wstecz)
    capture_ts = t0 + 7 * step
    target_a = capture_ts - 100 * 10000
    d.call(0x0040cb70, 8, idx_arr, target_a & 0xffffffff, (target_a >> 32) & 0xffffffff)
    picked_a = d.r32(ctx + 0x1ffb0)

    # Przypadek B: dokładne trafienie w klatkę 2
    target_b = t0 + 2 * step
    d.call(0x0040cb70, 8, idx_arr, target_b & 0xffffffff, (target_b >> 32) & 0xffffffff)
    picked_b = d.r32(ctx + 0x1ffb0)

    # Przypadek C: lekko przesunięty timestamp między klatką 5 i 6 (bliżej 6)
    target_c = t0 + 5 * step + 250_000
    d.call(0x0040cb70, 8, idx_arr, target_c & 0xffffffff, (target_c >> 32) & 0xffffffff)
    picked_c = d.r32(ctx + 0x1ffb0)

    print(f'  [3A] ZslFindNearestFrame (0x0040cb70): lag=100ms -> idx={picked_a} (expected 4); exact@2 -> idx={picked_b}; near6 -> idx={picked_c}')
    assert (picked_a, picked_b, picked_c) == (4, 2, 6)
    print('  PASS TEST 3 (qccamisp8992.sys)')


if __name__ == '__main__':
    run_icaros_tests()
    run_avs_tests()
    run_isp_tests()
    print('ALL ARM VERIFICATION TESTS PASSED')
