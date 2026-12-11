#!/usr/bin/env python3
"""Regenerate the camera property catalogue from v21 sources and v22 diffs."""
from collections import defaultdict
import csv
from pathlib import Path
import re
import subprocess

from patch_matrix import OUT, PATCHES, ROOT, label

DEVICE = Path("android-19/device/msft/talkman")
VENDOR = Path("android-19/vendor/msft/talkman")
AV = Path("android-19/frameworks/av")
APP = Path("lumia-camera-app/opencamera/app/src/main")
PRODUCT = Path("android-19/out/target/product/talkman/vendor")
ANCHORS = [
    DEVICE / "camera", DEVICE / "rootdir", DEVICE / "sepolicy", DEVICE / "system.prop",
    DEVICE / "vendor.prop", VENDOR, AV / "services/camera", AV / "camera",
    AV / "media/libmediaplayerservice/StagefrightRecorder.cpp",
    Path("android-19/frameworks/base/core/java/android/hardware/camera2"), APP,
]
SUFFIXES = {".c", ".h", ".cpp", ".inc", ".java", ".rc", ".mk", ".bp", ".prop", ".xml"}
PROPERTY = re.compile(r"(?<![\w.])(?:persist\.(?:camera|debug\.lumia)\.|"
                      r"(?:persist\.vendor\.|vendor\.)camera\.|debug\.|"
                      r"camera\.is_type)[\w.%-]*(?<!\.)(?![\w.-])")
QUALIFIED = re.compile(r"^(?:persist\.(?:camera\.|debug\.lumia\.)|"
                       r"(?:persist\.vendor\.|vendor\.)camera\.|camera\.is_type$)")
PRINTABLE = re.compile(rb"[\x20-\x7e]{4,}")
DEFAULT = r'(?:"([^"\n]*)"|(-?(?:0[xX][0-9a-fA-F]+|[0-9]+)|true|false))'
REAL_CONFIG = re.compile(r"^([a-zA-Z0-9._-]+)=(.*)$")


def source_files():
    args = ["rg", "--files", "--hidden", "-g", "!**/proprietary/**",
            "-g", "!**/reference/**", "-g", "!**/rom/**"]
    args += [str(path) for path in ANCHORS if (ROOT / path).is_dir()]
    files = subprocess.check_output(args, cwd=ROOT, text=True).splitlines()
    files += [str(path) for path in ANCHORS if (ROOT / path).is_file()]
    return sorted(path for path in map(Path, files) if path.suffix in SUFFIXES)


def binary_files():
    vendor = ROOT / PRODUCT
    found = list(vendor.glob("lib*/libmmcamera*.so"))
    found += list(vendor.glob("lib*/libqcamera*.so"))
    found += list(vendor.glob("lib*/hw/camera.*.so"))
    found += [vendor / "bin/mm-qcamera-daemon"]
    return sorted(path for path in found if path.is_file())


def hits(text, allow_debug):
    for match in PROPERTY.finditer(text):
        key = match[0]
        if not (QUALIFIED.match(key) or allow_debug):
            continue
        if key in {"debug.level", "debug.h", "debug.log", "debug.c", "debug.java"}:
            continue
        yield key


def direct_default(text, key):
    pattern = r'"' + re.escape(key) + r'"\s*,\s*(?:\w+\s*,\s*)?' + DEFAULT + r'\s*\)'
    match = re.search(pattern, text)
    if match:
        return next(value for value in match.groups() if value is not None)


def scan():
    records = defaultdict(lambda: {"locations": set(), "rounds": set(), "defaults": set()})
    config = defaultdict(set)
    for path in source_files():
        lines = (ROOT / path).read_text(errors="replace").splitlines()
        for i, line in enumerate(lines):
            if line.lstrip().startswith(("//", "*", "/*", "# ")) or path.name == "property_contexts":
                continue
            allow_debug = (path.suffix != ".prop" or
                           bool(re.search(r"debug\.(?:camera|cam\.|talkman|stagefright\.talkman)", line)))
            if path.suffix == ".prop" and (match := REAL_CONFIG.match(line)):
                config[match[1]].add(match[2])
            for key in hits(line, allow_debug):
                # Ignore debugging-namespace lookalikes outside a string/RC assignment.
                if key.startswith("debug.") and path.suffix not in {".rc", ".prop", ".mk"}:
                    if f'"{key}"' not in line:
                        continue
                row = records[key]
                row["locations"].add(f"{path}:{i + 1}")
                default = direct_default("\n".join(lines[i:i + 2]), key)
                if default is not None:
                    row["defaults"].add(default)
    for patch in PATCHES:
        content = patch.read_text(errors="replace")
        for number, line in enumerate(content.splitlines(), start=1):
            if not line.startswith("+") or line.startswith("+++"):
                continue
            for key in hits(line[1:], True):
                row = records[key]
                row["locations"].add(f"{label(patch)}:{number}")
                row["rounds"].add(str(patch.relative_to(ROOT).parent.parent / "README.md"))
                default = direct_default(line[1:], key)
                if default is not None:
                    row["defaults"].add(default)
    for binary in binary_files():
        for match in PRINTABLE.finditer(binary.read_bytes()):
            literal = match[0].decode()
            if PROPERTY.fullmatch(literal):
                records[literal]["locations"].add(f"{binary.relative_to(ROOT)}@{match.start():#x}")
    return records, config


