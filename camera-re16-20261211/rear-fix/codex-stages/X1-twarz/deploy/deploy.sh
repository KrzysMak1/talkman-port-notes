#!/bin/bash
# X1-twarz: mapy wag twarzy (0x494d84) w demonie AWB/AEC oraz AF na twarz (domyślnie wyłączony).
# Trzy pliki w /vendor, podmieniane razem w jednej transakcji.
# Nie zmienia propów, SELinux, obrazu startowego ani aplikacji i nie restartuje telefonu.
#   ./deploy.sh check     tylko porównanie sum
#   ./deploy.sh           kopia do phone-backup/ i wgranie
#   ./rollback.sh         powrót do kopii
# Nieznana wersja pliku na telefonie: nic nie jest zapisywane ani zatrzymywane.
set -euo pipefail
cd "$(dirname "$0")"
umask 077
serial=${LUMIA:-}
[[ -n $serial ]] || { echo "Ustaw LUMIA=<numer urządzenia z 'adb devices'>" >&2; exit 2; }
device=(adb -s "$serial")
backup=phone-backup
mode=${1:-deploy}
case $mode in
  deploy|check) src=new ;;
  rollback) src=$backup ;;
  *) echo "użycie: deploy.sh [deploy|rollback|check]" >&2; exit 2 ;;
