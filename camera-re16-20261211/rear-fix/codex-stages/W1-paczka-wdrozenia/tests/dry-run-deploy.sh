#!/usr/bin/env bash
# Offline dry-run test harness for W1/deploy/deploy.sh and W1/deploy/rollback.sh
# using a fake `adb` binary prepended to PATH (ZERO real adb / device access).
set -euo pipefail

W1=$(cd "$(dirname "$0")/.." && pwd)
WORK=$WORK
E7_BOOT="$WORK/camera-re16-20261211/rear-fix/codex-stages/E7-full-flash/boot-hill-full.img"
F5_NEW="$WORK/camera-re16-20261211/phone/deploy-F5/new"
APK_E8="$WORK/lumia-camera-app/Aparat-Lumia-9662-e8.apk"

echo "== 1. bash -n syntax checks =="
bash -n "$W1/deploy/deploy.sh"
bash -n "$W1/deploy/rollback.sh"
echo "PASS bash -n deploy.sh & rollback.sh"

T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

# Build fake adb in $T/bin/adb
mkdir -p "$T/bin"
cat > "$T/bin/adb" <<'FAKEADB'
#!/usr/bin/env python3
import os, re, shutil, subprocess, sys
from pathlib import Path

root = Path(os.environ["FAKE_PHONE"])
logf = Path(os.environ["FAKE_ADB_LOG"])
state = Path(os.environ["FAKE_STATE"])
args = sys.argv[1:]

# Strip -s <serial>
serial = None
if len(args) >= 2 and args[0] == "-s":
    serial = args[1]
    args = args[2:]

with logf.open("a") as f:
    f.write("ADB " + " ".join(args) + "\n")

if not args:
    sys.exit(1)

cmd = args[0]

def phone_path(p: str) -> Path:
    return root / p.lstrip("/")

def read_state(k, default=""):
    p = state / k
    return p.read_text().strip() if p.exists() else default

def write_state(k, v):
    (state / k).write_text(str(v))

if cmd == "wait-for-device":
    sys.exit(0)
elif cmd == "root":
    write_state("uid", "0")
    sys.exit(0)
elif cmd == "remount":
    write_state("vendor_rw", "1")
    sys.exit(0)
elif cmd == "reboot":
    write_state("rebooted", str(int(read_state("rebooted", "0")) + 1))
    sys.exit(0)
elif cmd == "pull":
    src, dst = args[1], args[2]
    pp = phone_path(src)
    if not pp.exists():
        sys.exit(1)
    Path(dst).parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(pp, dst)
    sys.exit(0)
elif cmd == "push":
    src, dst = args[1], args[2]
    if dst.startswith("/vendor/") and read_state("vendor_rw", "0") != "1":
        sys.stderr.write(f"FAKE_ADB ERROR: push to {dst} before vendor remount!\n")
        sys.exit(99)
    pp = phone_path(dst)
    pp.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, pp)
    sys.exit(0)
elif cmd == "install":
    # support install -r <apk> or install -r -d <apk>
    downgrade = "-d" in args
    apk = args[-1]
    cur_vc = int(read_state("apk_vc", "9662"))
    # read versionCode from apk filename or aapt2
    if "9664" in os.path.basename(apk):
        new_vc = 9664
    elif "app-before" in os.path.basename(apk) or "9662" in os.path.basename(apk):
        new_vc = 9662
    else:
        new_vc = 9664
    if new_vc < cur_vc and not downgrade:
        print("Failure [INSTALL_FAILED_VERSION_DOWNGRADE]")
        sys.exit(1)
    shutil.copy2(apk, phone_path("/data/app/org.lineageos.lumiacamera/base.apk"))
    write_state("apk_vc", str(new_vc))
    print("Success")
    sys.exit(0)
elif cmd == "exec-out":
    shcmd = " ".join(args[1:])
    m = re.match(r"dd if=(/dev/block/\S+) bs=1M 2>/dev/null", shcmd)
    if m:
        pp = phone_path(m.group(1))
        sys.stdout.buffer.write(pp.read_bytes())
        sys.exit(0)
    sys.stderr.write(f"FAKE_ADB unsupported exec-out: {shcmd}\n")
    sys.exit(1)
