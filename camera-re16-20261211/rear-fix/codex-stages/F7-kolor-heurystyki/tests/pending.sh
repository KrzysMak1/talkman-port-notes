#!/bin/bash
# Reproduce the integrated delta from the N1-final backup, in isolation.
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
cd "$s/../../../.."
w=android-19/device/msft/talkman/camera/windows_gamma
tmp=$1
for name in isp_ioctl_observer.c isp_re16_ioctl.h; do
    cp "$s/orig/N1-final/$w/$name" "$tmp/$name"
    patch --fuzz=0 --no-backup-if-mismatch "$tmp/$name" < "$s/pending/$name.patch"
    cmp "$tmp/$name" "$w/$name"
done