def write(records, config):
    snapshot = ROOT / "rom-current-20261124/ROM-12L-v21/properties-after-flash.txt"
    observed = dict(re.findall(r"^\[([^\]]+)\]: \[(.*)\]$", snapshot.read_text(), re.M))
    with (OUT / "tools/property-notes.tsv").open() as source:
        notes = {row["property"]: row for row in csv.DictReader(source, delimiter="\t")}
    orphaned = notes.keys() - records.keys()
    if orphaned:
        raise ValueError(f"Wpisy bez źródła: {sorted(orphaned)}")

    def row_values(key, record):
        note = notes.get(key, {})
        defaults = ", ".join(value or "(pusta)" for value in sorted(record["defaults"]))
        v21 = observed.get(key, "—") or "(pusta)"
        tree = ", ".join(sorted(config.get(key, ()))) or "—"
        binary_only = all(re.search(r"@0x[0-9a-f]+$", location)
                          for location in record["locations"])
        unknown = ("Literał ELF; działanie na tej ścieżce nieustalone" if binary_only
                   else "Klucz w źródle; działanie nieustalone")
        meaning = note.get("meaning") or unknown
        values = note.get("values") or "nieustalone"
        default = note.get("default") or defaults or "nieustalony"
        reasons = note.get("deps") or "—"
        rounds = set(record["rounds"])
        rounds.update(filter(None, note.get("round", "").split(",")))
        planned = note.get("v22") or (tree if tree != "—" else "—")
        return [key, meaning, values, default, v21, tree, planned, reasons,
                ", ".join(sorted(rounds)) or "v21 → odnośnik źródłowy",
                ", ".join(sorted(record["locations"]))]

    headers = ["Właściwość", "Znaczenie", "Wartości", "Domyślna w kodzie", "v21 getprop",
               "v21 plik prop", "v22 plan", "Zależności / konflikt / build / kernel",
               "Runda", "Źródło lub offset ELF"]
    rows = [row_values(key, record) for key, record in sorted(records.items())]
    with (OUT / "properties.tsv").open("w") as stream:
        writer = csv.writer(stream, delimiter="\t", lineterminator="\n")
        writer.writerow(headers)
        writer.writerows(rows)

    def format_row(values):
        return "| " + " | ".join(value.replace("|", r"\|") for value in values) + " |\n"

    with (OUT / "PROPERTIES.md").open("w") as stream:
        stream.write("# Przełączniki stosu aparatu v21 i v22\n\n")
        stream.write(f"{len(rows)} nazw z kodu, plików prop, łatek i napisów ELF. "
                     "Nazwy z binariów mogą należeć do nieużywanego wariantu dostawcy. "
                     "Nieustalone pola wymagają prześledzenia odwołania w źródle lub ELF. "
                     "„—” w getprop oznacza brak nazwy w zapisanym zrzucie. "
                     "„—” w planie oznacza brak planowanej nastawy w plikach ROM. "
                     "Plan opiera się na v21 i opisanych decyzjach dla v22. "
                     "Pełne ścieżki z numerami linii lub offsetami zawiera [properties.tsv](properties.tsv).\n\n")
        stream.write(format_row(headers[:-1]))
        stream.write(format_row(["---"] * (len(headers) - 1)))
        stream.writelines(format_row(row[:-1]) for row in rows)
        stream.write("\n## Parametry towarzyszące\n\n"
                     "- `talkman_sensor_temp=0` w init v22 (temp2/03). Sampler jądra pozostaje wyłączony.\n"
                     "- `talkman_winmodes_trace=1` tylko do próby odczytu. Wymaga boot modes/02 + quality/11.\n"
                     "- `talkman_pdaf_trace`, `talkman_pdaf_csid_trace` i `talkman_pdaf_rdi_trace` "
                     "to ślady dla boot z pdaf2/pdafall. `talkman_pdaf_csid_cfg22=1` zmienia konfigurację CID.\n"
                     "- `talkman_cpp_tnr_trace=1` tylko do odczytu w boot blacklevel/02.\n"
                     "- `TALKMAN_PDAF_SENSOR_LAB=true` i `TALKMAN_WINGAINSPLIT_LAB=true` "
                     "budują źródłową otoczkę. v21 używa obu flag.\n"
                     "- Hill wymaga osobnego boot i `TALKMAN_HILL_FLASH=true`. Patrz re10/hill2.\n")


if __name__ == "__main__":
    write(*scan())