elif cmd == "shell":
    sargs = args[1:]
    if sargs and sargs[0] == "-n":
        sargs = sargs[1:]
    shcmd = " ".join(sargs).strip()
    if shcmd == "id -u":
        print(read_state("uid", "2000"))
        sys.exit(0)
    if shcmd == "readlink -f /dev/block/bootdevice/by-name/boot":
        print(read_state("boot_dev", "/dev/block/mmcblk0p37"))
        sys.exit(0)
    if shcmd == "getprop":
        print("[persist.camera.talkman.cafrgb]: [1]")
        print("[persist.vendor.camera.talkman.re16.bpc44]: [1]")
        sys.exit(0)
    if shcmd == "mount -o rw,remount /vendor":
        write_state("vendor_rw", "1")
        sys.exit(0)
    if shcmd.startswith("test -e '"):
        p = shcmd.split("'")[1]
        print("Y" if phone_path(p).exists() else "N")
        sys.exit(0)
    if shcmd.startswith("sha256sum '"):
        p = shcmd.split("'")[1]
        pp = phone_path(p)
        if not pp.exists():
            sys.exit(1)
        out = subprocess.check_output(["sha256sum", str(pp)], text=True)
        print(out.split()[0] + "  " + p)
        sys.exit(0)
    if shcmd.startswith("mkdir -p '"):
        p = shcmd.split("'")[1]
        phone_path(p).mkdir(parents=True, exist_ok=True)
        sys.exit(0)
    if shcmd.startswith("chown "):
        # validate path exists
        m = re.search(r"'([^']+)'", shcmd)
        if m and not phone_path(m.group(1)).exists():
            sys.exit(1)
        sys.exit(0)
    if shcmd.startswith("restorecon -R "):
        sys.exit(0)
    if shcmd.startswith("rm -f '"):
        p = shcmd.split("'")[1]
        pp = phone_path(p)
        if pp.exists():
            pp.unlink()
        sys.exit(0)
    if shcmd.startswith("rm -f /data/local/tmp/"):
        p = shcmd.split()[2]
        pp = phone_path(p)
        if pp.exists():
            pp.unlink()
        sys.exit(0)
    if shcmd.startswith("dd if=/data/local/tmp/"):
        m = re.match(r"dd if=(\S+) of=(\S+) bs=1M conv=fsync && sync", shcmd)
        assert m, shcmd
        src, dst = phone_path(m.group(1)), phone_path(m.group(2))
        data = src.read_bytes()
        # Preserve partition size (overwrite prefix like real dd to block dev)
        cur = bytearray(dst.read_bytes()) if dst.exists() else bytearray(len(data))
        if len(data) > len(cur):
            cur.extend(b"\x00" * (len(data) - len(cur)))
        cur[:len(data)] = data
        dst.write_bytes(bytes(cur))
        sys.exit(0)
    if shcmd.startswith("dd if=/dev/block/"):
        m = re.match(r"dd if=(\S+) bs=1M count=\d+ 2>/dev/null \| head -c (\d+) \| sha256sum", shcmd)
        assert m, shcmd
        pp = phone_path(m.group(1))
        n = int(m.group(2))
        import hashlib
        h = hashlib.sha256(pp.read_bytes()[:n]).hexdigest()
        print(f"{h}  -")
        sys.exit(0)
    if shcmd == "pm path org.lineageos.lumiacamera":
        print("package:/data/app/org.lineageos.lumiacamera/base.apk")
        sys.exit(0)
    if shcmd == "dumpsys package org.lineageos.lumiacamera | grep -m1 versionCode":
        vc = read_state("apk_vc", "9662")
        print(f"    versionCode={vc} minSdk=24 targetSdk=36")
        sys.exit(0)
    if "setprop" in shcmd and "hill_stage" in shcmd:
        # rollback safety disable block
        sys.exit(0)
    sys.stderr.write(f"FAKE_ADB unsupported shell: {shcmd}\n")
    sys.exit(1)
else:
    sys.stderr.write(f"FAKE_ADB unsupported cmd: {cmd}\n")
    sys.exit(1)
FAKEADB
chmod +x "$T/bin/adb"

# Prepare a working copy of W1/deploy so real W1/deploy/phone-backup stays untouched
DEPLOY_COPY="$T/deploy"
cp -a "$W1/deploy" "$DEPLOY_COPY"
rm -rf "$DEPLOY_COPY/phone-backup"

