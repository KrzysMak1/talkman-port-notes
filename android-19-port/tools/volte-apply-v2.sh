#!/bin/bash
# VoLTE v2 (callback /dev/diag): zapis minimalny IMS, etap 3 pozycji. Zgoda właściciela 6.12. Claude.
set -u; cd $WORK; L=<SERIAL>; I=<SERIAL>; SUB=2
W=tel3-20261206/efswrite2
V1=tel3-20261206/efswrite
B=flash-12l-20261126/modem-efs-20261206
umask 077
D="$W/phone-private-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$D"
(cd "$B" && sha256sum --strict -c SHA256SUMS)
python3 -B - "$B" <<'PY'
from pathlib import Path
import sys
backup = Path(sys.argv[1])
by_name = {name: digest for digest, name in
           (row.split() for row in (backup / "SHA256SUMS").read_text().splitlines())}
names = ["modemst1.img", "modemst2.img", "fsg.img", "fsc.img"]
assert set(by_name) == set(names)
assert [by_name[name] for name in names] == (backup / "phone-sha.txt").read_text().split()
print("Kopia zgodna z zapisanym odczytem telefonu 4/4")
PY
'
'
adb -s "$L" root
timeout 30 adb -s "$L" wait-for-device
test "$(adb -s "$L" shell id -u | tr -d '')" = 0
test "$(adb -s "$L" shell getprop ro.product.device | tr -d '')" = talkman
adb -s "$L" shell getprop ro.build.fingerprint > "$D/fingerprint.txt"
adb -s "$L" push "$V1/tests/talkman-efs-ims-set" /data/local/tmp/talkman-efs-dci-status
adb -s "$L" push "$W/tests/talkman-efs-ims-set-v2" /data/local/tmp/talkman-efs-ims-set-v2
adb -s "$L" push tel1-20261206/volte/tests/talkman-qmi-ims-list /data/local/tmp/talkman-qmi-ims-list
host_sha=$(sha256sum "$W/tests/talkman-efs-ims-set-v2") &&
    phone_sha=$(adb -s "$L" shell sha256sum /data/local/tmp/talkman-efs-ims-set-v2) &&
    test "${host_sha%% *}" = "${phone_sha%% *}"
adb -s "$L" shell chmod 0700 /data/local/tmp/talkman-efs-ims-set-v2 \
    /data/local/tmp/talkman-efs-dci-status /data/local/tmp/talkman-qmi-ims-list
adb -s "$L" shell getprop sys.usb.config > "$D/usb-config-before.txt"
adb -s "$L" shell 'sed -n "/^logging_mode:/p; /^usb_connected:/p" /sys/kernel/debug/diag/status'
adb -s "$L" shell cat /sys/kernel/debug/diag/table > "$D/diag-table-private.txt"
approve=20261206-ims-minimal
efs() {
    adb -s "$L" shell env LD_LIBRARY_PATH=/vendor/lib64 \
        /data/local/tmp/talkman-efs-ims-set-v2 "$@" 2>> "$D/libdiag-private.log"
}
efs_dci_status() {
    adb -s "$L" shell env LD_LIBRARY_PATH=/vendor/lib64 \
        /data/local/tmp/talkman-efs-dci-status --status 2>> "$D/libdiag-private.log"
}
check_efs() {
    python3 -B - "$D/efs-before.jsonl" "$@" <<'PY'
import hashlib, json, sys
baseline, file, *want = sys.argv[1:]
with open(file) as src:
    events = [json.loads(line) for line in src]
with open(baseline) as src:
    initial = [json.loads(line) for line in src]
paths = [
    "/nv/item_files/ims/IMS_enable",
    "/nv/item_files/modem/mmode/voice_domain_pref",
    "/nv/item_files/modem/mmode/sms_domain_pref",
    "/nv/item_files/ims/ims_operation_mode",
]
rows = [event for event in events if event["event"] == "status"]
types = {e["path"]: e["type"] for e in initial if e["event"] == "status"}
assert len(rows) == len(want) == 4 and events[-1] == {"event": "result", "code": 0}
for row, path, byte in zip(rows, paths, want):
    assert row["path"] == path and row["type"] == types[path] and row["type"] == "160000"
    assert row["bytes"] == 1 and row["readback"] == byte, row
    assert row["sha256"] == hashlib.sha256(bytes.fromhex(byte)).hexdigest(), row
PY
}
mutate() {
    local rc=0
    adb -s "$L" shell setprop debug.talkman.efs_ims_write 1 || return 1
    efs "$@" --i-have-owner-approval "$approve" || rc=$?
    adb -s "$L" shell setprop debug.talkman.efs_ims_write 0 || return 1
    return "$rc"
}
boot_lumia() {
    adb -s "$L" reboot || return 1
    timeout 180 adb -s "$L" wait-for-device || return 1
    local i
    for i in $(seq 1 36); do
        if test "$(adb -s "$L" shell getprop sys.boot_completed | tr -d '')" = 1; then
            adb -s "$L" root || return 1
            timeout 30 adb -s "$L" wait-for-device || return 1
            test "$(adb -s "$L" shell id -u | tr -d '')" = 0
            return
        fi
        sleep 5
    done
    return 1
}

