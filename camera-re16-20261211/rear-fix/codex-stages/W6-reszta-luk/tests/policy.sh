#!/bin/bash
set -euo pipefail
w=$(cd "$(dirname "$0")/.." && pwd)
cd "$w/../../../.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
p=device/msft/talkman/sepolicy
mkdir -p "$t/$p"
cp android-19/$p/{seapp_contexts,genfs_contexts} "$t/$p/"
patch -s -F0 -p1 -d "$t" <"$w/pending/selinux-lumia.patch"
python3 - "$t/$p" <<'PY'
from pathlib import Path
import sys,xml.etree.ElementTree as ET,hashlib
d=Path(sys.argv[1])
s=ET.parse(d/'mac_permissions.xml').find('signer')
assert hashlib.sha256(bytes.fromhex(s.get('signature'))).hexdigest()=='25b90711c47a4da53101b253406d3757e59f204064d3059db9df0fbb8d3d03c4'
assert s.find('package').get('name')=='org.lineageos.lumiacamera'
assert s.find('package/seinfo').get('value')=='lumia_camera'
assert 'seinfo=lumia_camera name=org.lineageos.lumiacamera domain=lumia_camera_app' in (d/'seapp_contexts').read_text()
assert 'vendor_default_prop' not in (d/'lumia_camera_app.te').read_text()
PY
cd android-19
v=out/target/product/talkman/obj/ETC/vendor_sepolicy.cil_intermediates/vendor_policy.conf
m4 -Dtarget_build_variant=userdebug system/sepolicy/public/{global_macros,neverallow_macros,te_macros} "$t/$p/lumia_camera_app.te" >"$t/rules"
awk -v node="$(tail -n1 "$t/$p/genfs_contexts")" -v rules="$t/rules" '/^type hal_lineage_trust_default,/{while((getline line < rules)>0)print line} /^genfscon/ && !seen++{print node}1' "$v" >"$t/policy.conf"
flock "$PWD/../.android-build.lock" out/host/linux-x86/bin/checkpolicy -M -C -c 30 -o "$t/raw.cil" "$t/policy.conf"
grep -F '(allow lumia_camera_app camera (unix_stream_socket (connectto)))' "$t/raw.cil"
echo "PASS W1 signing certificate, seinfo, vendor policy syntax"
# Link the staged policy against the same split platform as Ninja, without touching out/.
exec 9>../.android-build.lock
flock 9
b=out/host/linux-x86/bin
e=out/target/product/talkman/obj/ETC
pub=$e/plat_pub_versioned.cil_intermediates/plat_pub_versioned.cil
platform=("$e/plat_sepolicy.cil_intermediates/plat_sepolicy.cil"
          "$e/system_ext_sepolicy.cil_intermediates/system_ext_sepolicy.cil" "$pub"
          "$e/plat_mapping_file_intermediates/plat_mapping_file"
          "$e/system_ext_mapping_file_intermediates/system_ext_mapping_file")
# Same two exact-line filters as build_sepolicy.py (Python 2 unavailable on host).
grep -Fvx -f "$e/reqd_policy_mask.cil_intermediates/reqd_policy_mask.cil" "$t/raw.cil" >"$t/masked"
"$b/version_policy" -b "$e/pub_policy.cil_intermediates/pub_policy.cil" -t "$t/masked" -n 32.0 -o "$t/versioned"
grep -Fvx -f "$pub" "$t/versioned" >"$t/vendor.cil"
# Talkman userdebug already has platform neverallow violations. Reject any delta.
violations() {
  local log=$2
  if ! "$b/secilc" -m -M true -G -c 30 "${platform[@]}" "$1" -o /dev/null -f /dev/null 2>"$log"; then
    grep -q '^neverallow check failed' "$log" || { cat "$log"; return 1; }
  fi
  sed -nE '/^(neverallow check failed| +\((allow|neverallow) )/p' "$log" >"$log.rules"
}
violations "$e/vendor_sepolicy.cil_intermediates/vendor_sepolicy.cil" "$t/base"
violations "$t/vendor.cil" "$t/staged"
diff -u "$t/base.rules" "$t/staged.rules"
echo "Existing neverallow errors (same before and after): $(grep -c '^neverallow check failed' "$t/base" || true)"
# This matches the userdebug link command in out/combined-lineage_talkman.ninja.
"$b/secilc" -m -M true -G -N -c 30 "${platform[@]}" "$t/vendor.cil" -o "$t/linked" -f /dev/null
"$b/checkseapp" -p "$t/linked" "$e/vendor_seapp_contexts_intermediates/vendor_seapp_contexts.tmp" "$t/$p/seapp_contexts" -o "$t/seapp"
grep -F 'domain=lumia_camera_app' "$t/seapp"
echo 'PASS split sepolicy link and checkseapp'
