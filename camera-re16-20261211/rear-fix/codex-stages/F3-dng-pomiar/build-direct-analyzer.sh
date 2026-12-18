#!/bin/bash
set -euo pipefail
artifact=$(cd "$(dirname "$0")" && pwd)
cd "$artifact/../../../.."
source camera-re13-20261207/known-fixes/tests/arm-env.sh
arc="$android/device/msft/talkman/camera/windows_arc"
archived=camera-re9-20261204/temp2/build/temperature-worker
temp2=camera-re9-20261204/temp2/src/android-19/device/msft/talkman/camera/windows_arc
harness=camera-parity-20261113/full-plan/hdr-framework
stage=$(mktemp -d /tmp/direct-analyzer.XXXXXX)
trap 'rm -rf "$stage"' EXIT
cp "$archived/talkman_icaros_gpu.c" "$stage/"
python3 - "$archived/test_hdr_framework.c" "$stage/test_hdr_framework.c" <<'PY'
from pathlib import Path
import sys
source = Path(sys.argv[1]).read_text()
needle = '   FILE *f=fopen(path,"wbx");if(!f||fwrite((void *)data,output_bytes,1,f)!=1||fclose(f))return 83;'
assert source.count(needle) == 1
direct = '''   FILE *f;
   const char *direct = getenv("TALKMAN_ARC_OUTPUT_FD");
   if (direct && ORIGINAL_PRIVATE_FRAME_COUNT == 1 && !zoom_w && n == 0 && i == 0) {
      if (arc_write_direct(direct, (const void *)data, output_bytes)) return 83;
   } else {
      f=fopen(path,"wbx");if(!f||fwrite((void *)data,output_bytes,1,f)!=1||fclose(f))return 83;
   }'''
lsc_point = '  raw[n]=private_aligned_malloc(bytes,32);if(!raw[n])return 77;'
assert source.count(lsc_point) == 1
lsc = """  const char *lsc_fd = getenv("TALKMAN_ARC_LSC_FD");
  const int front_lsc = width == 2592 && height == 1944 && bayer == 1 &&
                        getenv("TALKMAN_ARC_WIN_3A");
  if (lsc_fd && real_raw && n == 0 && ORIGINAL_PRIVATE_FRAME_COUNT == 1 &&
      ((width == 5344 && height == 3744) || front_lsc)) {
   static float planes[4][ARC_LSC_POINTS];
   if (arc_read_lsc(atoi(lsc_fd), planes)) {
    const struct arc_lsc_grid lsc = {
     .width=ARC_LSC_WIDTH, .height=ARC_LSC_HEIGHT, .valid=1,
     .red=planes[0], .green_red=planes[front_lsc ? 1 : 2],
     .blue=planes[3], .green_blue=planes[front_lsc ? 2 : 1],
    };
    if (FN(framework_f2,0x101e12c0)(image,(uintptr_t)&lsc)) return 136;
    __android_log_print(4,"TalkmanWindowsARC","RE16_ARC_LSC input=Camera2 width=17 height=13 camera=%d",front_lsc);
   }
  }
"""
task_point = '  if(FN(f5,0x101e13bc)(task,ORIGINAL_PRIVATE_MULTIFRAME_MODE,ORIGINAL_PRIVATE_FRAME_COUNT,n,(uintptr_t)bracket))return 74;'
assert source.count(task_point) == 1
still = """
  if (real_raw && n == 0 && ORIGINAL_PRIVATE_FRAME_COUNT == 1 && getenv("TALKMAN_ARC_WIN_3A")) {
   uintptr_t config = 0;
   if (FN(f3,0x100bba90)(pools[n],(uintptr_t)"Arc.Run3AAndLSCA",(uintptr_t)&config) || !config ||
       FN(f3,0x100bfdb8)(config,(uintptr_t)"Awb.Enable",1) ||
       FN(f3,0x100bfdb8)(config,(uintptr_t)"Lsca.Enable",1) ||
       FN(f3,0x100bfe0c)(task,(uintptr_t)"Run3AAndLSCA.GlobalContrastMode",0)) return 137;
   __android_log_print(4,"TalkmanWindowsARC","RE16_ARC_WIN_3A awb=1 lsca=1 contrastMode=0");
  }
"""
Path(sys.argv[2]).write_text(source.replace(needle, direct).replace(lsc_point, lsc + lsc_point).replace(task_point, task_point + still))
PY
python3 "$artifact/instrument.py" "$stage"
"$clang" "${arm[@]}" -I"$arc" -I"$harness" -Icamera-parity-20261113/gamma \
    -I"$temp2" -I"$arc/../windows_lsc" -I"$arc/../QCamera2/HAL3" \
    -I"$arc/../sensors/ducati" -include stdlib.h -include unistd.h \
    -include stdint.h -include "$arc/talkman_arc_direct_output.inc" \
    -include "$arc/talkman_arc_lsc_input.inc" -c "$stage/talkman_icaros_gpu.c" -o "$stage/analyzer.o"
arm_link "$stage/analyzer.o" -o "$stage/talkman-icaros-direct-analyzer"
readelf -h "$stage/talkman-icaros-direct-analyzer" | awk '/Class:.*ELF32/ { bits=1 } /Machine:.*ARM/ { arm=1 } END { exit !(bits && arm) }'
install -m 0755 "$stage/talkman-icaros-direct-analyzer" "$arc/rom/talkman-icaros-direct-analyzer"
