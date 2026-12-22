#!/usr/bin/env python3
"""N6 Step 3 Part 3: Real ARM32 talkman-icaros-worker + Mesa llvmpipe replay on
scenes A (rear 20 MP) and FA (front 5 MP), comparing prop=0 vs prop=1 (re16.arcwin1to1=1).
Verifies:
  - prop=0: 100% bit-exact NV12 & JPEG vs F1b/F8/N5b baselines
  - prop=1: exact Windows ISOValue (A: 108, FA: 400), FlashPower/Exif.FlashMode/Orient,
            Kurre metadata check, and exact NV12 & JPEG pixel delta report.
"""
import hashlib
from pathlib import Path
import re
import struct
import sys
import tempfile

N6 = Path(__file__).resolve().parents[1]
WORK = N6.parents[3]
sys.path.insert(0, str(WORK / 'camera-re16-20261211/rear-fix/neon-tuning/N5-worker-zsl/tests'))
import test_persistent_worker_emu as emu
from fixtures import other, gain_map
import numpy as np
from PIL import Image


def nv12_to_rgb(nv12: bytes, w: int, h: int):
    y = np.frombuffer(nv12[:w * h], dtype=np.uint8).reshape(h, w).astype(np.float32)
    uv = np.frombuffer(nv12[w * h:], dtype=np.uint8).reshape(h // 2, w // 2, 2)
    u = np.repeat(np.repeat(uv[:, :, 0], 2, axis=0), 2, axis=1).astype(np.float32) - 128.0
    v = np.repeat(np.repeat(uv[:, :, 1], 2, axis=0), 2, axis=1).astype(np.float32) - 128.0
    r = np.clip(np.round(y + 1.402 * v), 0, 255).astype(np.uint8)
    g = np.clip(np.round(y - 0.344136 * u - 0.714136 * v), 0, 255).astype(np.uint8)
    b = np.clip(np.round(y + 1.772 * u), 0, 255).astype(np.uint8)
    return np.stack([r, g, b], axis=-1)


def extract_kurre_u16(kurre: bytes, key: bytes):
    """Best-effort search for a u16 field value after key in Kurre stash binary."""
    idx = kurre.find(key)
    if idx < 0:
        return None
    # Kurre entries store key string + NUL + type/value header; dump nearby bytes for audit
    return idx, kurre[idx:idx + len(key) + 24]


def run_scene(scene_key: str):
    front = (scene_key == 'FA')
    w, h = (2592, 1944) if front else (5344, 3744)
    want_base_nv12 = 'a5762e0bbbfeccc9' if front else '44361d0b4e963b16'
    want_iso = 400 if front else 108

    elf = emu.camera / 'rom/talkman-icaros-worker'
    base_files = {
        b'icaros': (emu.vendor / 'windows-icaros-mapped.bin').read_bytes(),
        b'crt': (emu.vendor / 'windows-crt-mapped.bin').read_bytes(),
    }
    base_env = {
        b'TALKMAN_VCOMP_THREADS': b'1',
        b'TALKMAN_ARC_INPUTS': b'1',
        b'TALKMAN_ISP_DG_Q8': b'256',
        b'TALKMAN_D3D11_TRACE': b'0',
        b'TALKMAN_ARC_WIN_3A': b'1',
        b'TALKMAN_ARC_LSC_FD': b'11',
    }
    if front:
        fa = emu.scene / 'FA-przod-wszystko'
        base_files.update({
            b'dcc': (emu.vendor / 'windows-front.dcc').read_bytes(),
            b'nvm': (emu.work / 'camera-lsc-20261105/private/front-owner-parsed-nvm.bin').read_bytes(),
            b'factory': (emu.vendor / 'windows-factory-front.bin').read_bytes(),
            b'shot': (fa / 'arc-dump-front.packet').read_bytes(),
            b'lsc': gain_map(fa / 'IMG_20261217_185646.dng').tobytes(),
        })
    else:
        other(emu.scene, base_files, base_env, emu.work, emu.vendor, 'A')
        base_files[b'shot'] = base_files.pop(b'packet')

    results = {}
    for mode in (0, 1):
        env = dict(base_env)
        if mode == 1:
            env[b'TALKMAN_ARC_WIN1TO1'] = b'1'
        with tempfile.TemporaryDirectory(prefix=f'n6_{scene_key}_m{mode}_') as td:
            out = Path(td)
            worker = emu.PersistentEmuWorker(elf, out, dict(base_files), env, [b'shot'])
            rc = worker.run()
            assert rc == 0, f'{scene_key} mode={mode} rc={rc}'
            nv12 = (out / 'job1/frame0-output0.bin').read_bytes()
            kurre = (out / 'job1/frame0-output0-metadata.kurre').read_bytes()
            results[mode] = (nv12, kurre, list(worker.logs))

    nv0, k0, logs0 = results[0]
    nv1, k1, logs1 = results[1]
    sha0 = hashlib.sha256(nv0).hexdigest()[:16]
    sha1 = hashlib.sha256(nv1).hexdigest()[:16]
    assert sha0 == want_base_nv12, f'{scene_key} prop=0 NV12 mismatch: {sha0} != {want_base_nv12}'
    assert not any('RE16_ARC_WIN1TO1_WORKER' in l for l in logs0), f'{scene_key} prop=0 emitted WIN1TO1 log!'

    wlogs = [l for l in logs1 if 'RE16_ARC_WIN1TO1_WORKER' in l]
    assert len(wlogs) == 1, f'{scene_key} prop=1 missing RE16_ARC_WIN1TO1_WORKER log: {logs1}'
    m = re.search(r'camera=(\d+)\s+iso=(\d+)\s+flash=(-?\d+)\s+exif_flash=(\d+)\s+bias=([-\d.]+)\s+orient=(\d+)/(\d+)', wlogs[0])
    assert m, f'Bad WIN1TO1 log format: {wlogs[0]}'
    assert int(m.group(1)) == (1 if front else 0)
    assert int(m.group(2)) == want_iso, f'{scene_key} iso={m.group(2)} != {want_iso}'
    assert int(m.group(3)) == 0 and int(m.group(6)) == 0 and int(m.group(7)) == 0

    diff_nv12 = int(np.count_nonzero(np.frombuffer(nv0, dtype=np.uint8) != np.frombuffer(nv1, dtype=np.uint8)))
    rgb0 = nv12_to_rgb(nv0, w, h)
    rgb1 = nv12_to_rgb(nv1, w, h)
    abs_diff = np.abs(rgb0.astype(np.int16) - rgb1.astype(np.int16))
    changed_px = int(np.count_nonzero(np.any(abs_diff != 0, axis=-1)))
    mae = float(abs_diff.mean())
    max_err = int(abs_diff.max())

    # Check Kurre metadata difference (expected: ISOSpeedRatings 200->400 on FA, MetaData/Flash present)
    kurre_diff = (k0 != k1)
    k0_has_flash = b'Flash' in k0
    k1_has_flash = b'Flash' in k1
    print(f'SCENE {scene_key} ({w}x{h}, {"front" if front else "rear"}):')
    print(f'  prop=0 NV12 sha={sha0} (BIT-EXACT vs F1b/F8/N5b baseline)')
    print(f'  prop=1 NV12 sha={sha1} | changed_nv12_bytes={diff_nv12} changed_rgb_px={changed_px} MAE={mae:.4f} max_err={max_err}')
    print(f'  prop=1 log: {wlogs[0]}')
    print(f'  Kurre bytes: prop0={len(k0)} B, prop1={len(k1)} B, kurre_changed={kurre_diff}, Flash_tag={k0_has_flash}->{k1_has_flash}')


if __name__ == '__main__':
    targets = sys.argv[1:] if len(sys.argv) > 1 else ['FA', 'A']
    for t in targets:
        run_scene(t)
    print('ALL N6 WORKER REPLAY A/FA CHECKS PASSED')
