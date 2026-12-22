#!/bin/bash
# Tylko lokalne pliki. Przed uruchomieniem kopii zastąp cały transport.
set -euo pipefail
s=$(cd "$(dirname "$0")/.." && pwd)
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
export fake="$t/device" LUMIA=<SERIAL>
mkdir "$fake" "$t/app"
cd "$t/app"
cp -r "$s"/deploy/{new,files.txt,*.sha256,deploy.sh,rollback.sh} .
sed -i 's/\badb\b/w8_mock/g' deploy.sh
if grep -w adb *.sh; then exit 1; fi
while read -r hash file; do
 mkdir -p "$fake/$(dirname "$file")"
 for base in "$s"/../W{7,6,4,1}-*/deploy/new; do
  if [[ -f $base/$file ]]; then cp "$base/$file" "$fake/$file"; break; fi
 done
done < <(cat base.sha256 prereq.sha256)
w8_mock(){
 [[ $1 == -s && $2 == <SERIAL> ]] || return 9
 shift 2
 echo "$*" >>"$fake/trace"
 case "$1" in
  get-state) echo device ;;
  pull) cp "$fake$2" "$3" ;;
  push) cp "$2" "$fake$3" || return 1
        if [[ $fault == upload ]]; then echo x >> "$fake$3"; fi ;;
  shell)
   [[ $2 == -n ]] || return 9
   shift 2
   local cmd="$*" p q
   cmd=${cmd//\'/}
   p=${cmd#* /}
   q=${cmd##* /}
   case "$cmd" in
    'id -u') echo 0 ;;
    'getprop') echo '[persist.camera.talkman.windowsaf]: [1]' ;;
    'getprop init.svc.'*) if [[ -e "$fake/${cmd##*.}.off" ]]; then echo stopped; else echo running; fi ;;
    'sha256sum '*) sha256sum "$fake/$p" ;;
    'chown '*|'mount '*|'restorecon '*|sync) : ;;
    'stop '*) if [[ $fault == stop && $cmd == 'stop qcamerasvr' ]]; then return 1; fi
              touch "$fake/${cmd#stop }.off" ;;
    'start '*) rm -f "$fake/${cmd#start }.off" ;;
    'mv -f '*) if [[ $fault == rename && $q == *color.so ]]; then return 1; fi
               mv -f "$fake/${p%% *}" "$fake/$q" ;;
    'rm -f '*) rm -f "$fake/$p" ;;
    *) echo "Nieznane polecenie $cmd" >&2; return 9 ;;
   esac ;;
  *) return 9 ;;
 esac
}
sleep(){ :; }
export -f sleep w8_mock
attempt(){
 local expected=$1 rc=0
 export fault=$2
 : > "$fake/trace"
 bash "$3.sh" >"$t/output" 2>&1 || rc=$?
 if [[ $rc != "$expected" ]]; then cat "$t/output" "$fake/trace"; echo "FAIL $fault $3 $expected != $rc"; exit 1; fi
 [[ -z $(find "$fake" \( -name '*.off' -o -name '*.w8tmp' \) -print -quit) ]]
 echo "PASS $3 $fault rc=$rc"
}
verify(){ (cd "$fake"; sha256sum -c "$t/app/$1.sha256" >/dev/null); }
no_push(){ if grep -q '^push ' "$fake/trace"; then exit 1; fi; }
verify base
verify prereq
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
attempt 3 upload deploy
verify base
attempt 6 stop deploy
verify base
attempt 1 rename deploy
cmp "$fake/$(head -1 files.txt)" "new/$(head -1 files.txt)"
attempt 0 resume deploy
verify new
[[ $(grep -c '^push ' "$fake/trace") == 2 ]]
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
