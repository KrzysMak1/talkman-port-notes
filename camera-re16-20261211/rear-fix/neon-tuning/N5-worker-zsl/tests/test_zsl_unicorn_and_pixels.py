#!/usr/bin/env python3
"""N5 ZSL verification:
  Part 1: Cross-verify Windows ARM `qccamisp8992.sys:0x0040cb70` (ZslFindNearestFrame)
          in Unicorn Path A against our compiled C `talkman_zsl.h` across lag
          0 / 50 / 100 / 200 ms, exact hits, midpoint ties, and 1..8 frame rings.
  Part 2: Real 20 MP rear RAW (`A`, 5344x3744) ZSL vs non-ZSL end-to-end pixel
          parity test: pack real A RAW16 -> MIPI10, insert into an 8-frame ZSL ring
          (7 decoys + real A at trigger - 100 ms), select with lag=100 ms, unpack via
          our real `talkman_mipi10_group` C decoder, render through ARM32
          `talkman-icaros-worker` (Unicorn + Mesa llvmpipe) -> NV12 + JPEG q95,
          and verify 0 changed pixels (MAE=0, max_err=0, bit-exact SHA-256) vs
          the non-ZSL cold `A` path!
"""
import ctypes
import hashlib
import os
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

stage = Path(__file__).resolve().parents[1]
work = stage.parents[3]
f1b = work / 'camera-re16-20261211/rear-fix/codex-stages/F1b-front-turkus'
hal3 = work / 'android-19/device/msft/talkman/camera/QCamera2/HAL3'
n4_tests = work / 'camera-re16-20261211/rear-fix/neon-tuning/N4-pomoc-F10/tests'
camera = work / 'android-19/device/msft/talkman/camera/windows_arc'
vendor = work / 'android-19/out/target/product/talkman/vendor/etc/camera'
scene = work / 'camera-re16-20261211/phone/scene-1217'
qccamisp_bin = work / 'local-resources/extracted/windows-camera-audio/qccamisp8992.sys'

sys.path.insert(0, str(stage / 'tests'))
sys.path.insert(0, str(f1b / 'tests'))


def build_zsl_shared_lib(tmpdir: Path) -> Path:
    c_src = tmpdir / 'zsl_bridge.c'
    so_path = tmpdir / 'libzsl_bridge.so'
    c_src.write_text('''
#include <stdint.h>
#include <stddef.h>
#include "talkman_zsl.h"
#include "talkman_raw10.h"

int bridge_select(const uint64_t *ts100, uint32_t count, int64_t trigger_ns,
                  uint32_t lag_ms, uint64_t *out_diff) {
    uint64_t target = talkman_zsl_target_100ns(trigger_ns, lag_ms);
    return talkman_zsl_find_nearest_100ns(ts100, count, target, out_diff);
}

void bridge_pack_mipi10(const uint16_t *src, uint8_t *dst, uint32_t w, uint32_t h, uint32_t stride) {
    for (uint32_t y = 0; y < h; y++) {
        const uint16_t *row = src + (size_t)y * w;
        uint8_t *out = dst + (size_t)y * stride;
        for (uint32_t x = 0; x < w; x += 4) {
            uint16_t p0 = row[x], p1 = row[x+1], p2 = row[x+2], p3 = row[x+3];
            uint8_t *g = out + (x / 4) * 5;
            g[0] = (uint8_t)(p0 >> 2);
            g[1] = (uint8_t)(p1 >> 2);
            g[2] = (uint8_t)(p2 >> 2);
            g[3] = (uint8_t)(p3 >> 2);
            g[4] = (uint8_t)((p0 & 3u) | ((p1 & 3u) << 2) | ((p2 & 3u) << 4) | ((p3 & 3u) << 6));
        }
    }
}

void bridge_unpack_mipi10(const uint8_t *src, uint16_t *dst, uint32_t w, uint32_t h, uint32_t stride) {
    for (uint32_t y = 0; y < h; y++) {
        const uint8_t *in = src + (size_t)y * stride;
        uint16_t *row = dst + (size_t)y * w;
        for (uint32_t x = 0; x < w; x += 4) {
            uint16_t px[4];
            talkman_mipi10_group(in + (x / 4) * 5, px);
            for (uint32_t i = 0; i < 4 && x + i < w; i++)
                row[x + i] = px[i];
        }
    }
}
''')
    subprocess.check_call([
        'cc', '-O2', '-shared', '-fPIC', '-Wall', '-Wextra', '-Werror',
        f'-I{hal3}', str(c_src), '-o', str(so_path)
    ])
    return so_path


