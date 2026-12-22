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
sed -i 's/\badb\b/w9_mock/g' deploy.sh
if grep -w adb *.sh; then exit 1; fi
while read -r hash file; do
 mkdir -p "$fake/$(dirname "$file")"
 if [[ -f $s/orig/${file##*/} ]]; then cp "$s/orig/${file##*/}" "$fake/$file"; continue; fi
 for base in "$s"/../W{8,7,6,4,1}-*/deploy/new; do
  if [[ -f $base/$file ]]; then cp "$base/$file" "$fake/$file"; break; fi
 done
done < <(cat base.sha256 prereq.sha256)
prod=$s/../../../../android-19/out/target/product/talkman
for f in system/etc/selinux/plat_sepolicy_and_mapping.sha256 system/system_ext/etc/selinux/system_ext_sepolicy_and_mapping.sha256 vendor/etc/selinux/precompiled_sepolicy.{plat,system_ext}_sepolicy_and_mapping.sha256; do
 mkdir -p "$fake/$(dirname "$f")"; cp "$prod/$f" "$fake/$f"; done
w9_mock(){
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
   if [[ $cmd == '# W9-transaction'* ]]; then
    (cd "$fake"
     restorecon(){ [[ $1 != vendor/bin/talkman-icarosd ]]; }
     chcon(){ :; }
     sync(){ :; }
     mv(){
       if [[ $fault == rename && $2 == *precompiled_sepolicy.w9.new ]]; then return 1; fi
       command mv "$@"
     }
     export -f restorecon chcon sync mv
     bash -c "${cmd//\/vendor\//vendor/}"
    )
    return $?
   fi
   cmd=${cmd//\'/}
   p=${cmd#* /}
   q=${cmd##* /}
   case "$cmd" in
    'getprop persist.camera.talkman.windowsarc') echo 1 ;;
    'ls -Z '*) if [[ $fault == label && ! -e $fake/relabel ]]; then echo vendor_file; else echo u:object_r:talkman_arc_exec:s0; fi ;;
    'ps -AZ') echo 'u:r:talkman_arc:s0 camera 11 talkman-icarosd' ;;
    'restorecon '*) touch "$fake/relabel" ;;
    'chcon '*) : ;;
    'id -u') echo 0 ;;
    'getprop') echo '[persist.camera.talkman.windowsaf]: [1]' ;;
    'getprop init.svc.'*) if [[ $fault == stopped || -e "$fake/${cmd##*.}.off" ]]; then echo stopped; else echo running; fi ;;
    'sha256sum '*) sha256sum "$fake/$p" ;;
    'chown '*|'mount '*|'restorecon '*|sync) : ;;
    'stop '*) if [[ $fault == stop && $cmd == 'stop qcamerasvr' ]]; then return 1; fi
              touch "$fake/${cmd#stop }.off" ;;
    'start '*) rm -f "$fake/${cmd#start }.off" ;;
    'mv -f '*) if [[ $fault == rename && $q == *icarosd ]]; then return 1; fi
               mv -f "$fake/${p%% *}" "$fake/$q" ;;
    'rm -f '*) rm -f "$fake/$p" ;;
    *) echo "Nieznane polecenie $cmd" >&2; return 9 ;;
   esac ;;
  *) return 9 ;;
 esac
}
sleep(){ :; }
export -f sleep w9_mock
attempt(){
 local expected=$1 rc=0
 export fault=$2
 : > "$fake/trace"
 bash "$3.sh" "${@:4}" >"$t/output" 2>&1 || rc=$?
 if [[ $rc != "$expected" ]]; then cat "$t/output" "$fake/trace"; echo "FAIL $fault $3 $expected != $rc"; exit 1; fi
 if [[ $fault == stale ]]; then return 0; fi
 [[ -z $(find "$fake" \( -name '*.off' -o -name '*.w9.*' \) -print -quit) ]]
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
stale="$fake/vendor/etc/selinux/precompiled_sepolicy.w9.old"
echo stale > "$stale"
attempt 8 stale deploy
verify base
[[ $(cat "$stale") == stale ]]
rm "$stale"
[[ -z $(find "$fake" -name '*.w9.*' -print -quit) ]]
echo 'PASS stale .old retained, no rename'
attempt 3 rename deploy
verify base
f=$fake/system/etc/selinux/plat_sepolicy_and_mapping.sha256
cp "$f" "$t/plat"; echo bad >"$f"
attempt 2 bad-platform deploy
no_push
cp "$t/plat" "$f"
attempt 0 ok deploy
verify new
[[ $(grep -c '^push ' "$fake/trace") == 7 ]]
! grep -E ' (stop|start) |init.svc' "$fake/trace" || exit 1
attempt 0 repeat deploy
no_push
attempt 7 label deploy --po-restarcie
attempt 0 post deploy --po-restarcie
attempt 6 stopped deploy --po-restarcie
file=phone-backup/$(head -1 files.txt)
cp "$file" "$t/save"; echo bad >"$file"
attempt 4 corrupt rollback
no_push
cp "$t/save" "$file"
mv new staged-away
attempt 3 rename rollback
verify new
attempt 0 ok rollback
verify base
verify prereq
attempt 0 repeat rollback
no_push
