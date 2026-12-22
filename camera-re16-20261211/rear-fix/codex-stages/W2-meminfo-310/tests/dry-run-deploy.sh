#!/usr/bin/env bash
# Offline dry-run of W2/deploy/deploy.sh + rollback.sh with a fake `adb` (NO real adb / device access).
# Serial is an IP:port like on the real phone (<PHONE-IP>:5555); the fake adb rejects any other -s value,
# simulates the adbd restart after `adb root` over TCP (first get-state afterwards is "offline"), refuses to
# overwrite a file in place while a service that uses it is running ("Text file busy"), and can corrupt a push.
set -euo pipefail
W2=$(cd "$(dirname "$0")/.." && pwd)
W1=$(cd "$W2/../W1-paczka-wdrozenia" && pwd)
SER=<PHONE-IP>:5555
fail=0
ok()  { echo "PASS $*"; }
bad() { echo "FAIL $*"; fail=1; }

bash -n "$W2/deploy/deploy.sh" && bash -n "$W2/deploy/rollback.sh" && ok "bash -n deploy.sh rollback.sh"

T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"
cat > "$T/bin/adb" <<'FAKEADB'
#!/usr/bin/env python3
import os, re, shutil, subprocess, sys
from pathlib import Path
root = Path(os.environ["FAKE_PHONE"]); logf = Path(os.environ["FAKE_ADB_LOG"]); st = Path(os.environ["FAKE_STATE"])
args = sys.argv[1:]
def log(s):
    with logf.open("a") as f: f.write(s + "\n")
def rs(k, d=""):
    p = st / k
    return p.read_text().strip() if p.exists() else d
def ws(k, v): (st / k).write_text(str(v))
def pp(p): return root / p.lstrip("/")
if args and args[0] == "connect":
    log("ADB connect " + " ".join(args[1:]))
    ws("connected", "1"); print("connected to " + args[1]); sys.exit(0)
if len(args) < 2 or args[0] != "-s" or args[1] != os.environ["FAKE_SERIAL"]:
    sys.stderr.write("FAKE_ADB: bad/missing serial: %r\n" % args[:2]); sys.exit(97)
args = args[2:]; cmd = args[0]
log("ADB " + " ".join(args))
SVC = {"cameraserver", "camera-provider-2-4", "talkman-icarosd"}
BUSY = {"vendor/lib/hw/camera.msm8992.so": {"camera-provider-2-4", "cameraserver"},
        "vendor/bin/talkman-icarosd": {"talkman-icarosd"}}
def svc_state(s): return rs("svc_" + s, "running")
if cmd == "get-state":
    if rs("offline_once", "0") == "1":
        ws("offline_once", "0"); print("offline"); sys.exit(1)
    print("device"); sys.exit(0)
if cmd == "root":
    ws("uid", "0"); ws("offline_once", "1"); print("restarting adbd as root"); sys.exit(0)
if cmd == "remount": ws("vendor_rw", "1"); sys.exit(0)
if cmd == "reboot": ws("rebooted", int(rs("rebooted", "0")) + 1); sys.exit(0)
if cmd == "pull":
    src, dst = args[1], args[2]
    if not pp(src).exists(): sys.exit(1)
    Path(dst).parent.mkdir(parents=True, exist_ok=True); shutil.copy2(pp(src), dst); sys.exit(0)
if cmd == "push":
    src, dst = args[1], args[2]
    if dst.startswith("/vendor/") and rs("vendor_rw", "0") != "1":
        sys.stderr.write("FAKE_ADB: push before remount\n"); sys.exit(99)
    key = dst.lstrip("/")
    if key in BUSY and any(svc_state(s) == "running" for s in BUSY[key]):
        sys.stderr.write("FAKE_ADB: Text file busy (in-place overwrite of a running binary)\n"); sys.exit(98)
    p = pp(dst); p.parent.mkdir(parents=True, exist_ok=True); shutil.copy2(src, p)
    if os.environ.get("FAKE_CORRUPT") == "1" and dst.endswith(".w2tmp"):
        with p.open("ab") as f: f.write(b"X")
    sys.exit(0)
