#!/usr/bin/env python3
"""Replay local evidence and test rollback without invoking adb."""
import importlib.util
import re
import struct
import sys
from pathlib import Path
from unittest.mock import patch

sys.dont_write_bytecode = True
tests = Path(__file__).resolve().parent
workspace = tests.parents[2]
spec = importlib.util.spec_from_file_location("phone_tests", tests / "test-phones.py")
phone = importlib.util.module_from_spec(spec)
spec.loader.exec_module(phone)

logs = workspace / "android-19-port/telephony-20261206/v23"
with (logs / "calls.logcat.txt").open(encoding="utf-8", errors="replace") as f:
    record = f.read()
for request in ("DIAL", "ANSWER", "HANGUP", "SEND_SMS"):
    assert phone.ril_response(record, request), request
assert "UNSOL_RESPONSE_NEW_SMS" in record
assert re.search(r"EmergencyNumberTracker: slotId:0 country:pl emergencyNumbers:.*\b112\b", record)
assert not phone.ril_response("[0742]> DTMF_STOP\n[0742]< DTMF_STOP", "DTMF_STOP")
assert not phone.ril_response("RILJ: [0742]> DTMF_STOP\nRILJ: [0743]< DTMF_STOP", "DTMF_STOP")
assert not phone.ril_response(
    "RILJ: [0742]> DTMF_STOP\nRILJ: [0742]< DTMF_STOP error", "DTMF_STOP")
assert phone.ril_response(
    "RILJ: [0742]> DTMF_STOP\nRILJ: [0742]< DTMF_STOP [PHONE0]", "DTMF_STOP")
assert "mCellBandwidths=[]" in (logs / "telephony-debug.txt").read_text()
assert "NAS: list_rc=0 count=1 total=1 lookup_128_rc=0" in (logs / "qmi-ims-list.txt").read_text()

# Known libqmiservices build, ELF PT_LOAD translations. Assert actual IDL definitions.
blob = (workspace / "android-19/vendor/msft/talkman/proprietary/vendor/lib64/libqmiservices.so")
data = blob.read_bytes()

def image(address, size):
    offset = address - (0xf000 if address >= 0x1f0a8 else 0xe000)
    return data[offset:offset + size]

assert struct.unpack("<HHH", image(0x15a58 + 110 * 6, 6))[::2] == (0xac, 0)
assert struct.unpack("<HHH", image(0x15cf2 + 110 * 6, 6))[::2] == (0xac, 59)
assert bytes.fromhex("44 11 02 18 44 12 07 20 90 00 44 13 07 34 91 00") in image(0x17754, 27)
assert bytes.fromhex("44 17 04 40") in image(0x16a9e, 64)  # value=64, valid=64-4
assert struct.unpack("<I", image(0x23490, 4))[0] == 232

with patch.object(phone, "exact_mask", return_value="101010"), \
     patch.object(phone, "info"), patch.object(phone, "set_mask") as setter:
    phone.modes(0, None)
    setter.assert_not_called()
with patch.object(phone, "shell", return_value=phone.V23_RIL_SHA256 + "  vendor.so"):
    assert not phone.verified_volatile_ril(phone.V23_RIL_SHA256)
with patch.object(phone, "exact_mask", return_value="101010"), \
     patch.object(phone, "verified_volatile_ril", return_value=True), \
     patch.object(phone, "since", return_value="12-06 13:00:00.000"), \
     patch.object(phone, "set_mask", side_effect=[None, None]) as setter, \
     patch.object(phone, "wait_for", side_effect=KeyboardInterrupt):
    try:
        phone.modes(0, "sha")
        raise AssertionError("Expected interrupt")
    except KeyboardInterrupt:
        assert setter.call_args_list[-1].args == (0, "101010")
with patch.object(phone, "shell", return_value="""CallsManager:
  mCalls:
    [Call id=TC@1, state=ACTIVE, handle=<private>]
    [Call id=TC@2, state=RINGING, handle=<private>]
  Call history:
    [Call id=TC@3, state=ON_HOLD, handle=<private>]
"""):
    assert phone.states(phone.LUMIA) == {"ACTIVE", "RINGING"}

xml = ('<?xml version="1.0"?><hierarchy>'
       '<node package="com.android.dialer" enabled="true" resource-id="com.android.dialer:id/two"'
       ' bounds="[20,30][40,50]"/></hierarchy>UI hierchary dumped to: /dev/tty')
with patch.object(phone, "shell", return_value=xml):
    assert phone.xy(phone.LUMIA, "two") == (30, 40)
with patch.object(phone, "shell", return_value="Result: Parcel(00000000 '....')") as parcel:
    phone.sms_payload(phone.LUMIA, "2", "<test destination>", ["Unicode ą"])
    args = parcel.call_args.args
    assert args[:5] == (phone.LUMIA, "service", "call", "isms", 5)
    assert args[-8:] == ("i32", "0", "i32", "0", "i32", "1", "i64", "0")
    phone.sms_payload(phone.LUMIA, "2", "<test destination>", ["foo", "bar"], multipart=True)
    args = parcel.call_args.args
    assert args[:5] == (phone.LUMIA, "service", "call", "isms", 8)
    assert args[15:21] == ("i32", 2, "s16", "foo", "s16", "bar")

print("Replay RIL, NAS IDL, blokada v23, rollback, UI i Parcel SMS OK")