esac
mapfile -t files < files.txt
[[ ${#files[@]} == 3 ]] || exit 2
declare -A old new live meta
while read -r h f; do old[$f]=$h; done < base.sha256
while read -r h f; do new[$f]=$h; done < new.sha256
for f in "${files[@]}"; do
  [[ $f == vendor/bin/* || $f == vendor/lib/* ]] || exit 2
  [[ -n ${old[$f]:-} && -n ${new[$f]:-} ]] || exit 2
done
[[ $mode == rollback ]] || (cd new && sha256sum -c --quiet ../new.sha256)
remote(){ "${device[@]}" shell -n "$@" | tr -d '\r'; }
rsha(){ { remote "sha256sum '/$1' 2>/dev/null" || true; } | cut -d' ' -f1; }
lsha(){ sha256sum "$1" | cut -d' ' -f1; }
rmeta(){ echo "$(remote "stat -c '%a %u:%g' '/$1'") $(remote "ls -Z '/$1'" | cut -d' ' -f1)"; }
[[ $("${device[@]}" get-state | tr -d '\r') == device ]] || { echo "Brak urządzenia $serial" >&2; exit 2; }
if [[ $(remote id -u) != 0 ]]; then "${device[@]}" root; "${device[@]}" wait-for-device; fi
[[ $(remote id -u) == 0 ]] || exit 2
bad=0
for f in "${files[@]}"; do
  live[$f]=$(rsha "$f"); [[ -n ${live[$f]} ]] || live[$f]=-
  case ${live[$f]} in
    "${new[$f]}") echo "nowy    /$f" ;;
    "${old[$f]}") echo "baza    /$f" ;;
    -) echo "BRAK    /$f"; bad=1 ;;
    *) echo "INNY    /$f ${live[$f]}"; bad=1 ;;
  esac
done
[[ $mode == check ]] && exit $bad
if [[ -f $backup/serial ]]; then
  [[ $(cat "$backup/serial") == "$serial" ]] || { echo "Kopia w $backup jest z innego telefonu" >&2; exit 4; }
elif [[ $mode == rollback ]]; then
  echo "Brak kopii dla tego telefonu" >&2; exit 4
fi
if [[ $mode == deploy ]]; then
  (( bad == 0 )) || { echo "Nieznana wersja na telefonie: nic nie zapisano. Zbuduj paczkę na aktualnej bazie." >&2; exit 2; }
  for f in "${files[@]}"; do
    [[ -e $backup/$f ]] && continue
    [[ ${live[$f]} == "${old[$f]}" ]] || { echo "Brak oryginału /$f, a kopii nie ma" >&2; exit 4; }
    mkdir -p "$backup/$(dirname "$f")"
    "${device[@]}" pull "/$f" "$backup/$f.part"
    mv "$backup/$f.part" "$backup/$f"
  done
  printf '%s\n' "$serial" > "$backup/serial"
fi
for f in "${files[@]}"; do
  [[ -f $backup/$f && $(lsha "$backup/$f") == "${old[$f]}" ]] || { echo "Brak lub uszkodzona kopia $f" >&2; exit 4; }
done
changed=()
for f in "${files[@]}"; do
  [[ ${live[$f]} == "$(lsha "$src/$f")" ]] || changed+=("$f")
done
(( ${#changed[@]} )) || { echo "Nic do zrobienia."; exit 0; }
for f in "${changed[@]}"; do
  h=${live[$f]}
  # Plik nieznanej wersji też wycofujemy, ale najpierw go zachowujemy.
  if [[ $mode == rollback && $h != - && $h != "${new[$f]}" && $h != "${old[$f]}" ]]; then
    mkdir -p "$backup/replaced/$(dirname "$f")"
    "${device[@]}" pull "/$f" "$backup/replaced/$f.${h:0:12}"
  fi
  if [[ $h != - ]]; then meta[$f]=$(rmeta "$f")
  elif [[ $f == vendor/bin/* ]]; then meta[$f]="755 0:2000 u:object_r:camera_exec:s0"
  else meta[$f]="644 0:0 u:object_r:vendor_file:s0"; fi
done
# Demony startują z propów; po podmianie wracają tylko te usługi, które działały.
running=()
for svc in talkman-stock-awb-rear talkman-stock-awb-front talkman-stock-af qcamerasvr cameraserver; do
  if [[ $(remote "getprop init.svc.$svc") == running ]]; then running+=("$svc"); fi
done
opts=$(remote cat /proc/mounts | awk '$2 == "/vendor" { o = $4 } END { print o }')
was_ro=0
[[ ,$opts, == *,ro,* ]] && was_ro=1
stopped=0
cleanup(){
  local rc=$? svc f
  trap - EXIT
  for f in "${changed[@]}"; do remote "rm -f '/$f.x1new'" || true; done
  if (( stopped )); then
    for svc in "${running[@]}"; do remote "start $svc" || echo "Uruchom usługę $svc ręcznie" >&2; done
  fi
  if (( was_ro )); then
    remote "sync; mount -o ro,remount /vendor" ||
      echo "Uwaga: /vendor został rw; po restarcie wróci do ro." >&2
  fi
  exit $rc
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
remote "mount -o rw,remount /vendor" || "${device[@]}" remount
save='' undo='' swap='' check='' drop=''
for f in "${changed[@]}"; do
  want=$(lsha "$src/$f")
  read -r m owner context <<<"${meta[$f]}"
  "${device[@]}" push "$src/$f" "/$f.x1new"
  [[ $(rsha "$f.x1new") == "$want" ]] || { echo "Błąd przesyłania /$f" >&2; exit 3; }
  remote "chown $owner '/$f.x1new' && chmod $m '/$f.x1new'"
  if [[ ${live[$f]} == - ]]; then
    save+=$'\n'
    undo+="rm -f /$f"$'\n'
  else
    save+="rm -f /$f.x1old; ln /$f /$f.x1old || exit 3"$'\n'
    undo+="[ -e /$f.x1old ] && { verify /$f ${live[$f]} && rm -f /$f.x1old || mv -f /$f.x1old /$f; }; verify /$f ${live[$f]} || failed=1"$'\n'
  fi
  swap+="mv -f /$f.x1new /$f || exit 3"$'\n'
  check+="restorecon /$f && verify /$f $want || exit 3"$'\n'
  drop+="rm -f /$f.x1old"$'\n'
done
stopped=1
for svc in "${running[@]}"; do remote "stop $svc"; done
# Jedna transakcja na telefonie: błąd dowolnego pliku (albo zerwane adb) przywraca wszystkie.
remote "# X1-transaction
verify(){ line=\$(sha256sum \"\$1\") && [ \"\${line%% *}\" = \"\$2\" ]; }
revert(){
 rc=\$?
 trap - EXIT HUP INT TERM
 failed=0
$undo
 sync
 [ \$failed = 0 ] || { echo 'Nie udalo sie przywrocic vendor. Zachowaj kopie, nie restartuj.' >&2; exit 8; }
 exit \$rc
}
trap revert EXIT
trap 'exit 3' HUP INT TERM
$save
$swap
$check
sync || exit 3
trap - EXIT HUP INT TERM
$drop
sync" || { echo "Podmiana nieudana; poprzednie pliki przywrócone. Sprawdź ./deploy.sh check" >&2; exit 3; }
for f in "${changed[@]}"; do
  read -r m owner context <<<"${meta[$f]}"
  [[ $(rmeta "$f") == "${meta[$f]}" ]] || remote "chcon '$context' '/$f'"
  [[ $(rsha "$f") == "$(lsha "$src/$f")" ]] || { echo "Błąd weryfikacji /$f: uruchom rollback.sh, nie restartuj" >&2; exit 3; }
  [[ $(rmeta "$f") == "${meta[$f]}" ]] || { echo "Inne prawa lub kontekst /$f: $(rmeta "$f"), było ${meta[$f]}" >&2; exit 3; }
done
for svc in "${running[@]}"; do remote "start $svc"; done
stopped=0
sleep "${X1_SETTLE:-3}"
for svc in "${running[@]}"; do
  [[ $(remote "getprop init.svc.$svc") == running ]] || { echo "Usługa $svc nie działa: uruchom rollback.sh" >&2; exit 6; }
done
echo "X1-twarz $mode OK, zmieniono ${#changed[@]} plików. Zalecany restart telefonu przed testem."