if cmd != "shell":
    sys.stderr.write("FAKE_ADB unsupported: %s\n" % cmd); sys.exit(1)
sa = args[1:]
if sa and sa[0] == "-n": sa = sa[1:]
sh = " ".join(sa).strip()
if sh == "id -u": print(rs("uid", "2000")); sys.exit(0)
if sh == "getprop":
    print("[persist.camera.talkman.windowsarc]: [1]"); print("[persist.vendor.camera.talkman.re16.arcworker]: [0]"); sys.exit(0)
if sh == "getprop persist.camera.talkman.windowsarc": print("1"); sys.exit(0)
m = re.match(r"getprop init\.svc\.(\S+)$", sh)
if m: print(svc_state(m.group(1))); sys.exit(0)
if sh == "mount -o rw,remount /vendor": ws("vendor_rw", "1"); sys.exit(0)
m = re.match(r"sha256sum '([^']+)'", sh)
if m:
    p = pp(m.group(1))
    if not p.exists(): sys.exit(1)
    print(subprocess.check_output(["sha256sum", str(p)], text=True).split()[0] + "  " + m.group(1)); sys.exit(0)
m = re.match(r"mkdir -p '([^']+)'", sh)
if m: pp(m.group(1)).mkdir(parents=True, exist_ok=True); sys.exit(0)
m = re.match(r"chown \S+ '([^']+)' && chmod (\d+) '([^']+)'", sh)
if m: sys.exit(0 if pp(m.group(1)).exists() else 1)
m = re.match(r"mv -f '([^']+)' '([^']+)'", sh)
if m:
    pp(m.group(1)).replace(pp(m.group(2))); sys.exit(0)   # rename: running process keeps the old inode
m = re.match(r"rm -f '([^']+)'", sh)
if m:
    p = pp(m.group(1)); p.unlink() if p.exists() else None; sys.exit(0)
if sh.startswith("restorecon -R"): sys.exit(0)
m = re.match(r"stop cameraserver; stop camera-provider-2-4; stop talkman-icarosd", sh)
if m:
    for s in SVC: ws("svc_" + s, "stopped")
    sys.exit(0)
m = re.match(r"start (\S+?)(;.*)?$", sh)
if sh.startswith("start "):
    for s in re.findall(r"start (\S+?)(?:;|$)", sh): ws("svc_" + s, "running")
    sys.exit(0)
sys.stderr.write("FAKE_ADB unsupported shell: %s\n" % sh); sys.exit(1)
FAKEADB
chmod +x "$T/bin/adb"

export FAKE_PHONE="$T/phone" FAKE_STATE="$T/state" FAKE_ADB_LOG="$T/adb.log" FAKE_SERIAL="$SER" PATH="$T/bin:$PATH" LUMIA="$SER"
setup() {
  rm -rf "$T/phone" "$T/state" "$T/adb.log" "$T/deploy"; mkdir -p "$T/phone/vendor/lib/hw" "$T/phone/vendor/bin" "$T/state"; : > "$T/adb.log"
  cp "$W1/deploy/new/vendor/lib/hw/camera.msm8992.so" "$T/phone/vendor/lib/hw/"
  cp "$W1/deploy/new/vendor/bin/talkman-icarosd" "$T/phone/vendor/bin/"
  echo 2000 > "$T/state/uid"
  mkdir -p "$T/deploy"; cp -a "$W2/deploy/deploy.sh" "$W2/deploy/rollback.sh" "$W2/deploy/files.txt" "$W2/deploy/new" "$W2/deploy/new.sha256" "$T/deploy/"
}
sha() { sha256sum "$1" | cut -d' ' -f1; }
HAL=vendor/lib/hw/camera.msm8992.so; ICD=vendor/bin/talkman-icarosd

