#!/bin/bash
# Cała komunikacja jest funkcją powłoki. W kopii testowej podmieniamy
# również nazwę polecenia, żeby żaden błąd PATH nie mógł wysłać ruchu.
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
base=${1:-W1}
case "$base" in
 W1) prior="$s/../W1-paczka-wdrozenia/deploy/new" ;;
 W5) prior="$s/../W5-af-ae-ciemno/deploy/new" ;;
 *) exit 2 ;;
esac
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
export FAKE="$t/device"
unset LUMIA
mkdir -p "$FAKE" "$t/app"
cp -r "$s/deploy/"{deploy.sh,rollback.sh,new,new.sha256,files.txt} "$t/app/"
sed -i 's/\badb\b/w4_mock/g' "$t/app/deploy.sh"
! grep -w adb "$t/app/deploy.sh" || exit 1
sleep() { :; }
w4_mock(){
 echo "$*" >>"$FAKE/log"
 if [[ $1 == connect ]]; then [[ $2 == <PHONE-IP>:5555 ]]; return; fi
 [[ $1 == -s && $2 == <PHONE-IP>:5555 ]] || return 91
 shift 2
 case "$1" in
  get-state) echo device ;;
  root) touch "$FAKE/root" ;;
  pull) cp "$FAKE$2" "$3" ;;
  push) [[ -f $FAKE/rw && $3 == *.w4tmp ]] || return 92
   cp "$2" "$FAKE$3"
   if [[ ${BAD_PUSH:-0} == 1 ]]; then echo X >>"$FAKE$3"; fi ;;
  shell)
   [[ $2 == -n ]] || return 93
   shift 2
   local cmd="$*" rest f
   cmd=${cmd//\'/}
   case "$cmd" in
    'id -u') if [[ -f $FAKE/root ]]; then echo 0; else echo 2000; fi ;;
    'getprop') echo '[persist.camera.talkman.windowsaf]: [1]' ;;
    'getprop persist.camera.talkman.windowsaf') echo 1 ;;
    'getprop init.svc.'*) if [[ -f $FAKE/${cmd##*.} ]]; then echo stopped; else echo running; fi ;;
    'sha256sum '*) sha256sum "$FAKE/${cmd#* /}" ;;
    'mount -o rw,remount /vendor') touch "$FAKE/rw" ;;
    'stop cameraserver && stop camera-provider-2-4 && stop qcamerasvr && stop talkman-stock-af')
     touch "$FAKE"/{cameraserver,camera-provider-2-4,qcamerasvr,talkman-stock-af} ;;
    'start '*) rm "$FAKE/${cmd#start }" ;;
    'chown 0:2000 /vendor/bin/talkman-stock-afd.w4tmp && chmod 0755 /vendor/bin/talkman-stock-afd.w4tmp'|'chown 0:0 /vendor/lib/libtalkman_windows_af.so.w4tmp && chmod 0644 /vendor/lib/libtalkman_windows_af.so.w4tmp') : ;;
    'mv -f '*)
     [[ -f $FAKE/qcamerasvr && -f $FAKE/talkman-stock-af ]] || return 94
     rest=${cmd#mv -f }; f=${rest##* }
     [[ ${rest%% *} == "$f.w4tmp" ]] || return 95
     mv "$FAKE$f.w4tmp" "$FAKE$f" ;;
    'restorecon /vendor/'*|sync) : ;;
    *) echo "unexpected $cmd" >&2; return 96 ;;
   esac ;;
  *) return 97 ;;
 esac
}
export -f sleep w4_mock
cd "$t/app"
mapfile -t files < files.txt
for f in "${files[@]}"; do mkdir -p "$FAKE/$(dirname "$f")"; cp "$prior/$f" "$FAKE/$f"; done
same(){ for f in "${files[@]}"; do cmp "$1/$f" "$2/$f"; done; }
reject(){ local rc=0; bash "$2" >"$t/reject" 2>&1 || rc=$?; [[ $1 == "$rc" ]] || { cat "$t/reject"; exit 1; }; }
reject 4 rollback.sh
if [[ $base == W1 ]]; then
 cp "$s/../W5-af-ae-ciemno/deploy/new/${files[1]}" "$FAKE/${files[1]}"
 reject 2 deploy.sh
 cp "$prior/${files[1]}" "$FAKE/${files[1]}"
fi
echo X >>"$FAKE/${files[0]}"
reject 2 deploy.sh
cp "$prior/${files[0]}" "$FAKE/${files[0]}"
! grep -q ' push ' "$FAKE/log" || exit 1
BAD_PUSH=1 reject 3 deploy.sh
same "$FAKE" "$prior"
! grep -q ' stop cameraserver' "$FAKE/log" || exit 1
: >"$FAKE/log"
bash deploy.sh
same phone-backup "$prior"
same "$FAKE" new
(cd phone-backup && sha256sum -c backup.sha256)
bash deploy.sh
[[ $(grep -c ' push ' "$FAKE/log") == 2 ]]
same phone-backup "$prior"
echo X >>"phone-backup/${files[0]}"
reject 4 rollback.sh
same "$FAKE" new
cp "$prior/${files[0]}" "phone-backup/${files[0]}"
bash rollback.sh
same "$FAKE" "$prior"
[[ $(grep -c ' push ' "$FAKE/log") == 4 ]]
# Przerwanie po zmianie nazwy jednego pliku.
cp "new/${files[0]}" "$FAKE/${files[0]}"
bash deploy.sh
same "$FAKE" new
bash rollback.sh
same "$FAKE" "$prior"
echo "PASS W4 mock, $base baseline, staged SHA, services, idempotence, backup and rollback"
