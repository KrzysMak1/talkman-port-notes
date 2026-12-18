#!/bin/bash
# Builds, for the host tests, (1) the real talkman_hwjpeg.c against a double of libmmjpeg_interface and (2) the real
# talkman_icarosd.c from a mirror tree (only the socket path, the app-UID floor and the helper path/timeout are
# patched in the COPY). Output dir: $1.
set -eu
T=$(cd "$(dirname "$0")" && pwd)
A=$WORK/android-19
D=$A/device/msft/talkman/camera
O=${1:?out dir}
mkdir -p "$O/camera/windows_arc"
H="-I$T/host -D__user="
OMX="-I$D/QCamera2/stack/common -I$D/mm-image-codec/qexif -I$D/mm-image-codec/qomx_core -I$A/frameworks/native/include/media/openmax"
W="-Wno-cpp -Wno-macro-redefined"
# helper + double of the JPEG interface
gcc -m32 -std=gnu11 -O1 -g -Wall -Wextra $W $H $OMX -I$D/windows_arc -DTALKMAN_HWJPEG_HOST_TEST -D_ANDROID_ \
    $D/windows_arc/talkman_hwjpeg.c $T/host/host_mmjpeg.c $T/host/host_stubs.c -lpthread -o "$O/talkman-hwjpeg-host" 2>"$O/helper-build.log" \
  || { cat "$O/helper-build.log"; exit 1; }
# mirror of camera/ for icarosd's relative includes
for d in $D/*; do b=$(basename "$d"); [ "$b" = windows_arc ] || ln -sfn "$d" "$O/camera/$b"; done
for f in $D/windows_arc/*; do b=$(basename "$f"); [ -f "$f" ] && ln -sfn "$f" "$O/camera/windows_arc/$b"; done
rm "$O/camera/windows_arc/talkman_icarosd.c" "$O/camera/windows_arc/talkman_arc_protocol.h" "$O/camera/windows_arc/talkman_hwjpeg_protocol.h"
sed -e 's|^#define TALKMAN_ARC_SOCKET .*|#define TALKMAN_ARC_SOCKET "'"$O"'/arc.sock"|' $D/windows_arc/talkman_arc_protocol.h > "$O/camera/windows_arc/talkman_arc_protocol.h"
cp $D/windows_arc/talkman_hwjpeg_protocol.h "$O/camera/windows_arc/"
sed -e 's|peer.uid<10000|peer.uid<1|' $D/windows_arc/talkman_icarosd.c > "$O/camera/windows_arc/talkman_icarosd.c"
grep -q 'peer.uid<1)' "$O/camera/windows_arc/talkman_icarosd.c" || grep -q 'peer.uid<1' "$O/camera/windows_arc/talkman_icarosd.c"
gcc -m32 -std=gnu11 -O1 -g -Wall -Wextra -Wno-unused-parameter -Wno-unused-function -Wno-unused-variable $W $H \
    -DTALKMAN_HWJPEG_EXE='"'"$O"'/talkman-hwjpeg-host"' -DTALKMAN_HWJPEG_TIMEOUT_MS=2500u \
    -I"$O/camera/windows_arc" "$O/camera/windows_arc/talkman_icarosd.c" $T/host/host_stubs.c -lm -ldl -o "$O/talkman-icarosd-host" 2>"$O/icarosd-build.log" \
  || { head -40 "$O/icarosd-build.log"; exit 1; }
echo built