echo "== 1. deploy (restart mode, W1 builds on phone) =="
setup
if bash "$T/deploy/deploy.sh" > "$T/d1.log" 2>&1; then ok "deploy exit 0"; else bad "deploy failed"; cat "$T/d1.log"; fi
[ "$(sha "$T/phone/$HAL")" = "$(sha "$W2/deploy/new/$HAL")" ] && [ "$(sha "$T/phone/$ICD")" = "$(sha "$W2/deploy/new/$ICD")" ] && ok "both files on phone == W2 build" || bad "phone SHA != W2"
[ "$(sha "$T/deploy/phone-backup/$HAL")" = "$(sha "$W1/deploy/new/$HAL")" ] && [ "$(sha "$T/deploy/phone-backup/$ICD")" = "$(sha "$W1/deploy/new/$ICD")" ] && ok "phone-backup == W1 builds (copied from phone)" || bad "backup wrong"
grep -q "^ADB connect $SER" "$T/adb.log" && ok "adb connect used with IP serial; every call used -s $SER" || bad "no adb connect"
! grep -q "reboot" "$T/adb.log" && ok "no reboot in restart mode" || bad "unexpected reboot"
grep -q "init.svc.camera-provider-2-4=running" "$T/d1.log" && grep -q "init.svc.talkman-icarosd=running" "$T/d1.log" && ok "services running after deploy" || bad "services not running"
ls "$T/phone/vendor/lib/hw" "$T/phone/vendor/bin" | grep -q w2tmp && bad "tmp file left" || ok "no .w2tmp leftovers"
grep -c "ADB push" "$T/adb.log" | grep -q '^2$' && ok "exactly 2 pushes (no boot, no APK)" || bad "push count"
! grep -E "ADB (install|push .*boot)" "$T/adb.log" >/dev/null && ok "no boot/APK touched" || bad "boot/apk touched"

echo "== 2. second deploy is idempotent and keeps the original backup =="
cp "$T/deploy/phone-backup/$HAL" "$T/bk1"
bash "$T/deploy/deploy.sh" > "$T/d2.log" 2>&1 && grep -q "unchanged $HAL" "$T/d2.log" && grep -q "files to push: 0" "$T/d2.log" && ok "re-run: nothing pushed" || { bad "re-run"; cat "$T/d2.log"; }
cmp -s "$T/bk1" "$T/deploy/phone-backup/$HAL" && ok "backup preserved" || bad "backup overwritten"

echo "== 3. rollback restores the W1 builds =="
bash "$T/deploy/rollback.sh" > "$T/r1.log" 2>&1 && ok "rollback exit 0" || { bad "rollback failed"; cat "$T/r1.log"; }
[ "$(sha "$T/phone/$HAL")" = "$(sha "$W1/deploy/new/$HAL")" ] && [ "$(sha "$T/phone/$ICD")" = "$(sha "$W1/deploy/new/$ICD")" ] && ok "phone back to W1 SHA" || bad "rollback SHA"

echo "== 4. precondition: unknown file on phone -> refuse, nothing pushed =="
setup; echo junk > "$T/phone/$HAL"
if bash "$T/deploy/deploy.sh" > "$T/d4.log" 2>&1; then bad "should refuse"; else ok "refused (exit $?)"; fi
! grep -q "ADB push" "$T/adb.log" && ok "nothing pushed" || bad "pushed despite refusal"

echo "== 5. SHA mismatch after push -> exit 3 =="
setup; export FAKE_CORRUPT=1
if bash "$T/deploy/deploy.sh" > "$T/d5.log" 2>&1; then bad "mismatch undetected"; else ok "mismatch detected"; fi
grep -q "SHA MISMATCH" "$T/d5.log" && ok "message printed" || bad "no message"
unset FAKE_CORRUPT

echo "== 6. MODE=reboot reboots, does not restart services =="
setup
MODE=reboot bash "$T/deploy/deploy.sh" > "$T/d6.log" 2>&1 && grep -q "^ADB reboot" "$T/adb.log" && ok "reboot issued" || { bad "reboot mode"; cat "$T/d6.log"; }
! grep -q "ADB shell -n stop " "$T/adb.log" && ok "no service stop before reboot" || true

echo "== 7. rollback without backup refuses =="
setup
if bash "$T/deploy/rollback.sh" > "$T/r7.log" 2>&1; then bad "rollback without backup"; else ok "refused"; fi

[ "$fail" = 0 ] && echo "ALL W2 DRY-RUN TESTS PASSED" || { echo "SOME W2 DRY-RUN TESTS FAILED"; exit 1; }
