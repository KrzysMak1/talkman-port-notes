#!/bin/bash
# deploy.sh / rollback.sh against a fake adb whose "phone" is a directory. No real device.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -r "$here/deploy/." "$tmp/pkg"
rm -rf "$tmp/pkg/phone-backup"
mapfile -t files < "$here/deploy/files.txt"
f=${files[0]} last=${files[2]}
mkdir -p "$tmp/phone/proc" "$tmp/phone/vendor/bin" "$tmp/phone/vendor/lib" "$tmp/bin" "$tmp/svc"
for x in "${files[@]}"; do cp "$here/build/before/$x" "$tmp/phone/$x"; done
chmod 0755 "$tmp"/phone/vendor/bin/*; chmod 0644 "$tmp"/phone/vendor/lib/*
printf 'x /vendor ext4 ro 0 0\n' > "$tmp/phone/proc/mounts"
cat > "$tmp/bin/adb" <<'ADB'
#!/bin/bash
shift 2
P=$FAKE_PHONE S=$FAKE_SVC
case $1 in
  get-state) echo device ;;
  root|wait-for-device|remount) ;;
  pull) cp "$P$2" "$3" ;;
  push)
    [[ -n ${FAKE_BREAK_PUSH:-} ]] && { echo broken > "$P$3"; exit 0; }
    cp "$2" "$P$3" ;;
  shell)
    shift; [[ $1 == -n ]] && shift
    cmd="$*"
    if [[ $cmd == '# X1-transaction'* ]]; then
      cd "$P"
      restorecon(){ [[ -z ${FAKE_BREAK_LABEL:-} || $1 != *"$FAKE_BREAK_LABEL" ]]; }
      sync(){ :; }
      mv(){ [[ -n ${FAKE_BREAK_MV:-} && $2 == *"$FAKE_BREAK_MV.x1new" ]] && return 1; command mv "$@"; }
      export -f restorecon sync mv
      bash -c "${cmd//\/vendor\//vendor/}"
      exit
    fi
    case $cmd in
      "id -u") echo 0 ;;
      "cat /proc/mounts") cat "$P/proc/mounts" ;;
      mount*|sync*) echo "$cmd" >> "$S/../mounts.log" ;;
      "ls -Z "*) echo "u:object_r:camera_exec:s0 x" ;;
      "getprop init.svc."*) n=${cmd#getprop init.svc.}; cat "$S/$n" 2>/dev/null || true ;;
      "stop "*) echo stopped > "$S/${cmd#stop }"; echo "$cmd" >> "$S/../svc.log" ;;
      "start "*) echo running > "$S/${cmd#start }"; echo "$cmd" >> "$S/../svc.log" ;;
      *)
        cmd=${cmd//"'/"/"'$P/"}
        restorecon(){ :; }; chown(){ :; }; chcon(){ :; }
        stat(){ echo "$(command stat -c %a "$3") 0:2000"; }
        eval "$cmd" ;;
    esac ;;
esac
ADB
chmod +x "$tmp/bin/adb"
export PATH="$tmp/bin:$PATH" FAKE_PHONE="$tmp/phone" FAKE_SVC="$tmp/svc" LUMIA=fake X1_SETTLE=0
services(){ for s in talkman-stock-awb-rear talkman-stock-af qcamerasvr cameraserver; do echo running > "$tmp/svc/$s"; done
  echo stopped > "$tmp/svc/talkman-stock-awb-front"; : > "$tmp/svc.log"; }
svcstate(){ cat "$tmp"/svc/*; }
state(){ (cd "$tmp/phone" && find vendor -type f -print0 | sort -z | xargs -0 sha256sum; find vendor -type f -exec stat -c '%a %n' {} +); }
run(){ bash "$tmp/pkg/$1" "${@:2}" > "$tmp/out" 2>&1; }
fail(){ echo "FAIL: $*"; cat "$tmp/out" 2>/dev/null || true; exit 1; }
services; base=$(state); svc0=$(svcstate)
run deploy.sh check || fail check
[[ $(state) == "$base" && ! -s $tmp/svc.log ]] || fail "check changed something"
! FAKE_BREAK_PUSH=1 run deploy.sh || fail "broken push accepted"
[[ $(state) == "$base" && ! -s $tmp/svc.log ]] || fail "broken push changed something"
rm -rf "$tmp/pkg/phone-backup"
for x in "${files[@]}"; do
  ! FAKE_BREAK_MV=$x run deploy.sh || fail "failed rename of $x accepted"
  [[ $(state) == "$base" && $(svcstate) == "$svc0" ]] || fail "failed rename of $x left changes or services down"
done
! FAKE_BREAK_LABEL=$last run deploy.sh || fail "failed relabel accepted"
[[ $(state) == "$base" && $(svcstate) == "$svc0" ]] || fail "failed relabel left changes"
[[ -z $(find "$tmp/phone" -name '*.x1*') ]] || fail "temporary left after failure"
: > "$tmp/mounts.log"
run deploy.sh || fail deploy
(cd "$tmp/phone" && sha256sum -c --quiet "$tmp/pkg/new.sha256") || fail "deploy sum"
[[ $(stat -c %a "$tmp/phone/$f") == 755 && $(stat -c %a "$tmp/phone/$last") == 644 ]] || fail mode
[[ $(svcstate) == "$svc0" ]] || fail "service states not restored"
! grep -q "start talkman-stock-awb-front" "$tmp/svc.log" || fail "started a service that was not running"
grep -q "ro,remount /vendor" "$tmp/mounts.log" || fail "not remounted ro"
[[ -z $(find "$tmp/phone" -name '*.x1*') ]] || fail "temporary left"
run deploy.sh || fail "second deploy"
run rollback.sh || fail rollback
[[ $(state) == "$base" && $(svcstate) == "$svc0" ]] || fail "rollback result differs"
echo "other version" > "$tmp/phone/$f"; before=$(state); : > "$tmp/svc.log"
! run deploy.sh || fail "deploy over unknown version"
[[ $(state) == "$before" && ! -s $tmp/svc.log ]] || fail "refused deploy changed something"
! run deploy.sh check || fail "check accepted unknown version"
run rollback.sh || fail "rollback over unknown"
[[ $(state) == "$base" ]] || fail "rollback over unknown differs"
ls "$tmp/pkg/phone-backup/replaced/$f".* >/dev/null || fail "unknown version not saved"
rm -rf "$tmp/pkg/phone-backup"
! run rollback.sh || fail "rollback without backup"
! LUMIA= run deploy.sh || fail "ran without serial"
# an unknown version of any one of the three files blocks the deploy
for x in "${files[@]}"; do
  services; rm -rf "$tmp/pkg/phone-backup"; cp "$tmp/phone/$x" "$tmp/keep"; echo other > "$tmp/phone/$x"
  before=$(state); ! run deploy.sh || fail "deploy over unknown $x"
  [[ $(state) == "$before" && ! -s $tmp/svc.log ]] || fail "refused deploy changed $x"
  cp "$tmp/keep" "$tmp/phone/$x"
done
echo "OK fake-adb: check, broken push, failed rename of each file, failed relabel, deploy, repeat, rollback, unknown base (each file), no backup"
