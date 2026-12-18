#!/usr/bin/env python3
"""Offline stats of /data/vendor/camera/arc-dump-front.packet (persist.camera.talkman.arcdump=1).
Header 56 B (LE): magic 'WARL', ver, w, h, rowBytes, bits, cam, exposure_us, isoWord, plane_bytes, ts(8), 0, ispGainQ8.
Body: RAW16 LE (10-bit values), pedestal ~64. Prints per Bayer phase mean above pedestal, % of samples at/below
pedestal (clipped to black after BLC), centre/whole means, so F1 (red ~0) can be told apart:
  red phase mean ~ 0 and high clipped%  -> black level/DG problem at the sensor (ARC input)
  all phases sane                        -> colour problem inside ARC (AWB/CCM), not the RAW
"""
import struct, sys
def main(path, ped=64):
    d = open(path, 'rb').read()
    magic, ver, w, h, rb, bits, cam, exp_us, iso, pb = struct.unpack_from('<10I', d, 0)
    print(f"w={w} h={h} cam={cam} exposure_us={exp_us} isoWord=0x{iso:08x} ver={ver} bits={bits}")
    body = memoryview(d)[56:56 + pb].cast('H')
    for py in (0, 1):
        for px in (0, 1):
            n = s = lo = 0
            for y in range(h // 4 + py, 3 * h // 4, 8):
                row = y * (rb // 2)
                for x in range(w // 4 + px, 3 * w // 4, 8):
                    v = body[row + x]; n += 1; s += v - ped
                    if v <= ped + 1: lo += 1
            print(f"phase({py},{px}) mean_above_ped={s/n:7.2f} at_or_below_ped={100.0*lo/n:5.1f}% n={n}")
if __name__ == '__main__':
    main(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 64)
