#!/bin/bash
# Dla Opusa po W8. Skrypt nie zmienia propów ani obrazu startowego.
set -euo pipefail
cd "$(dirname "$0")"
serial=${LUMIA:-<SERIAL>}
device=(adb -s "$serial")
backup=phone-backup
case ${1:-deploy} in
  deploy) src=new ;;
  --po-restarcie) src=new ;;
  rollback) src=$backup ;;
  *) exit 2 ;;
esac
files=(vendor/bin/talkman-icaros-worker vendor/bin/talkman-icarosd vendor/lib/hw/camera.msm8992.so vendor/etc/selinux/vendor_file_contexts vendor/etc/selinux/vendor_sepolicy.cil vendor/etc/selinux/precompiled_sepolicy vendor/etc/init/talkman-icarosd.rc)
cmp files.txt <(printf '%s\n' "${files[@]}")
for manifest in base new; do cmp files.txt <(awk '{print $2}' "$manifest.sha256"); done
if [[ $src == new ]]; then (cd new; sha256sum -c ../new.sha256); fi
declare -A installed
while read -r hash file; do installed[$file]=$hash; done < new.sha256
[[ $(wc -l < prereq.sha256) == 6 ]] || exit 2
remote(){ "${device[@]}" shell -n "$@" | tr -d '\r'; }
rsha(){ remote "sha256sum '/$1'" | cut -d' ' -f1; }
lsha(){ sha256sum "$1" | cut -d' ' -f1; }
wait_device(){
 for ((i=0;i<30;i++)); do
  if [[ $serial == *:* ]]; then adb connect "$serial" >/dev/null 2>&1 || true; fi
  if [[ $("${device[@]}" get-state 2>/dev/null | tr -d '\r') == device ]]; then return 0; fi
  sleep 2
 done
 echo "Brak urządzenia $serial" >&2; return 2
}
wait_device
if [[ $(remote id -u) != 0 ]]; then
 "${device[@]}" root || true
 sleep 3
 wait_device
fi
[[ $(remote id -u) == 0 ]] || exit 2
while read -r hash file; do
 [[ $(rsha "$file") == "$hash" ]] || { echo "Nieprawidłowa baza W8 /$file" >&2; exit 2; }
done < prereq.sha256
# W11: W9 must match the installed platform AND its precompiled fingerprints.
while read -r hash file; do
 [[ $(rsha "$file") == "$hash" ]] || { echo "Niezgodna platforma /$file" >&2; exit 2; }
done <<EOF
afe8978f9b047162bf4fabc3228524d5e0d12521c234ae5d06b582e2a2aef1be  system/etc/selinux/plat_sepolicy_and_mapping.sha256
734f9a5b7d44afa45fc6d1685301ba7c1eb4ad6deea09b7fe6c5c9a320672bd0  system/system_ext/etc/selinux/system_ext_sepolicy_and_mapping.sha256
afe8978f9b047162bf4fabc3228524d5e0d12521c234ae5d06b582e2a2aef1be  vendor/etc/selinux/precompiled_sepolicy.plat_sepolicy_and_mapping.sha256
734f9a5b7d44afa45fc6d1685301ba7c1eb4ad6deea09b7fe6c5c9a320672bd0  vendor/etc/selinux/precompiled_sepolicy.system_ext_sepolicy_and_mapping.sha256
EOF
declare -A old live
changed=()
while read -r hash file; do
 old[$file]=$hash
 live[$file]=$(rsha "$file")
 if [[ ${live[$file]} != "$hash" && ${live[$file]} != "${installed[$file]}" ]]; then
  echo "Nieznana wersja /$file" >&2; exit 2
 fi
 if [[ -e "$backup/$file" ]]; then
  [[ $(lsha "$backup/$file") == "$hash" ]] || { echo "Uszkodzona kopia $file" >&2; exit 4; }
 elif [[ $src == "$backup" || ${live[$file]} != "$hash" ]]; then
  echo "Brak oryginału $file" >&2; exit 4
 fi
done < base.sha256
for f in "${files[@]}"; do
 if [[ ! -e "$backup/$f" ]]; then
  mkdir -p "$backup/$(dirname "$f")"
  "${device[@]}" pull "/$f" "$backup/$f.part"
  [[ $(lsha "$backup/$f.part") == "${old[$f]}" ]] || exit 4
  mv "$backup/$f.part" "$backup/$f"
 fi
 if [[ ${live[$f]} != "$(lsha "$src/$f")" ]]; then changed+=("$f"); fi
