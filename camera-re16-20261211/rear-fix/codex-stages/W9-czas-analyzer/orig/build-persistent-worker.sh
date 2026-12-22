#!/bin/bash
set -euo pipefail
stage_dir=$(cd "$(dirname "$0")" && pwd)
cd "$stage_dir/../../../.."
source camera-re13-20261207/known-fixes/tests/arm-env.sh
arc="$android/device/msft/talkman/camera/windows_arc"
temp2=camera-re9-20261204/temp2/src/android-19/device/msft/talkman/camera/windows_arc
harness=camera-parity-20261113/full-plan/hdr-framework
gamma=camera-parity-20261113/gamma

tmp=$(mktemp -d /tmp/n5-worker.XXXXXX)
trap 'rm -rf "$tmp"' EXIT

# Copy only private copies of gamma headers so original camera-parity files stay untouched.
for name in private_d3d11.h test_icaros_math.c; do
    cp "$gamma/$name" "$tmp/$name"
done

python3 - "$gamma/private_d3d11_gles.h" "$tmp/private_d3d11_gles.h" \
          "$gamma/win32_posix_private.h" "$tmp/win32_posix_private.h" <<'PY'
from pathlib import Path
import sys

def replace_exact(s, old, new, n=1):
    assert s.count(old) == n, f"Expected {n} occurrence(s) of {old!r}, got {s.count(old)}"
    return s.replace(old, new)

# 1) Instrument EGL/compile/link timing and counters in staged private_d3d11_gles.h
g = Path(sys.argv[1]).read_text()
g = replace_exact(g, '(void)arg;int ok=!g_load_gl();',
                     'uint64_t t_egl=worker_tick_us(); (void)arg;int ok=!g_load_gl();')
g = replace_exact(g, 'g_ready=ok?1:-1;',
                     'g_egl_us=worker_tick_us()-t_egl; g_ready=ok?1:-1;')
g = replace_exact(g, 'p_glCompileShader(s);',
                     'uint64_t ts=worker_tick_us(); p_glCompileShader(s);')
g = replace_exact(g, 'p_glGetShaderiv(s,GL_COMPILE_STATUS,&ok);',
                     'p_glGetShaderiv(s,GL_COMPILE_STATUS,&ok); g_compile_us+=worker_tick_us()-ts; g_compile_n++;')
g = replace_exact(g, 'p_glLinkProgram(p);',
                     'uint64_t ts=worker_tick_us(); p_glLinkProgram(p);', 2)
g = replace_exact(g, 'p_glGetProgramiv(p,GL_LINK_STATUS,&ok);',
                     'p_glGetProgramiv(p,GL_LINK_STATUS,&ok); g_link_us+=worker_tick_us()-ts; g_link_n++;', 2)
Path(sys.argv[2]).write_text(g)

# 2) Reuse closed handle slots in staged win32_posix_private.h so multi-shot worker never exhausts 512 slots
w = Path(sys.argv[3]).read_text()
old_alloc = 'static struct win_object *win_allocate(unsigned kind){\n if(win_used==WIN_PRIVATE_HANDLE_HISTORY_CAPACITY){win_error=8;return NULL;}struct win_object *o=win_objects+win_used++;memset(o,0,sizeof(*o));o->kind=kind;return o;\n}'
new_alloc = '''static struct win_object *win_allocate(unsigned kind){
 for(unsigned i=0;i<win_used;i++){
  if(win_objects[i].closed && (win_objects[i].kind!=3 || win_objects[i].signaled)){
   struct win_object *o=win_objects+i;
   memset(o,0,sizeof(*o));
   o->kind=kind;
   return o;
  }
 }
 if(win_used==WIN_PRIVATE_HANDLE_HISTORY_CAPACITY){win_error=8;return NULL;}
 struct win_object *o=win_objects+win_used++;memset(o,0,sizeof(*o));o->kind=kind;return o;
}'''
w = replace_exact(w, old_alloc, new_alloc)
Path(sys.argv[4]).write_text(w)
PY

"$clang" "${arm[@]}" -I"$tmp" -I"$arc" -I"$harness" -I"$gamma" \
    -I"$temp2" -I"$arc/../windows_lsc" -I"$arc/../QCamera2/HAL3" \
    -I"$arc/../sensors/ducati" \
    -c "$arc/talkman_icaros_worker.c" -o "$tmp/worker.o"
arm_link "$tmp/worker.o" -o "$tmp/talkman-icaros-worker"
readelf -h "$tmp/talkman-icaros-worker" | awk '/Class:.*ELF32/ { bits=1 } /Machine:.*ARM/ { arm=1 } END { exit !(bits && arm) }'
install -m 0755 "$tmp/talkman-icaros-worker" "$arc/rom/talkman-icaros-worker"
echo "BUILT_OK: $arc/rom/talkman-icaros-worker ($(stat -c%s "$arc/rom/talkman-icaros-worker") B, sha256=$(sha256sum "$arc/rom/talkman-icaros-worker" | cut -c1-16))"
