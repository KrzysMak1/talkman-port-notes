#!/bin/bash
# Tylko lokalne pliki. Przed uruchomieniem kopii zastąp cały transport.
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
# W13b: local files only; the adb transport is replaced below.
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
export fake="$t/device" LUMIA=<SERIAL>
mkdir -p "$fake/data/local/tmp" "$t/app"
cd "$t/app"
cp -r "$s"/deploy/{new,files.txt,*.sha256,deploy.sh,rollback.sh} .
sed -i 's/\badb\b/w13_mock/g' deploy.sh
if grep -w adb *.sh; then exit 1; fi
while read -r hash file; do
 mkdir -p "$fake/$(dirname "$file")"
 for base in "$s"/../W13-diagnostyka-domkniecie/deploy/new "$s"/../L2-lampa-sensor/deploy/vendor/new "$s"/../W{12,11,10,9,8,7,6,4,1}-*/deploy/new "$s"/../../../../android-19/out/target/product/talkman/obj/PACKAGING/target_files_intermediates/lineage_talkman-target_files-eng.builder/VENDOR/..; do
  [[ $file == vendor/lib/libtalkman_wineis_observer.so ]] && base="$s"/../../../../android-19/out/target/product/talkman/obj/PACKAGING/target_files_intermediates/lineage_talkman-target_files-eng.builder/VENDOR && f=${file#vendor/} || f=$file
  if [[ -f $base/$f && $(sha256sum "$base/$f" | cut -d" " -f1) == "$hash" ]]; then cp "$base/$f" "$fake/$file"; break; fi
 done
done < <(cat base.sha256 prereq.sha256)
(cd "$fake" && cat "$t/app/base.sha256" "$t/app/prereq.sha256" | sha256sum -c --quiet) || { echo "FAIL: brak plików bazy do testu"; exit 1; }
mkdir -p "$fake/data/app/~~abcdef==/test-1"
export base_apk="$fake/data/app/~~abcdef==/test-1/base.apk"
cp "$s"/../W13-diagnostyka-domkniecie/deploy/new/Aparat-Lumia-9669-w13.apk "$base_apk"
w13_mock(){
 [[ $1 == -s && $2 == <SERIAL> ]] || return 9
 shift 2
 echo "$*" >>"$fake/trace"
 case "$1" in
  get-state) echo device ;;
  install) [[ $2 == -r ]] || return 9
           if [[ $fault == install ]]; then return 7; fi
           if [[ ${!#} == phone-backup/* ]]; then [[ $3 == -d ]] || return 9; fi
           cp "${!#}" "$base_apk" ;;
  pull) cp "$fake$2" "$3" ;;
  push) cp "$2" "$fake$3" || return 1
        if [[ $fault == upload ]]; then echo x >> "$fake$3"; fi ;;
  shell)
   [[ $2 == -n ]] || return 9
   shift 2
   local cmd="$*" p q
   if [[ $cmd == '# ARC-transaction'* ]]; then
    (cd "$fake"
     restorecon(){ [[ $fault != relabel || $1 != vendor/lib/libtalkman_sensor_ack.so ]]; }
     sync(){ :; }
     mv(){
       if [[ $fault == rename && $2 == *sensor_ack.so.*.new ]]; then return 1; fi
       command mv "$@"
     }
     pm(){
       [[ $1 == install && $2 == -r ]] || return 9
       if [[ $fault == install ]]; then return 7; fi
       cp "${!#}" "$base_apk"
     }
     export -f restorecon sync mv pm
     cmd=${cmd//\/vendor\//vendor/}
     bash -c "${cmd//\/data\//data/}"
    )
    return $?
   fi
   cmd=${cmd//\'/}
   p=${cmd#* /}
   q=${cmd##* /}
   case "$cmd" in
    'getprop persist.camera.talkman.windowsarc') echo 1 ;;
    'ls -Z '*) if [[ $fault == label ]];then echo vendor_file;else echo u:object_r:talkman_arc_exec:s0;fi ;;
    'ps -AZ') if [[ $fault == domain ]];then echo wrong;else echo 'u:r:talkman_arc:s0 camera 11 talkman-icarosd';fi ;;
    'chcon '*) : ;;
    'pm path org.lineageos.lumiacamera') echo "package:${base_apk#"$fake"}" ;;
    'id -u') echo 0 ;;
    'getprop') echo '[persist.camera.talkman.windowsaf]: [1]' ;;
    'getprop init.svc.'*) if [[ $fault == stopped || -e "$fake/${cmd##*.}.off" ]]; then echo stopped; else echo running; fi ;;
    'sha256sum '*) sha256sum "$fake/$p" ;;
    'chown '*|'mount '*|'restorecon '*|sync) : ;;
    'stop '*) if [[ $fault == stop && $cmd == 'stop qcamerasvr' ]]; then return 1; fi
              touch "$fake/${cmd#stop }.off" ;;
    'start '*) rm -f "$fake/${cmd#start }.off" ;;
    'mv -f '*) if [[ $fault == rename && $q == *libtalkman_sensor_ack.so ]]; then return 1; fi
               mv -f "$fake/${p%% *}" "$fake/$q" ;;
    'rm -f '*) rm -f "$fake/$p" ;;
    *) echo "Nieznane polecenie $cmd" >&2; return 9 ;;
   esac ;;
  *) return 9 ;;
 esac
}
sleep(){ :; }
export -f sleep w13_mock
attempt(){
 local expected=$1 rc=0
 export fault=$2
 : > "$fake/trace"
 bash "$3.sh" >"$t/output" 2>&1 || rc=$?
 if [[ $rc != "$expected" ]]; then cat "$t/output" "$fake/trace"; echo "FAIL $fault $3 $expected != $rc"; exit 1; fi
 [[ -z $(find "$fake" \( -name '*.off' -o -name '*.w13b.*' \) -print -quit) ]]
 echo "PASS $3 $fault rc=$rc"
}
verify(){
 (cd "$fake"; sha256sum -c "$t/app/$1.sha256" >/dev/null)
}
no_push(){ if grep -q '^push ' "$fake/trace"; then exit 1; fi; }
verify base
verify prereq
for error in label domain stopped;do
 attempt 6 "$error" deploy
 no_push
 verify base
 [[ ! -e phone-backup ]]
