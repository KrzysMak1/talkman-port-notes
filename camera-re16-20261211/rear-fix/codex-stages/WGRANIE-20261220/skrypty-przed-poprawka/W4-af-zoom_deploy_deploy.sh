#!/bin/bash
# W4 — jedynie para AF. Uruchamia operator po zamknięciu aparatu.
set -euo pipefail
cd "$(dirname "$0")"
serial=${LUMIA:-<PHONE-IP>:5555}
device=(adb -s "$serial")
backup=phone-backup
files=(vendor/lib/libtalkman_windows_af.so vendor/bin/talkman-stock-afd)
w1=(8e1f2e0318ffc601e1c2d5c5391fbe32964477618c7cd9fd5ec43998e553400b 86a2fd5cd410101467f2cf922c86a1e23012acbb626b1f6c9d6fcab45a9bd12e)
w5=(fa2b8e2c9608756fbe42c750debc563b8a0b181e4bfaf4f5c04636dc380109d2 89a3f6dfcca363638b3ad0844b6cdb9fd2a3894c22c8193c16ae6a9973113b1d)
cmp files.txt <(printf '%s\n' "${files[@]}")
(cd new && sha256sum "${files[@]}") | cmp new.sha256 -
case "${1:-deploy}" in
 deploy) source_dir=new; (cd new && sha256sum -c ../new.sha256) ;;
 rollback) source_dir=$backup ;;
 *) exit 2 ;;
esac
wait_device() {
 for ((i=0;i<30;i++)); do
  if [[ $serial == *:* ]]; then adb connect "$serial" >/dev/null 2>&1 || true; fi
  if [[ $("${device[@]}" get-state 2>/dev/null | tr -d '\r') == device ]]; then return; fi
  sleep 2
 done
 echo "Brak urządzenia $serial" >&2; exit 2
}
remote() { "${device[@]}" shell -n "$@" | tr -d '\r'; }
remote_sha() { remote "sha256sum '/$1'" | cut -d' ' -f1; }
local_sha() { sha256sum "$1" | cut -d' ' -f1; }
wait_device
if [[ $(remote id -u) != 0 ]]; then
 "${device[@]}" root || true
 sleep 3
 wait_device
fi
[[ $(remote id -u) == 0 ]] || exit 2
# W4 zawiera zmiany W5. Cofanie zawsze przywraca faktyczny komplet z telefonu.
# Wznowienie po przerwaniu dopuszcza W4 tylko ze sprawdzoną kopią oryginału.
changed=()
base=
for i in 0 1; do
 f=${files[i]}
 current=$(remote_sha "$f")
 prior=$current
 if [[ -f $backup/$f ]]; then
  prior=$(local_sha "$backup/$f")
 elif [[ $source_dir == "$backup" || $current == "$(local_sha "new/$f")" ]]; then
  echo "Brak kopii /$f" >&2; exit 4
 fi
 if [[ $prior == "${w1[i]}" ]]; then version=W1
 elif [[ $prior == "${w5[i]}" ]]; then version=W5
 elif [[ -f $backup/$f ]]; then echo "Uszkodzona kopia /$f" >&2; exit 4
 else echo "Nieznana wersja /$f" >&2; exit 2
 fi
 [[ -z $base || $base == "$version" ]] || { echo "Niespójna para AF" >&2; exit 2; }
 base=$version
 baseline[i]=$prior
done
echo "Baza AF $base"
for i in 0 1; do
 f=${files[i]}
 current=$(remote_sha "$f")
 new=$(local_sha "new/$f")
 old=${baseline[i]}
 if [[ $current != "$old" && $current != "$new" ]]; then
  echo "Nieznana wersja /$f. Wymagana zgodność z kopią lub W4." >&2; exit 2
 fi
 if [[ $source_dir == new && $current == "$old" && ! -e "$backup/$f" ]]; then
  mkdir -p "$backup/$(dirname "$f")"
  "${device[@]}" pull "/$f" "$backup/$f.partial"
  [[ $(local_sha "$backup/$f.partial") == "$old" ]] || exit 4
  mv "$backup/$f.partial" "$backup/$f"
 fi
 [[ -f $backup/$f && $(local_sha "$backup/$f") == "$old" ]] || {
  echo "Brak zweryfikowanej kopii $base dla $f" >&2; exit 4; }
 if [[ $current != "$(local_sha "$source_dir/$f")" ]]; then changed+=("$f"); fi
done
if [[ $source_dir == new ]]; then
 (cd "$backup" && sha256sum "${files[@]}" > backup.sha256)
 remote getprop | grep 'camera.talkman' > "$backup/props-$(date +%s).txt" || true
fi
echo "Pliki do podmiany: ${#changed[@]}"
if (( ${#changed[@]} )); then
 remote 'mount -o rw,remount /vendor' || "${device[@]}" remount
 # Sprawdź obie kopie przed zatrzymaniem usług i zmianą nazw.
 for f in "${changed[@]}"; do
  "${device[@]}" push "$source_dir/$f" "/$f.w4tmp"
  [[ $(remote_sha "$f.w4tmp") == "$(local_sha "$source_dir/$f")" ]] || {
   echo "SHA MISMATCH $f" >&2; exit 3; }
  if [[ $f == vendor/bin/* ]]; then
   remote "chown 0:2000 '/$f.w4tmp' && chmod 0755 '/$f.w4tmp'"
  else
   remote "chown 0:0 '/$f.w4tmp' && chmod 0644 '/$f.w4tmp'"
  fi
 done
 remote 'stop cameraserver && stop camera-provider-2-4 && stop qcamerasvr && stop talkman-stock-af'
 for f in "${changed[@]}"; do
  remote "mv -f '/$f.w4tmp' '/$f'"
  remote "restorecon '/$f'"
  [[ $(remote_sha "$f") == "$(local_sha "$source_dir/$f")" ]] || exit 3
 done
 remote sync
fi
# Także wznowienie po przerwaniu między zmianą nazw a uruchomieniem usług.
services=(qcamerasvr camera-provider-2-4 cameraserver)
if [[ $(remote getprop persist.camera.talkman.windowsaf) == 1 ]]; then
 services=(talkman-stock-af "${services[@]}")
fi
for svc in "${services[@]}"; do
 if [[ $(remote "getprop init.svc.$svc") != running ]]; then remote "start $svc"; fi
done
sleep 3
for svc in "${services[@]}"; do
 st=$(remote "getprop init.svc.$svc")
 echo "init.svc.$svc=$st"
 [[ $st == running ]] || exit 6
done
echo "W4 ${1:-deploy} OK"
