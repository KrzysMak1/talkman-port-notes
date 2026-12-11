"""Porównuje zachowany eksport LUT z dostępnymi plikami JPEG Windows."""
import hashlib
import json
import struct
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORK = HERE.parents[1]
sys.path.insert(0, str(WORK / "windows-ref-tools"))
import lumia_makernote as mn

TAGS = ("Gamma", "GammaLUT", "ContrastLUTY", "ContrastLUTUV", "ContrastBoostGain")
PREFIXES = {"arc_jpeg": "AWB.Results/", "live_3a": "DNG/MakerNote::AWB.Results/"}


def locate_note(data):
    for marker, payload_offset, payload in mn.wincam_meta.jpeg_segments(data)[0]:
        if marker != 0xe1 or not payload.startswith(b"Exif\0\0"):
            continue
        tiff = payload[6:]
        endian = "<" if tiff[:2] == b"II" else ">"
        entry = tiff.find(struct.pack(endian + "HH", 0x927c, 7))
        if entry < 0:
            continue
        size, pos = struct.unpack_from(endian + "II", tiff, entry + 4)
        if pos + size > len(tiff):
            raise ValueError("MakerNote poza segmentem")
        return payload_offset + 6 + pos, tiff[pos:pos + size]
    raise ValueError("Brakuje MakerNote")


def main():
    source = WORK.parent / "outputs/windows-ref-session/raw"
    data = json.loads((HERE.parent / "r01/curves.json").read_text())["captured_tone"]
    t1, t2, inverse = mn.tables(mn.DEFAULT_ICAROS)
    verified, missing = {}, []
    for name, expected in data.items():
        path = source / name
        if path.parent != source or path.suffix != ".jpg":
            raise ValueError(f"Niepoprawna nazwa {name}")
        if not path.is_file():
            missing.append(name)
            continue
        raw = path.read_bytes()
        offset, note = locate_note(raw)
        _, content = mn.decode(note, t1, t2, inverse)
        flat = {}
        for key, value, _ in mn.flatten(mn.parse_container(content, t1, t2, inverse, 0, {})):
            flat.setdefault(key, value)
        for stage, prefix in PREFIXES.items():
            selected = {tag: flat[prefix + tag] for tag in TAGS if prefix + tag in flat}
            if selected != expected[stage]:
                raise ValueError(f"Różny eksport {name}/{stage}")
        verified[name] = dict(makernote_offset=offset, makernote_bytes=len(note), sha256=hashlib.sha256(raw).hexdigest())
    result = dict(source=str(source.relative_to(WORK.parent)), decoded_paths=PREFIXES, tags=TAGS,
                  verified=verified, missing_in_raw=missing)
    (HERE / "makernotes.json").write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n")
    print(f"Zgodne pliki JPEG: {len(verified)}, dostępne tylko w archiwalnym eksporcie tej serii: {len(missing)}")


if __name__ == "__main__":
    main()
