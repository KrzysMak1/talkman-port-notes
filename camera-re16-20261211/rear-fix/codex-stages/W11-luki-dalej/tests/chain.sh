#!/bin/bash
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
a=$s/../../../../android-19
v=$s/../W9-czas-analyzer/deploy
t=$s/../W10-zsl-aplikacja/deploy
o=$a/out/target/product/talkman
(cd "$o"; sha256sum -c "$s/logs/platform")
while read -r line; do grep -Fx "$line" "$v/deploy.sh"; done < "$s/logs/platform"
(cd "$v/new"; sha256sum -c ../policy.sha256; sha256sum -c ../new.sha256; cmp ../../modules.sha256 ../new.sha256
 for f in precompiled_sepolicy vendor_sepolicy.cil; do cmp "vendor/etc/selinux/$f" "$s/build/policy/$f"; done
 for f in vendor/etc/init/talkman-icarosd.rc vendor/etc/selinux/vendor_file_contexts; do cmp "$f" "$o/$f"; done
 "$a/out/host/linux-x86/bin/host_init_verifier" vendor/etc/init/talkman-icarosd.rc)
(cd "$t/new"; sha256sum -c ../new.sha256)
for f in vendor_mac_permissions.xml vendor_seapp_contexts; do cmp "$s/build/policy/$f" "$s/../W7-latki-pending/build/policy/$f"; done
diff -u <(cat "$v"/{prereq,new}.sha256 | sort) <(cat "$t/prereq.sha256" <(grep '  vendor/' "$t/base.sha256") | sort)
diff -u <(cat "$t"/{prereq,new}.sha256 | sort) <(cat "$s/deploy"/{prereq,base}.sha256 | sort)
echo 'PASS W9 -> W10 -> W11'
