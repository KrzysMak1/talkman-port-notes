#!/bin/bash
# Dla Opusa po W9. Skrypt nie zmienia propów ani obrazu startowego.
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
files=(vendor/lib/hw/camera.msm8992.so vendor/bin/talkman-icarosd)
pkg=org.lineageos.lumiacamera
apk=Aparat-Lumia-9666-w10.apk
oldapk=Aparat-Lumia-9665-w7.apk
cmp files.txt <(printf '%s\n' "${files[@]}")
diff -u <(cat files.txt; echo "$oldapk") <(awk '{print $2}' base.sha256)
diff -u <(cat files.txt; echo "$apk") <(awk '{print $2}' new.sha256)
if [[ $src == new ]]; then (cd new; sha256sum -c ../new.sha256); fi
declare -A installed
while read -r hash file; do installed[$file]=$hash; done < new.sha256
[[ $(wc -l < prereq.sha256) == 11 ]] || exit 2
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
 [[ $(rsha "$file") == "$hash" ]] || { echo "Nieprawidłowa baza W9 /$file" >&2; exit 2; }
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
services=(qcamerasvr cameraserver)
if [[ $(remote "getprop persist.camera.talkman.windowsarc") == 1 ]]; then
 services+=(talkman-icarosd)
fi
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
 for f in "${changed[@]}"; do remote "rm -f '/$f.w10tmp'" || echo "Sprawdź /$f.w10tmp" >&2; done
 if (( stopped )); then restart || echo "Sprawdź usługi aparatu" >&2; fi
 exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
replace_apk(){
 local target=$1 path
 shift
 path=$(apk_path)
 [[ $(rsha "$path") == "$apk_live" ]] || exit 2
 if [[ $apk_live != "$(lsha "$target")" ]]; then
  "${device[@]}" install -r "$@" "$target"
 fi
 path=$(apk_path)
 [[ $(rsha "$path") == "$(lsha "$target")" ]] || exit 3
}
# On rollback, handle a refused downgrade before replacing vendor files.
if [[ $src == "$backup" ]]; then replace_apk "$backup/$oldapk" -d; fi
if (( ${#changed[@]} )); then
 remote 'mount -o rw,remount /vendor' || "${device[@]}" remount
 for f in "${changed[@]}"; do
  "${device[@]}" push "$src/$f" "/$f.w10tmp"
  [[ $(rsha "$f.w10tmp") == "$(lsha "$src/$f")" ]] || exit 3
  mode=0644
  if [[ $f == vendor/bin/* ]]; then mode=0755; fi
  remote "chown 0:0 '/$f.w10tmp' && chmod $mode '/$f.w10tmp'"
 done
 stopped=1
 for svc in "${services[@]}"; do remote "stop $svc" || true; done
 sleep 2
 for svc in "${services[@]}"; do
  [[ $(remote "getprop init.svc.$svc") == stopped ]] || { echo "Nie zatrzymano $svc" >&2; exit 6; }
 done
 for f in "${changed[@]}"; do
  [[ $(rsha "$f") == "${live[$f]}" ]] || exit 2
  remote "mv -f '/$f.w10tmp' '/$f'"
  [[ $(rsha "$f") == "$(lsha "$src/$f")" ]] || exit 3
 done
fi
# Ponów nadanie etykiet również po przerwaniu między mv a restorecon.
for f in "${files[@]}"; do remote "restorecon '/$f'"; done
if (( stopped )); then remote sync; fi
restart
sleep 3
for svc in "${services[@]}"; do [[ $(remote "getprop init.svc.$svc") == running ]] || exit 6; done
stopped=0
for f in "${files[@]}"; do [[ $(rsha "$f") == "$(lsha "$src/$f")" ]] || exit 3; done
if [[ $src == new ]]; then replace_apk "new/$apk"; fi
echo "W10 ${1:-deploy} OK, zmieniono ${#changed[@]} plików vendor. Sprawdzono APK."