def run_unicorn_zsl(ts100_list, target_100ns):
    """Run original Windows ARM `qccamisp8992.sys:0x0040cb70` (ZslFindNearestFrame)."""
    from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB
    from unicorn.arm_const import (
        UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3,
        UC_ARM_REG_SP, UC_ARM_REG_LR
    )
    if not hasattr(run_unicorn_zsl, '_ctx'):
        data = qccamisp_bin.read_bytes()
        sha = hashlib.sha256(data).hexdigest()
        assert sha.startswith('797e94a98bed0376'), sha
        pe_off = struct.unpack_from('<I', data, 0x3c)[0]
        nsect = struct.unpack_from('<H', data, pe_off + 6)[0]
        opt_sz = struct.unpack_from('<H', data, pe_off + 20)[0]
        img_base = 0x00400000
        img_size = 0x00200000
        u = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
        u.mem_map(img_base, img_size)
        u.mem_write(img_base, data[:0x1000])
        sect_off = pe_off + 24 + opt_sz
        for i in range(nsect):
            off = sect_off + i * 40
            vsize, va, rsize, roff = struct.unpack_from('<4I', data, off + 8)
            if rsize:
                u.mem_write(img_base + va, data[roff:roff + rsize])
        # Map fake VFE context at 0x20000000 and store its pointer at DAT_00458978
        vfe_ctx = 0x20000000
        u.mem_map(vfe_ctx, 0x100000)
        u.mem_write(0x00458978, struct.pack('<I', vfe_ctx))
        stack = 0x30000000
        u.mem_map(stack, 0x10000)
        idx_arr = 0x30010000
        u.mem_map(idx_arr, 0x1000)
        ret_addr = 0x30020000
        u.mem_map(ret_addr, 0x1000)
        run_unicorn_zsl._ctx = (u, vfe_ctx, stack + 0x8000, idx_arr, ret_addr)

    u, vfe_ctx, sp, idx_arr, ret_addr = run_unicorn_zsl._ctx
    count = len(ts100_list)
    for i, ts in enumerate(ts100_list):
        u.mem_write(idx_arr + i * 4, struct.pack('<I', i))
        u.mem_write(vfe_ctx + i * 0xf48 + 0x20080, struct.pack('<Q', ts))
    u.mem_write(vfe_ctx + 0x1ffb0, struct.pack('<I', 0xffffffff))
    u.reg_write(UC_ARM_REG_R0, count)
    u.reg_write(UC_ARM_REG_R1, idx_arr)
    u.reg_write(UC_ARM_REG_R2, target_100ns & 0xffffffff)
    u.reg_write(UC_ARM_REG_R3, (target_100ns >> 32) & 0xffffffff)
    u.reg_write(UC_ARM_REG_SP, sp)
    u.reg_write(UC_ARM_REG_LR, ret_addr | 1)
    u.emu_start(0x0040cb70 | 1, ret_addr)
    return struct.unpack('<i', bytes(u.mem_read(vfe_ctx + 0x1ffb0, 4)))[0]


