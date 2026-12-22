#!/bin/bash
# Dla Opusa po W7. Skrypt nie zmienia propów ani obrazu startowego.
set -euo pipefail
cd "$(dirname "$0")"
serial=${LUMIA:-<SERIAL>}
device=(adb -s "$serial")
backup=phone-backup
case ${1:-deploy} in
  deploy) src=new ;;
  rollback) src=$backup ;;
  *) exit 2 ;;
esac
files=(vendor/lib/libtalkman_windows_af.so vendor/lib/libtalkman_windows_color.so vendor/lib/hw/camera.msm8992.so)
cmp files.txt <(printf '%s\n' "${files[@]}")
for manifest in base new; do cmp files.txt <(awk '{print $2}' "$manifest.sha256"); done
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
while read -r hash file; do
 [[ $(rsha "$file") == "$hash" ]] || { echo "Nieprawidłowa baza W7 /$file" >&2; exit 2; }
done < prereq.sha256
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
services=(qcamerasvr camera-provider-2-4 cameraserver)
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
 for f in "${changed[@]}"; do remote "rm -f '/$f.w8tmp'" || echo "Sprawdź /$f.w8tmp" >&2; done
 if (( stopped )); then restart || echo "Sprawdź usługi aparatu" >&2; fi
 exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
if (( ${#changed[@]} )); then
 remote 'mount -o rw,remount /vendor' || "${device[@]}" remount
 for f in "${changed[@]}"; do
  "${device[@]}" push "$src/$f" "/$f.w8tmp"
  [[ $(rsha "$f.w8tmp") == "$(lsha "$src/$f")" ]] || exit 3
  remote "chown 0:0 '/$f.w8tmp' && chmod 0644 '/$f.w8tmp'"
 done
 stopped=1
 for svc in cameraserver camera-provider-2-4 qcamerasvr; do remote "stop $svc" || true; done
 sleep 2
 for svc in "${services[@]}"; do
  [[ $(remote "getprop init.svc.$svc") == stopped ]] || { echo "Nie zatrzymano $svc" >&2; exit 6; }
 done
 for f in "${changed[@]}"; do
  [[ $(rsha "$f") == "${live[$f]}" ]] || exit 2
  remote "mv -f '/$f.w8tmp' '/$f'"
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
echo "W8 ${1:-deploy} OK, zmieniono ${#changed[@]} plików"
