"""Find ESP writer anchors in locally owned Windows PE files, without extraction."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re
import struct
from collections import Counter
import sys
import threading

ROOT = Path(__file__).resolve().parents[3]
IMAGE = ROOT / "windows-display-20261125/36.MainOS.ntfs"
sys.path.insert(0, str(ROOT / "windows-ref-tools"))
import winimg
from dissect.ntfs import NTFS
sys.path.insert(0, str(ROOT / "camera-parity-20261113/gamma"))
from read_windows_system_file import decompress_wof

state = threading.local()
DIRS = (r"\Windows\System32", r"\Windows\SystemApps", r"\Windows\INFUSEDAPPS",
        r"\PROGRAMS", r"\Program Files")


def search(path):
    if not hasattr(state, "fs"):
        state.fs = NTFS(IMAGE.open("rb"))
    try:
        record = state.fs.mft.get(path.replace("/", chr(92)))
        if any(a.name == "WofCompressedData" for a in record.attributes[128]):
            algorithm = struct.unpack_from("<I", record.open(attr_type=192).read(), 20)[0]
            data = decompress_wof(record.open("WofCompressedData").read(), record.size(), algorithm)
        else:
            data = record.open().read()
    except Exception as error:
        return type(error).__name__, []
    if data[:2] != b'MZ':
        return 'non-PE', []
    hits = []
    anchors = {hex(value): struct.pack("<I", value) for value in (0x22240c, 0x22241c)}
    for name in ("CamDrvOrientationInterfaceUpdate", "Icaros_KMD_ESP"):
        anchors[name + "/UTF16"] = name.encode("utf-16le")
        anchors[name + "/ASCII"] = name.encode("ascii")
    for label, pat in anchors.items():
        at = data.find(pat)
        while at >= 0:
            hits.append(f"{label}@{at:#x}")
            at = data.find(pat, at + 1)
    for low in re.finditer(rb"\x42\xf2\x0c[\x40-\x4e]", data):
        high = bytes((0xc0, 0xf2, 0x22, low[0][3] & 15))
        at = data.find(high, low.end(), low.end() + 32)
        if at >= 0 and (at - low.start()) % 2 == 0:
            hits.append(f"0x22240c/movw-movt@{low.start():#x},{at:#x}")
    return 'PE', hits


def main():
    with IMAGE.open("rb") as image:
        fs = NTFS(image)
        pe_name = re.compile(r"\.(sys|dll|exe)$", re.IGNORECASE)
        candidates = sorted({path for directory in DIRS for path in winimg.walk(fs, directory, pe_name)})
    counts = Counter()
    with ThreadPoolExecutor(max_workers=8) as pool:
        for path, (status, hits) in zip(candidates, pool.map(search, candidates)):
            counts[status] += 1
            if hits:
                print(path, *hits, flush=True)
    print("scan", dict(counts))


if __name__ == "__main__":
    main()