adb -s "$L" shell setprop debug.talkman.efs_ims_write 0 &&
    efs_dci_status > "$D/efs-dci-before.jsonl" &&
    efs --status > "$D/efs-before.jsonl" &&
    check_efs "$D/efs-before.jsonl" 00 00 00 02 &&
    check_efs "$D/efs-dci-before.jsonl" 00 00 00 02
adb -s "$L" shell getprop persist.dbg.ims_volte_enable
adb -s "$L" shell dumpsys isub > "$D/subscriptions-private.txt"

ims_sample() {
    local stage=$1
    adb -s "$L" shell 'env LD_LIBRARY_PATH=/vendor/lib64 timeout 20 /data/local/tmp/talkman-qmi-ims-list' \
        > "$D/$stage-qmi.txt" 2>&1 || return 1
    adb -s "$L" shell dumpsys telephony_ims > "$D/$stage-telephony_ims.txt" 2>&1
    adb -s "$L" shell dumpsys phone > "$D/$stage-phone.txt" || return 1
    adb -s "$L" shell dumpsys telephony.registry > "$D/$stage-registry.txt" || return 1
    adb -s "$L" shell dumpsys connectivity > "$D/$stage-connectivity-private.txt" || return 1
    adb -s "$L" shell ip -6 addr show scope global > "$D/$stage-ipv6-private.txt" || return 1
    adb -s "$L" shell service call phone 147 i32 "$SUB" > "$D/$stage-ims-tech.txt" || return 1
    adb -s "$L" shell service call phone 144 i32 "$SUB" > "$D/$stage-ims-registered.txt" || return 1
    adb -s "$L" shell service call phone 217 i32 "$SUB" i32 1 i32 0 > "$D/$stage-mmtel-voice-lte.txt" || return 1
    adb -s "$L" logcat -b radio -d -v threadtime > "$D/$stage-radio-private.txt" || return 1
    rg -n 'getImsRegistrationTechnology|IMSA|IMSS|MMTEL|onRegistered' \
        "$D/$stage-radio-private.txt" > "$D/$stage-ims-markers-private.txt" || :
}

ims_sample before
check_efs "$D/efs-before.jsonl" 00 00 00 02 || { echo "STAN PRZED ZAPISEM INNY NIZ OCZEKIWANY - PRZERWANO"; exit 1; }
echo "STAN PRZED: 00 00 00 02 OK"
echo "== zapis 3 pozycji (v2)"
mutate --apply > "$D/apply-3.jsonl" && efs --status > "$D/efs-after-3.jsonl" && check_efs "$D/efs-after-3.jsonl" 01 03 01 02 && echo "ODCZYT PO ZAPISIE OK (01 03 01 02)" || { echo "BŁĄD ZAPISU LUB ODCZYTU"; cat "$D/apply-3.jsonl"; exit 1; }
boot_lumia || { echo "BŁĄD STARTU"; exit 1; }
sleep 40
efs --status > "$D/efs-boot-3.jsonl" && check_efs "$D/efs-boot-3.jsonl" 01 03 01 02 && echo "PO RESTARCIE OK (01 03 01 02)"
ims_sample stage3-first; sleep 30; ims_sample stage3-second
echo "D=$D"
