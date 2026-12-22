#!/bin/bash
# Dla Opusa po W11. Skrypt nie zmienia propów ani obrazu startowego.
set -euo pipefail
cd "$(dirname "$0")"
umask 077
serial=${LUMIA:-<SERIAL>}
device=(adb -s "$serial")
backup=phone-backup
case ${1:-deploy} in
  deploy) src=new ;;
  rollback) src=$backup ;;
  *) exit 2 ;;
esac
files=(vendor/lib/hw/camera.msm8992.so vendor/bin/talkman-icarosd vendor/bin/talkman-icaros-worker vendor/etc/selinux/vendor_file_contexts vendor/etc/selinux/vendor_sepolicy.cil vendor/etc/selinux/precompiled_sepolicy)
pkg=org.lineageos.lumiacamera
apk=Aparat-Lumia-9668-w12.apk
oldapk=Aparat-Lumia-9667-w11.apk
cmp files.txt <(printf '%s\n' "${files[@]}")
diff -u <(cat files.txt; echo "$oldapk") <(awk '{print $2}' base.sha256)
diff -u <(cat files.txt; echo "$apk") <(awk '{print $2}' new.sha256)
if [[ $src == new ]]; then (cd new; sha256sum -c ../new.sha256); fi
declare -A installed
while read -r hash file; do installed[$file]=$hash; done < new.sha256
[[ $(wc -l < prereq.sha256) == 7 ]] || exit 2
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
# Recheck the live acceptance criteria of W9 --po-restarcie before writing.
[[ $(remote 'ls -Z /vendor/bin/talkman-icarosd') == *u:object_r:talkman_arc_exec:s0* ]] || exit 6
services=(qcamerasvr cameraserver)
if [[ $(remote 'getprop persist.camera.talkman.windowsarc') == 1 ]]; then
 services+=(talkman-icarosd)
 remote 'ps -AZ' | grep -E 'u:r:talkman_arc:s0 .*talkman-icarosd' || exit 6
fi
for svc in "${services[@]}"; do [[ $(remote "getprop init.svc.$svc") == running ]] || exit 6; done
while read -r hash file; do
 [[ $(rsha "$file") == "$hash" ]] || { echo "Nieprawidłowa baza W11 /$file" >&2; exit 2; }
done < prereq.sha256
apk_path(){
 local line
 line=$(remote "pm path $pkg")
 [[ $line =~ ^package:/data/app/[a-zA-Z0-9~./_+=-]+/base.apk$ ]] || return 2
 echo "${line#package:/}"
}
apk_before=$(apk_path)
apk_live=$(rsha "$apk_before")
apk_base=$(awk -v f="$oldapk" '$2==f{print $1}' base.sha256)
[[ $apk_live == "$apk_base" || $apk_live == "${installed[$apk]}" ]] || { echo "Obca APK" >&2; exit 2; }
if [[ -f $backup/serial ]]; then
 [[ $(cat "$backup/serial") == "$serial" ]] || exit 4
elif [[ -e $backup || $src == "$backup" ]]; then
 echo "Sprawdź katalog kopii i numer urządzenia" >&2; exit 4
fi
if [[ -f $backup/$oldapk ]]; then
 [[ $(lsha "$backup/$oldapk") == "$apk_base" ]] || exit 4
elif [[ $src == "$backup" || $apk_live != "$apk_base" ]]; then exit 4
fi
declare -A old live
changed=()
while read -r hash file; do
 [[ $file != "$oldapk" ]] || continue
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
mkdir -p "$backup"
printf '%s\n' "$serial" > "$backup/serial"
if [[ ! -e $backup/$oldapk ]]; then
 "${device[@]}" pull "/$apk_before" "$backup/$oldapk.part"
 [[ $(lsha "$backup/$oldapk.part") == "$apk_base" ]] || exit 4
 mv "$backup/$oldapk.part" "$backup/$oldapk"
