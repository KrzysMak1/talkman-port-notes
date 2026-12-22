#!/bin/bash
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../../../../android-19"
p=$D/build/policy
b=out/host/linux-x86/bin
o=out/target/product/talkman
s=$o/system/etc/selinux
x=$o/system/system_ext/etc/selinux
v=$o/vendor/etc/selinux
cmp "$v/precompiled_sepolicy.plat_sepolicy_and_mapping.sha256" "$s/plat_sepolicy_and_mapping.sha256"
cmp "$v/precompiled_sepolicy.system_ext_sepolicy_and_mapping.sha256" "$x/system_ext_sepolicy_and_mapping.sha256"
platform=("$s/plat_sepolicy.cil" "$x/system_ext_sepolicy.cil" "$v/plat_pub_versioned.cil" "$s/mapping/32.0.cil" "$x/mapping/32.0.cil")
for name in W7 W12; do
  f=$D/../W7-latki-pending/build/policy/vendor_sepolicy.cil
  if [[ $name == W12 ]];then f=$p/vendor_sepolicy.cil;fi
  log=$D/logs/neverallow-$name
  if "$b/secilc" -m -M true -G -c 30 "${platform[@]}" "$f" -o /dev/null -f /dev/null 2>"$log";then exit 1;fi
  test "$(grep -c '^neverallow check failed' "$log")" = 11
  sed -nE '/^(neverallow check failed| +\((allow|neverallow) )/p' "$log" >"$log.rules"
done
diff -u "$D/logs/neverallow-W7.rules" "$D/logs/neverallow-W12.rules"
echo 'neverallow W7=11 W12=11 delta=0'
"$b/secilc" -m -M true -G -N -c 30 "$s/plat_sepolicy.cil" "$s/mapping/32.0.cil" "$v/plat_pub_versioned.cil" "$f" "$x/system_ext_sepolicy.cil" "$x/mapping/32.0.cil" -o "$p/linked" -f /dev/null
cmp "$p/linked" "$p/precompiled_sepolicy"
"$b/checkseapp" -p "$p/linked" "$p/vendor_seapp_contexts_intermediates/vendor_seapp_contexts.tmp" "$p/vendor_seapp_contexts" -o "$p/checked"
cmp "$p/checked" "$p/vendor_seapp_contexts"
grep -Fx 'user=_app seinfo=lumia_camera name=org.lineageos.lumiacamera domain=lumia_camera_app type=app_data_file levelFrom=all' "$p/checked"
grep -F '(genfscon sysfs /module/msm_sensor/parameters/talkman_cci_ack_last (u object_r sysfs_camera ' "$f"
grep -F '(allow camera sysfs_camera (file ' "$f" | grep -w read
grep -Fx '(typeattributeset untrusted_app_all (lumia_camera_app))' "$f"
grep -F '(allow lumia_camera_app talkman_arc (unix_stream_socket (connectto)))' "$f"
grep -F '(allow lumia_camera_app vendor_talkman_camera_prop (file ' "$f" | grep -w read
! grep -q '^lumia_camera_app$' "$p/sepolicy_intermediates/sepolicy.permissivedomains" || exit 1
python3 - "$s/plat_mac_permissions.xml" "$x/system_ext_mac_permissions.xml" "$p/vendor_mac_permissions.xml" "$D/../W7-latki-pending/orig/vendor-selinux/vendor_mac_permissions.xml" <<'PY'
import sys,hashlib,xml.etree.ElementTree as ET
def signers(f):return ET.parse(f).findall('signer')
s,x,v,old=map(signers,sys.argv[1:])
cert='25b90711c47a4da53101b253406d3757e59f204064d3059db9df0fbb8d3d03c4'
matches=[a for a in s+x+v if hashlib.sha256(bytes.fromhex(a.get('signature',''))).hexdigest()==cert]
assert len(matches)==1 and matches[0] in v
a=matches[0]
assert len(a)==1 and a[0].tag=='package' and a[0].get('name')=='org.lineageos.lumiacamera'
assert len(a[0])==1 and a[0].find('seinfo').get('value')=='lumia_camera'
v.remove(a)
assert sorted(map(ET.tostring,v))==sorted(map(ET.tostring,old))
print('PASS secilc, checkseapp, MAC only vendor, W7 signers retained')
PY
"$b/checkfc" "$p/linked" "$p/vendor_file_contexts"
grep -Fx '(typetransition init_32_0 talkman_arc_exec process talkman_arc)' "$f"
grep -E '^/vendor/bin/talkman-icarosd +u:object_r:talkman_arc_exec:s0$' "$p/vendor_file_contexts"
grep -F 'seclabel u:r:talkman_arc:s0' "$o/vendor/etc/init/talkman-icarosd.rc"
cc -O2 -Wall -Werror -Iexternal/selinux/libsepol/include "$D/tests/mls.c"     out/soong/.intermediates/external/selinux/libsepol/libsepol/linux_glibc_x86_64_static/libsepol.a -o "$D/build/mls"
stdbuf -oL "$D/build/mls" "$D/../W7-latki-pending/build/policy/precompiled_sepolicy" W7
stdbuf -oL "$D/build/mls" "$p/linked" W12
grep -F '/data/vendor/camera/windows-arc\.sock' "$p/vendor_file_contexts" | grep 'talkman_arc_socket:s0'
