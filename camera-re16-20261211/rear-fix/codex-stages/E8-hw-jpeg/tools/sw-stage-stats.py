#!/usr/bin/env python3
"""Software JPEG stage times of REAR ARC stills (4992x3744 window) from the logcats already collected on the phone,
and the HAL's hardware-encoder job times (mm_jpeg start_job -> FillBufferDone) for the same size. Baseline for the
E8 measurement; not a Windows comparison."""
import re, glob, statistics, sys, collections, os
root = '$WORK/camera-re16-20261211/phone'
st = collections.defaultdict(list)
files = 0
for f in sorted(glob.glob(root + '/**/*.txt', recursive=True)):
    txt = open(f, errors='replace').read().splitlines()
    if not any('ARC_APPLIED' in l and 'camera=0' in l and '[176,0][5168,3744]' in l for l in txt): continue
    files += 1
    for l in txt:
        m = re.search(r'ARC_APP_STAGE capture=\d+ render=ARC stage=(\w+) wall_us=(\d+)', l)
        if m: st[m.group(1)].append(int(m.group(2)) / 1000)
print('rear 4:3 ARC logcats:', files)
for k in ('pread', 'uv_swap', 'yuv_jpeg', 'exif_memory'):
    v = st.get(k, [])
    if v: print('  software %-11s n=%-3d median %5.0f ms  mean %5.0f ms  min %5.0f  max %5.0f' % (k, len(v), statistics.median(v), statistics.mean(v), min(v), max(v)))
tot = [sum(x) for x in zip(*[st[k] for k in ('pread', 'uv_swap', 'yuv_jpeg') if len(st[k]) == len(st['yuv_jpeg'])])] if st.get('yuv_jpeg') and len(st.get('pread', [])) == len(st['yuv_jpeg']) and len(st.get('uv_swap', [])) == len(st['yuv_jpeg']) else []
if tot: print('  pread+uv_swap+yuv_jpeg per photo: median %.0f ms (n=%d)' % (statistics.median(tot), len(tot)))
# the HAL's own hardware job for the rear 4:3 snapshot (same engine, same size, quality 95)
hw = []
for f in sorted(glob.glob(root + '/**/*.txt', recursive=True)):
    t0 = None; size_ok = False
    for l in open(f, errors='replace'):
        if 'jpege_lib_hw_fe_buffer_cfg' in l: size_ok = 'w 4992 h 3744' in l
        m = re.match(r'\d+-\d+ (\d+):(\d+):(\d+)\.(\d+).*mm_jpeg_start_job:\d+\] job_id', l)
        if m: t0 = ((int(m.group(1)) * 60 + int(m.group(2))) * 60 + int(m.group(3))) * 1000 + int(m.group(4))
        m = re.match(r'\d+-\d+ (\d+):(\d+):(\d+)\.(\d+).*mm_jpeg_fbd:\d+\] send jpeg callback', l)
        if m and t0 is not None and size_ok:
            t1 = ((int(m.group(1)) * 60 + int(m.group(2))) * 60 + int(m.group(3))) * 1000 + int(m.group(4))
            if 0 < t1 - t0 < 1000: hw.append(t1 - t0)
            t0 = None
if hw: print('HAL hardware encoder, 4992x3744 q95, start_job -> FillBufferDone: n=%d median %d ms min %d max %d' % (len(hw), statistics.median(hw), min(hw), max(hw)))