# Helper to populate simulated phone matching current Lumia state (E7 boot + E8/F5/1214 vendor + 9662-e8 APK)
setup_fake_phone() {
  rm -rf "$T/phone" "$T/state" "$T/adb.log"
  mkdir -p "$T/phone/dev/block" "$T/phone/data/local/tmp" "$T/phone/data/app/org.lineageos.lumiacamera" "$T/state"
  : > "$T/adb.log"
  # 12 MiB fake boot partition with E7 boot-hill-full.img at offset 0 (like 34 MiB real partition)
  cp "$E7_BOOT" "$T/phone/dev/block/mmcblk0p37"
  truncate -s 12582912 "$T/phone/dev/block/mmcblk0p37"
  cp "$APK_E8" "$T/phone/data/app/org.lineageos.lumiacamera/base.apk"
  echo "2000" > "$T/state/uid"
  echo "9662" > "$T/state/apk_vc"
  echo "/dev/block/mmcblk0p37" > "$T/state/boot_dev"

  # Populate vendor files on fake phone:
  # - 13 files identical to W1 (already on phone from E7/E8/F5/1214/1212b)
  # - 39 files older (F5 version if present, else synthetic pre-N1 ROM placeholder)
  # - 3 genuinely NEW files NOT present on phone (talkman-icaros-worker, talkman-icarosd.rc, talkman-ois.rc)
  local same_list=(
    vendor/bin/talkman-hill-setup.sh
    vendor/bin/talkman-hwjpeg
    vendor/bin/talkman-icaros-direct-analyzer
    vendor/bin/talkman-icaros-dng
    vendor/bin/talkman-stock-afd
    vendor/bin/talkman-stock-lscd
    vendor/etc/init/talkman-hill-flash.rc
    vendor/etc/init/talkman-stock-af.rc
    vendor/lib/libflash_hill.so
    vendor/lib/libmmcamera_ducati.so
    vendor/lib/libmmcamera_isp_ltm44.so
    vendor/lib/libmmjpeg_interface.so
    vendor/lib/libtalkman_wineis_warp.so
  )
  local new_list=(
    vendor/bin/talkman-icaros-worker
    vendor/etc/init/talkman-icarosd.rc
    vendor/etc/init/talkman-ois.rc
  )
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    if printf '%s\n' "${new_list[@]}" | grep -Fqx "$f"; then
      continue
    fi
    mkdir -p "$T/phone/$(dirname "$f")"
    if printf '%s\n' "${same_list[@]}" | grep -Fqx "$f"; then
      cp "$DEPLOY_COPY/new/$f" "$T/phone/$f"
    elif [ -f "$F5_NEW/$f" ]; then
      cp "$F5_NEW/$f" "$T/phone/$f"
    else
      printf 'OLD_ROM_V27_%s\n' "$f" > "$T/phone/$f"
    fi
  done < "$DEPLOY_COPY/files.txt"
}

export PATH="$T/bin:$PATH"
export FAKE_PHONE="$T/phone"
export FAKE_STATE="$T/state"
export FAKE_ADB_LOG="$T/adb.log"

echo "== 2. Guard test A: wrong boot partition device aborts before any write =="
setup_fake_phone
echo "/dev/block/mmcblk0p99" > "$T/state/boot_dev"
if bash "$DEPLOY_COPY/deploy.sh" > "$T/outA.log" 2>&1; then
  echo "FAIL: should have aborted on wrong boot partition"; exit 1
fi
grep -q "unexpected boot partition" "$T/outA.log"
! grep -q "remount\|push\|dd if=/data/local/tmp" "$T/adb.log"
echo "PASS Guard A (wrong boot partition rejected with 0 writes)"

echo "== 3. Guard test B: non-E7 boot SHA aborts without FORCE=1 =="
setup_fake_phone
rm -rf "$DEPLOY_COPY/phone-backup"
printf 'CORRUPT_BOOT' | dd of="$T/phone/dev/block/mmcblk0p37" bs=1 conv=notrunc 2>/dev/null
if bash "$DEPLOY_COPY/deploy.sh" > "$T/outB.log" 2>&1; then
  echo "FAIL: should have aborted on non-E7 boot SHA"; exit 1
fi
grep -q "boot on phone is not E7" "$T/outB.log"
! grep -q "remount\|push\|dd if=/data/local/tmp" "$T/adb.log"
echo "PASS Guard B (non-E7 boot SHA rejected without FORCE=1, 0 writes)"

echo "== 4. Full W1 deploy dry-run (42 diff/new vendor + boot + APK 9664) =="
setup_fake_phone
rm -rf "$DEPLOY_COPY/phone-backup"
# Snapshot pre-W1 hashes of fake phone
(cd "$T/phone" && find vendor -type f | sort | xargs sha256sum) > "$T/pre-vendor.sha256"

bash "$DEPLOY_COPY/deploy.sh" | tee "$T/outC.log"

# Verify counts & outputs
grep -q "vendor files to push: 42" "$T/outC.log"
grep -q "boot ok (06efe136da1c3cf8, 10375168 B)" "$T/outC.log"
grep -q "versionCode=9664" "$T/outC.log"
grep -q "^REBOOTED$" "$T/outC.log"

# Verify NO re16.* prop was enabled
! grep -q "setprop.*re16\." "$T/adb.log"

# Verify exact operation ordering in adb.log
python3 - "$T/adb.log" <<'PY'
import sys
lines = open(sys.argv[1]).read().splitlines()
def first(pat):
    for i, l in enumerate(lines):
        if pat in l: return i
    raise AssertionError(f"Missing op: {pat}")