done
(cd "$backup"; sha256sum -c ../base.sha256)
cp base.sha256 "$backup/backup.sha256"
remote getprop | grep 'camera.talkman' > "$backup/props-$(date +%s).txt" || true
if [[ ${1:-} == --po-restarcie ]]; then
 (( ${#changed[@]} == 0 )) || exit 3
 exe=/vendor/bin/talkman-icarosd
 if [[ $(remote "ls -Z $exe") != *u:object_r:talkman_arc_exec:s0* ]]; then
  remote 'mount -o rw,remount /vendor' || "${device[@]}" remount
  remote "restorecon $exe && sync"
  [[ $(remote "ls -Z $exe") == *u:object_r:talkman_arc_exec:s0* ]] || exit 6
  echo 'Zmieniono etykietę demona. Powtórz restart i --po-restarcie.' >&2
  exit 7
 fi
 for svc in qcamerasvr cameraserver; do [[ $(remote "getprop init.svc.$svc") == running ]] || exit 6; done
 if [[ $(remote 'getprop persist.camera.talkman.windowsarc') == 1 ]]; then
  [[ $(remote 'getprop init.svc.talkman-icarosd') == running ]] || exit 6
  remote 'ps -AZ' | grep -E 'u:r:talkman_arc:s0 .*talkman-icarosd' || exit 6
 fi
 echo 'W9 po restarcie OK'
 exit 0
fi
if (( ${#changed[@]} )); then
 remote 'mount -o rw,remount /vendor' || "${device[@]}" remount
 cleanup(){
  for f in "${changed[@]}"; do remote "rm -f '/$f.w9.new'" || true; done
 }
 trap cleanup EXIT
 # One remote shell owns both the rename sequence and the undo list.
 # Keep a hard link to each original inode (including its SELinux label).
 guard='' save='' undo='' swap='' check='' drop=''
 for f in "${changed[@]}"; do
  "${device[@]}" push "$src/$f" "/$f.w9.new"
  hash=$(lsha "$src/$f")
  [[ $(rsha "$f.w9.new") == "$hash" ]] || exit 3
  mode=0644
  if [[ $f == vendor/bin/* ]]; then mode=0755; fi
  remote "chown 0:0 '/$f.w9.new' && chmod $mode '/$f.w9.new'"
  guard+="[ ! -e /$f.w9.old ] && [ ! -L /$f.w9.old ] || exit 8
"
  save+="verify /$f ${live[$f]} && ln /$f /$f.w9.old || exit 2
"
  undo+="if [ -e /$f.w9.old ]; then if verify /$f ${live[$f]}; then rm -f /$f.w9.old; else mv -f /$f.w9.old /$f; fi; fi
verify /$f ${live[$f]} || failed=1
"
  swap+="mv -f /$f.w9.new /$f || exit 3
"
  check+="verify /$f $hash || exit 3
"
  # W7 cannot apply talkman_arc_exec. Relabel after booting W9.
  if [[ $f == vendor/bin/talkman-icarosd ]]; then
   check+="chcon u:object_r:vendor_file:s0 /$f || exit 3
"
  else
   check+="restorecon /$f || exit 3
"
  fi
  drop+="rm -f /$f.w9.old
"
 done
 remote "# W9-transaction
verify(){ line=\$(sha256sum \"\$1\") && [ \"\${line%% *}\" = \"\$2\" ]; }
revert(){
 trap - EXIT HUP INT TERM
 failed=0
$undo
 sync
 [ \"\$failed\" = 0 ] || { echo 'NIE RESTARTOWAĆ. Odtwórz pełną kopię W8.' >&2; exit 8; }
}
$guard
trap revert EXIT
trap 'exit 3' HUP INT TERM
$save
$swap
$check
sync || exit 3
trap - EXIT HUP INT TERM
$drop
sync"
fi
for f in "${files[@]}"; do [[ $(rsha "$f") == "$(lsha "$src/$f")" ]] || exit 3; done
echo "W9 ${1:-deploy} OK na dysku. Wymagany restart telefonu. Zmieniono ${#changed[@]} plików"
