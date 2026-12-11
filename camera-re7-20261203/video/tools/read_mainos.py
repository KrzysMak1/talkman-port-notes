"""Inspect Windows video components in memory using the existing WOF/PE readers."""
from pathlib import Path
import os
import re
import sys
import hashlib

WORK = Path(__file__).resolve().parents[3]
sys.path[:0] = [
    str(WORK / "tools/pythondeps"),
    str(WORK / "camera-parity-20261113/gamma"),
    str(WORK / "camera-parity-20261113/full-plan/slowmo-20261124"),
]
from read_windows_system_file import NTFS, read_system
from inspect_slowmo import PE, occurrences
from uuid import UUID

GUIDS = {
    "MF_MT_AVG_BITRATE": "20332624-fb0d-4d9e-bd0d-cbf6786c102e",
    "MF_MT_MPEG2_PROFILE": "ad76a80b-2d5c-4e0b-b375-64e520137036",
    "MF_MT_MPEG2_LEVEL": "96f66574-11c5-4015-8666-bff516436da7",
    "CODECAPI_AVEncMPVGOPSize": "95f31b26-95a4-41aa-9303-246a7fc6eef1",
}
SYSTEM = ("LumiaDeviceMFT.dll", "MFCaptureEngine.dll", "mfh264enc.dll",
          "QcVidEncmftH2648994.dll", "mfAACEnc.dll")
APP = WORK / ("camera-parity-20261113/full-plan/windows-apps-20261121/"
              "WindowsCamera/Microsoft.CameraApp.WP.dll")

def inspect(data, anchors):
    with os.fdopen(os.memfd_create("mainos-pe"), "w+b") as handle:
        handle.write(data)
        handle.flush()
        pe = PE(f"/proc/self/fd/{handle.fileno()}")
    for name, guid in GUIDS.items():
        for sec, va in occurrences(pe, UUID(guid).bytes_le):
            raw = next(raw + va - base for _, base, _, raw, size in pe.secs
                       if base <= va < base + size)
            print(f"{sec} VA 0x{va:x} file 0x{raw:x} {name}")
    for match in re.finditer(rb"[ -~]{4,}", data):
        if anchors.search(match[0]):
            print(f"file 0x{match.start():x} {match[0].decode('ascii')}")

with (WORK / "windows-display-20261125/36.MainOS.ntfs").open("rb") as image:
    fs = NTFS(image)
    for name in SYSTEM:
        data, info = read_system(fs, "Windows/System32/" + name)
        print(info)
        inspect(data, re.compile(rb"InitializeDefaultConfiguration|HandleMPVGOPSize|"
                                 rb"UpdateDefaultBFrameCount|CheckBFrameSupport|FillInitParam|"
                                 rb"MF_MT_AVG_BITRATE|SetOutputType|GetDefaultBFrameCount"))
data = APP.read_bytes()
print(APP.name, hashlib.sha256(data).hexdigest())
inspect(data, re.compile(rb"BIT_RATE_(?:720|1080|2160)|DisableBframes|BFRAMES_COUNT"))
