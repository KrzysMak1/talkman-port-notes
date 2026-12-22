#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
bash "$s/../W11-luki-dalej/tests/chain.sh"
cd "$s/deploy"
diff -u <(cat ../../W11-luki-dalej/deploy/{prereq,new}.sha256 |sort) <(cat base.sha256 prereq.sha256 |sort)
for f in vendor_file_contexts vendor_sepolicy.cil precompiled_sepolicy; do
 cmp "new/vendor/etc/selinux/$f" "../build/policy/$f"
done
for f in vendor_mac_permissions.xml vendor_seapp_contexts;do
 cmp "../build/policy/$f" "../../W11-luki-dalej/build/policy/$f"
done
cmp "new/vendor/bin/talkman-icaros-worker" "../../../../../android-19/device/msft/talkman/camera/windows_arc/rom/talkman-icaros-worker"
echo 'PASS W11 -> W12'
diff -u ../../W11-luki-dalej/build/policy/vendor_sepolicy.cil <(grep -vF '(allow talkman_arc cameraserver_tmpfs_32_0 (file (read write getattr map)))' ../build/policy/vendor_sepolicy.cil)
diff -u ../../W9-czas-analyzer/deploy/new/vendor/etc/selinux/vendor_file_contexts <(grep -vF '/data/vendor/camera/windows-arc\.sock' ../build/policy/vendor_file_contexts)
echo 'PASS one additional CIL rule and one file context'
