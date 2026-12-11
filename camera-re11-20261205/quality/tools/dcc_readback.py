#!/usr/bin/env python3
"""Resolve a measured SMIA identity and decode only the selected local DCC."""
import argparse
import re
import sys
from pathlib import Path

from patch_matrix import ROOT

sys.path.insert(0, str(ROOT / "camera-re-20261129/r01"))
from decode import parse_dcc  # Existing decoder, kept read-only.

DCC_ROOT = ROOT / "local-resources/extracted/windows-camera-dsp/dcc"
ID = re.compile(r"[0-9A-F]{8}")
READBACK = re.compile(r"\bWINMODES_ID sensor=(mot_imx230|ducati) dcc=([0-9A-F]{8})\b")


def select(identity, root=DCC_ROOT):
    if not ID.fullmatch(identity):
        raise ValueError(f"Niepoprawny identyfikator DCC: {identity!r}")
    path = root / f"{identity}.dcc"
    if not path.is_file():
        raise ValueError(f"Brak pliku dla zmierzonego modułu {identity}")
    raw = path.read_bytes()
    if raw[8:17] != identity.encode() + b"\0":
        raise ValueError(f"Nazwa wewnętrzna nie odpowiada modułowi {identity}")
    return path, parse_dcc(raw)


def mode_rows(block, registers):
    offset, raw = block
    if len(raw) % 3 or not raw.endswith(b"\0\0\0"):
        raise ValueError(f"Niepoprawna tabela rejestrów pod {offset:#x}")
    for i in range(0, len(raw) - 3, 3):
        address = int.from_bytes(raw[i:i + 2], "big")
        if not address:
            raise ValueError(f"Przedwczesny koniec tabeli pod {offset + i:#x}")
        registers[address] = raw[i + 2]


def describe_modes(blocks):
    for kind, (offset, _) in sorted(blocks.items()):
        if not 0xff00 <= kind <= 0xff7f:
            continue
        registers = {}
        mode_rows(blocks[0], registers)
        mode_rows(blocks[kind], registers)

        def word(address):
            if address in registers and address + 1 in registers:
                return registers[address] * 256 + registers[address + 1]

        start, end = word(0x0346), word(0x034a)
        window = end - start + 1 if start is not None and end is not None and end >= start else None
        enabled = registers.get(0x0900)
        bin_y = (registers.get(0x0901, 0) & 0x0f) if enabled == 1 else 1 if enabled == 0 else None
        active = window // bin_y if window and bin_y and window % bin_y == 0 else None
        yield (kind, offset, word(0x034c), word(0x034e), window, bin_y, active,
               word(0x0342), word(0x0340), word(0x0136), word(0x0306),
               registers.get(0x0301), registers.get(0x0303), registers.get(0x0305),
               word(0x0112))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--identity", help="Identyfikator z WINMODES_ID")
    source.add_argument("--dmesg", type=Path)
    parser.add_argument("--dcc-dir", type=Path, default=DCC_ROOT)
    args = parser.parse_args()
    pairs = ([("podany", args.identity)] if args.identity else
             sorted(set(READBACK.findall(args.dmesg.read_text(errors="replace")))))
    if not pairs:
        parser.exit(1, "Brak udanego WINMODES_ID\n")
    failed = False
    for sensor, identity in pairs:
        try:
            path, blocks = select(identity, args.dcc_dir)
            print(f"{sensor}\t{path.name}\tbloki={len(blocks)}")
            print("blok\toffset\tszerokość\twysokość\toknoY\tbinY\taktywneY\tLL\tFLL"
                  "\tEXTCLK_Q8_MHz\tPLL_VT_MULT\tPIX_DIV\tSYS_DIV\tPRE_DIV\tformat")
            for kind, offset, *fields in describe_modes(blocks):
                values = "\t".join("-" if value is None else str(value) for value in fields)
                print(f"{kind:#06x}\t{offset:#08x}\t{values}")
        except (KeyError, OSError, ValueError) as error:
            failed = True
            print(f"{sensor}\t{identity}\t{error}", file=sys.stderr)
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