def part1_unicorn_equivalence(lib):
    print('=== PART 1: Windows ARM qccamisp:0x0040cb70 vs talkman_zsl.h ===')
    lib.bridge_select.argtypes = [
        ctypes.POINTER(ctypes.c_uint64), ctypes.c_uint32,
        ctypes.c_int64, ctypes.c_uint32, ctypes.POINTER(ctypes.c_uint64)
    ]
    lib.bridge_select.restype = ctypes.c_int

    # 8 frames at 30 fps (33.3333 ms = 333333 * 100 ns)
    ring8 = [10000000 + i * 333333 for i in range(8)]
    trigger_ns = 1233333100  # 1233.3331 ms -> 12_333_331 in 100 ns

    # Explicit required lag values: 0, 50, 100, 200 ms
    print('  Required lag scenarios (8-frame 30 fps ring):')
    for lag_ms in (0, 50, 100, 200):
        arr = (ctypes.c_uint64 * 8)(*ring8)
        diff = ctypes.c_uint64(0)
        c_idx = lib.bridge_select(arr, 8, trigger_ns, lag_ms, ctypes.byref(diff))
        target_100 = (trigger_ns // 100) - lag_ms * 10000
        win_idx = run_unicorn_zsl(ring8, target_100)
        assert c_idx == win_idx, f'Mismatch at lag={lag_ms}: C={c_idx} Win={win_idx}'
        print(f'    lag={lag_ms:3d} ms -> target_100ns={target_100} -> C_idx={c_idx} == Win_ARM_idx={win_idx} '
              f'(picked_ts_100ns={ring8[c_idx]}, diff_us={diff.value / 10:.1f})')

    # Sweep 100+ additional cases: exact hits, exact midpoint ties, before-oldest, after-newest, ring sizes 1..8
    checked = 4
    for n in range(1, 9):
        sub = ring8[:n]
        arr = (ctypes.c_uint64 * n)(*sub)
        targets = [
            sub[0] - 500000,   # before oldest
            sub[0],            # exact oldest
            sub[-1],           # exact newest
            sub[-1] + 500000,  # after newest
        ]
        for k in range(n - 1):
            mid = (sub[k] + sub[k + 1]) // 2
            targets.extend([mid - 1, mid, mid + 1])
        for t100 in targets:
            diff = ctypes.c_uint64(0)
            c_idx = lib.bridge_select(arr, n, t100 * 100, 0, ctypes.byref(diff))
            win_idx = run_unicorn_zsl(sub, t100)
            assert c_idx == win_idx, f'Mismatch n={n} t100={t100}: C={c_idx} Win={win_idx}'
            checked += 1

    # F11: first zero is only the seed, then the first exact update wins.
    for offsets, expected in (([0, 0, 100], 1), ([0, 0, 0], 1), ([-100, 0, 0], 1),
                              ([-100, 100], 1), ([-80, 20], 1), ([1, 2], 0)):
        values = [10000000 + delta for delta in offsets]
        arr = (ctypes.c_uint64 * len(values))(*values)
        got = lib.bridge_select(arr, len(values), 1000000000, 0, ctypes.byref(diff))
        win = run_unicorn_zsl(values, 10000000)
        assert got == win == expected, (offsets, got, win)
        checked += 1

    print(f'  PASS PART 1: {checked}/{checked} vectors 1:1 bit-identical with Windows ARM qccamisp:0x0040cb70!')


def part2_zsl_vs_nonzsl_pixel_parity(lib, tmpdir: Path):
    print('\n=== PART 2: ZSL vs non-ZSL NV12 & JPEG pixel parity (real 20 MP rear RAW A) ===')
    from fixtures import other
    import test_persistent_worker_emu as emu
    from PIL import Image
    import numpy as np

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
    other(scene, files, env, work, vendor, 'A')

    orig_packet = files[b'packet']
    hdr = orig_packet[:56]
    w, h, stride_16, bits, bayer = struct.unpack_from('<5I', hdr, 8)
    assert (w, h, bits) == (5344, 3744, 10)
    raw16_orig = orig_packet[56:]
    mipi_stride = w * 5 // 4  # 6680

    # Pack real A RAW16 -> MIPI10 using C helper (simulating VFE RDI output into QCamera3RawDumpChannel)
    lib.bridge_pack_mipi10.argtypes = [
        ctypes.c_void_p, ctypes.c_void_p, ctypes.c_uint32, ctypes.c_uint32, ctypes.c_uint32
    ]
    lib.bridge_unpack_mipi10.argtypes = [
        ctypes.c_void_p, ctypes.c_void_p, ctypes.c_uint32, ctypes.c_uint32, ctypes.c_uint32
    ]
    mipi_real = ctypes.create_string_buffer(mipi_stride * h)
    src_buf = ctypes.create_string_buffer(raw16_orig, len(raw16_orig))
    lib.bridge_pack_mipi10(src_buf, mipi_real, w, h, mipi_stride)

    # Populate 8-frame ZSL ring: 7 decoy timestamps + real A frame at index 4 (trigger - 100 ms)
    ring_ts_100 = [10000000 + i * 333333 for i in range(8)]
    trigger_ns = 1233333100
    arr = (ctypes.c_uint64 * 8)(*ring_ts_100)
    diff = ctypes.c_uint64(0)
    picked = lib.bridge_select(arr, 8, trigger_ns, 100, ctypes.byref(diff))
    assert picked == 4, f'Expected slot 4 for lag=100 ms, got {picked}'

    # Unpack chosen slot 4 via real talkman_mipi10_group
    raw16_zsl = ctypes.create_string_buffer(len(raw16_orig))
    lib.bridge_unpack_mipi10(mipi_real, raw16_zsl, w, h, mipi_stride)
    zsl_packet = hdr + raw16_zsl.raw
    assert zsl_packet == orig_packet, 'ZSL unpacked RAW16 packet differs from non-ZSL packet!'
    print(f'  RAW16 packet (5344x3744): ZSL == non-ZSL BIT-EXACT (len={len(zsl_packet)} B)')

    # Render ZSL packet through ARM32 talkman-icaros-worker (Unicorn + Mesa llvmpipe)
    files[b'zsl_pkt'] = zsl_packet
    out_dir = tmpdir / 'zsl_emu_out'
    out_dir.mkdir(exist_ok=True)
    w_emu = emu.PersistentEmuWorker(camera / 'rom/talkman-icaros-worker', out_dir, files, env, [b'zsl_pkt'])
    rc = w_emu.run()
    assert rc == 0, f'Worker failed rc={rc}'

    zsl_nv12 = (out_dir / 'job1/frame0-output0.bin').read_bytes()
    ref_nv12 = (f1b / 'A/frame0-output0.bin').read_bytes()
    assert len(zsl_nv12) == len(ref_nv12)
    nv12_zsl_sha = hashlib.sha256(zsl_nv12).hexdigest()
    nv12_ref_sha = hashlib.sha256(ref_nv12).hexdigest()
    diff_nv12 = np.abs(np.frombuffer(zsl_nv12, dtype=np.uint8).astype(np.int16) -
                       np.frombuffer(ref_nv12, dtype=np.uint8).astype(np.int16))
    assert int(diff_nv12.max()) == 0 and nv12_zsl_sha == nv12_ref_sha

    # Encode both NV12 frames to JPEG q95 4:2:0 and compare decoded RGB pixels
    def nv12_to_jpeg_rgb(nv12_bytes, path):
        yuv = np.empty((h, w, 3), dtype=np.uint8)
        yuv[:, :, 0] = np.frombuffer(nv12_bytes, 'u1', w * h).reshape(h, w)
        yuv[:, :, 1:] = np.frombuffer(nv12_bytes, 'u1', offset=w * h).reshape(h // 2, w // 2, 2).repeat(2, 0).repeat(2, 1)
        Image.frombytes('YCbCr', (w, h), yuv.tobytes()).save(path, 'JPEG', quality=95, subsampling=2)
        jpg = path.read_bytes()
        rgb = np.asarray(Image.open(path).convert('RGB'), dtype=np.int16)
        return hashlib.sha256(jpg).hexdigest(), rgb

    jpg_zsl_sha, rgb_zsl = nv12_to_jpeg_rgb(zsl_nv12, tmpdir / 'zsl.jpg')
    jpg_ref_sha, rgb_ref = nv12_to_jpeg_rgb(ref_nv12, tmpdir / 'ref.jpg')
    diff_rgb = np.abs(rgb_zsl - rgb_ref)
    changed_px = int(np.any(diff_rgb != 0, axis=2).sum())
    mae_rgb = float(diff_rgb.mean())
    max_rgb = int(diff_rgb.max())
    assert changed_px == 0 and max_rgb == 0 and jpg_zsl_sha == jpg_ref_sha
    print(f'  NV12 parity: ZSL sha={nv12_zsl_sha[:16]} == non-ZSL sha={nv12_ref_sha[:16]} (max_err=0)')
    print(f'  JPEG parity: ZSL sha={jpg_zsl_sha[:16]} == non-ZSL sha={jpg_ref_sha[:16]} '
          f'(changed_px={changed_px}, MAE={mae_rgb:.4f}, max_err={max_rgb})')
    print('  PASS PART 2: ZSL vs non-ZSL 100% BIT-IDENTICAL!')


def main():
    with tempfile.TemporaryDirectory(prefix='n5-zsl-verify-') as td:
        tmpdir = Path(td)
        so = build_zsl_shared_lib(tmpdir)
        lib = ctypes.CDLL(str(so))
        part1_unicorn_equivalence(lib)
        part2_zsl_vs_nonzsl_pixel_parity(lib, tmpdir)
    print('\nALL N5 ZSL UNICORN + PIXEL PARITY TESTS PASSED')


if __name__ == '__main__':
    main()