fi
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
apk_tmp=data/local/tmp/lumia-w12-$$.apk
apk_target=new/$apk
downgrade=
if [[ $src == "$backup" ]]; then apk_target=$backup/$oldapk; downgrade=-d; fi
apk_hash=$(lsha "$apk_target")
restart(){
 local svc failed=0
 for svc in "${services[@]}"; do
  if [[ $(remote "getprop init.svc.$svc") != running ]]; then remote "start $svc" || failed=1; fi
 done
 return "$failed"
}
stopped=0
cleanup(){
 local rc=$? f
 trap - EXIT
 for f in "${changed[@]}"; do remote "rm -f '/$f.w12.new'" || echo "Sprawdź /$f.w12.new" >&2; done
 remote "rm -f '/$apk_tmp'" || true
 if (( stopped )); then restart || echo "Sprawdź usługi aparatu" >&2; fi
 exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
guard='' save='' undo='' swap='' check='' drop='' install=''
if [[ $apk_live != "$apk_hash" ]];then
 "${device[@]}" push "$apk_target" "/$apk_tmp"
 [[ $(rsha "$apk_tmp") == "$apk_hash" ]] || exit 3
 remote "chown 2000:2000 '/$apk_tmp' && chmod 0644 '/$apk_tmp'"
 guard+="verify /$apk_before $apk_live && verify /$apk_tmp $apk_hash || exit 2
"
 install="pm install -r $downgrade /$apk_tmp || exit 3"
fi
if (( ${#changed[@]} )); then
 remote 'mount -o rw,remount /vendor' || "${device[@]}" remount
 for f in "${changed[@]}"; do
  "${device[@]}" push "$src/$f" "/$f.w12.new"
  hash=$(lsha "$src/$f")
  [[ $(rsha "$f.w12.new") == "$hash" ]] || exit 3
  mode=0644
  if [[ $f == vendor/bin/* ]]; then mode=0755; fi
  remote "chown 0:0 '/$f.w12.new' && chmod $mode '/$f.w12.new'"
  guard+="[ ! -e /$f.w12.old ] && [ ! -L /$f.w12.old ] && verify /$f.w12.new $hash || exit 8
"
  save+="verify /$f ${live[$f]} && ln /$f /$f.w12.old || exit 2
"
  undo+="if [ -e /$f.w12.old ]; then
 if verify /$f ${live[$f]}; then rm -f /$f.w12.old; else mv -f /$f.w12.old /$f; fi
fi
verify /$f ${live[$f]} || failed=1
"
  swap+="mv -f /$f.w12.new /$f || exit 3
"
  check+="restorecon /$f && verify /$f $hash || exit 3
"
  drop+="rm -f /$f.w12.old
"
 done
 stopped=1
 for svc in "${services[@]}"; do remote "stop $svc" || true; done
 sleep 2
 for svc in "${services[@]}"; do [[ $(remote "getprop init.svc.$svc") == stopped ]] || exit 6; done
fi
if [[ -n $swap$install ]]; then
 remote "# ARC-transaction
verify(){ line=\$(sha256sum \"\$1\") && [ \"\${line%% *}\" = \"\$2\" ]; }
revert(){
 rc=\$?
 trap - EXIT HUP INT TERM
 failed=0
$undo
 sync
 [ \"\$failed\" = 0 ] || { echo 'Błąd odtworzenia vendor. Zachowaj kopie, nie restartuj.' >&2; exit 8; }
 exit \"\$rc\"
}
$guard
trap revert EXIT
trap 'exit 3' HUP INT TERM
$save
$swap
$check
sync || exit 3
$install
trap - EXIT HUP INT TERM
$drop
sync"
fi
restart
sleep 3
for svc in "${services[@]}"; do [[ $(remote "getprop init.svc.$svc") == running ]] || exit 6; done
stopped=0
for f in "${files[@]}"; do [[ $(rsha "$f") == "$(lsha "$src/$f")" ]] || exit 3; done
[[ $(rsha "$(apk_path)") == "$apk_hash" ]] || exit 3
echo "W12 ${1:-deploy} OK, zmieniono ${#changed[@]} plików vendor. Sprawdzono APK."
echo "Po zmianie polityki wymagany restart systemu i kontrola gniazda zgodnie z README."