done
attempt 4 missing rollback
no_push
for list in prereq base; do
 file=$(awk 'NR==1 {print $2}' "$list.sha256")
 cp "$fake/$file" "$t/save"
 echo bad >> "$fake/$file"
 attempt 2 "$list" deploy
 no_push
 mv "$t/save" "$fake/$file"
done
echo alien >"$base_apk"
attempt 2 foreign-apk deploy
no_push
cp "$s"/../W13-diagnostyka-domkniecie/deploy/new/Aparat-Lumia-9669-w13.apk "$base_apk"
attempt 3 upload deploy
verify base
attempt 6 stop deploy
verify base
for err in rename relabel;do
 attempt 3 "$err" deploy
 verify base
done
attempt 0 resume deploy
verify new
grep -q 'chmod 0644 .*libtalkman_wineis_warp.so.w13b.new' "$fake/trace"
grep -q 'stop qcamerasvr' "$fake/trace"
if grep -q '^install ' "$fake/trace"; then exit 1; fi
[[ $(grep -c '^push ' "$fake/trace") == $(wc -l < files.txt) ]]
for err in rename;do
 attempt 3 "$err" rollback
 verify new
done
attempt 0 repeat deploy
no_push
file=phone-backup/$(head -1 files.txt)
cp "$file" "$t/save"
echo x >> "$file"
attempt 4 corrupt rollback
no_push
mv "$t/save" "$file"
mv new staged-away
attempt 0 ok rollback
verify base
verify prereq
attempt 0 repeat rollback
no_push