i_wait = first("ADB wait-for-device")
i_root = first("ADB root")
i_part = first("readlink -f /dev/block/bootdevice/by-name/boot")
i_props = first("ADB shell -n getprop")
i_boot_bak = first("ADB exec-out dd if=/dev/block/mmcblk0p37")
i_e7_chk = first("head -c 10375168 | sha256sum")
i_remount = first("mount -o rw,remount /vendor")
i_push_v = first("ADB push ")
i_rest = first("restorecon -R /vendor/bin /vendor/lib /vendor/etc/init /vendor/etc/selinux")
i_dd_boot = first("dd if=/data/local/tmp/boot-new.img of=/dev/block/mmcblk0p37")
i_apk_bak = first("ADB pull /data/app/org.lineageos.lumiacamera/base.apk")
i_apk_inst = first("ADB install -r ")
i_reboot = first("ADB reboot")

order = [i_wait, i_root, i_part, i_props, i_boot_bak, i_e7_chk, i_remount, i_push_v, i_rest, i_dd_boot, i_apk_bak, i_apk_inst, i_reboot]
assert order == sorted(order), f"Out-of-order ops: {order}"

# Count vendor pushes (excluding boot-new.img)
vpushes = [l for l in lines if l.startswith("ADB push ") and "/vendor/" in l]
assert len(vpushes) == 42, f"Expected 42 vendor pushes, got {len(vpushes)}"
# Ensure none of the 13 unchanged files were pushed
for unchanged in ("talkman-hwjpeg", "libmmjpeg_interface.so", "libflash_hill.so", "talkman-icaros-direct-analyzer"):
    assert not any(unchanged in l for l in vpushes), f"Unchanged file pushed: {unchanged}"
print(f"PASS Operation order verified (13 milestones strictly monotonic, {len(vpushes)} vendor pushes, 0 unchanged pushed)")
PY

# Verify all 55 vendor files on fake phone match W1/deploy/new.sha256
(cd "$T/phone" && grep '  vendor/' "$DEPLOY_COPY/new.sha256" | sha256sum -c - >/dev/null)
echo "PASS All 55 vendor files on simulated phone match W1 new.sha256"

# Verify boot partition matches W1 boot.img
W1_BOOT_RB=$(head -c 10375168 "$T/phone/dev/block/mmcblk0p37" | sha256sum | cut -d' ' -f1)
[ "$W1_BOOT_RB" = "<SHA>" ]
echo "PASS Boot partition readback matches W1 boot.img ($W1_BOOT_RB)"

# Verify new-files.txt has exactly the 3 new files
[ "$(wc -l < "$DEPLOY_COPY/phone-backup/new-files.txt")" -eq 3 ]
echo "PASS phone-backup/new-files.txt lists exactly 3 genuinely new files"

echo "== 5. Idempotency check: second deploy with FORCE=1 pushes 0 vendor files =="
: > "$T/adb.log"
FORCE=1 SKIP_BOOT=1 SKIP_APK=1 bash "$DEPLOY_COPY/deploy.sh" | tee "$T/outD.log"
grep -q "vendor files to push: 0" "$T/outD.log"
! grep -q "ADB push " "$T/adb.log"
echo "PASS Idempotent re-run pushes 0 vendor files"

echo "== 6. Full W1 rollback dry-run (restores 39 files, removes 3 new, preserves 13 unchanged, restores E7 boot & APK 9662) =="
: > "$T/adb.log"
bash "$DEPLOY_COPY/rollback.sh" | tee "$T/outE.log"
grep -q "restored vendor files: 39" "$T/outE.log"
grep -q "removed new vendor files: 3" "$T/outE.log"
grep -q "boot restored ok" "$T/outE.log"
grep -q "versionCode=9662" "$T/outE.log"
grep -q "ROLLED BACK + REBOOTED" "$T/outE.log"

# Verify vendor tree is IDENTICAL to pre-W1 snapshot (39 restored + 13 untouched, 3 removed)
(cd "$T/phone" && find vendor -type f | sort | xargs sha256sum) > "$T/post-rollback-vendor.sha256"
diff -u "$T/pre-vendor.sha256" "$T/post-rollback-vendor.sha256"
echo "PASS Rollback restored vendor/ byte-for-byte identical to pre-W1 (39 restored, 13 preserved, 3 new removed)"

# Verify boot partition restored to E7 boot-hill-full.img
E7_BOOT_RB=$(head -c 10375168 "$T/phone/dev/block/mmcblk0p37" | sha256sum | cut -d' ' -f1)
[ "$E7_BOOT_RB" = "<SHA>" ]
echo "PASS Rollback restored boot partition to E7 ($E7_BOOT_RB)"

# Verify APK restored with -d downgrade flag
grep -q "ADB install -r -d " "$T/adb.log"
cmp "$T/phone/data/app/org.lineageos.lumiacamera/base.apk" "$APK_E8"
echo "PASS Rollback restored APK 9662-e8 byte-for-byte with -r -d"

echo ""
echo "ALL W1 DRY-RUN DEPLOY/ROLLBACK TESTS PASSED"
