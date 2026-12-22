#!/bin/bash
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/deploy"
v=vendor/etc/selinux
mkdir -p new/$v
printf '%s\n' $v/{vendor_mac_permissions.xml,vendor_seapp_contexts,vendor_sepolicy.cil,precompiled_sepolicy} >files.txt
: >base.sha256
while read -r f; do
  [ -n "$f" ] || continue
  cp "$D/build/policy/${f##*/}" "new/$f"
  printf '%s  %s\n' "$(sha256sum "$D/orig/vendor-selinux/${f##*/}"|cut -d' ' -f1)" "$f" >>base.sha256
done <files.txt
(cd new; sha256sum boot.img Aparat-Lumia-9665-w7.apk "$v"/*) >new.sha256
cat ../../W{6-reszta-luk,4-af-zoom}/deploy/new.sha256 >prereq.sha256
