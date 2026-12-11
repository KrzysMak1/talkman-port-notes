#!/usr/bin/env python3
"""Odczyt plików ELF i dekodowanie zapisanego payloadu NAS 0x00AC."""
import argparse
import json
from pathlib import Path
import struct
import subprocess
import sys


BANDWIDTH_KHZ = (1400, 3000, 5000, 10000, 15000, 20000)
SCELL_STATES = {0: "not_configured", 1: "configured_deactivated", 2: "activated"}
PCELL_FORMAT = "<HHIH"
SCELL_FORMAT = "<HHIHI"
INDEXED_SCELL_FORMAT = "<HHIHIB"


def cell(values):
    pci, earfcn, bandwidth, band, *extra = values
    result = {
        "pci": pci,
        "earfcn": earfcn,
        "band_enum": band,
        "lte_band": band - 119 if 120 <= band <= 167 else None,
        "bandwidth_enum": bandwidth,
        "bandwidth_khz": BANDWIDTH_KHZ[bandwidth] if bandwidth < len(BANDWIDTH_KHZ) else None,
    }
    if extra:
        result["state"] = SCELL_STATES.get(extra[0], "unknown")
        result["state_enum"] = extra[0]
    if len(extra) == 2:
        result["index"] = extra[1]
    return result


def decode(data):
    tlvs = {}
    while data:
        if len(data) < 3:
            raise ValueError("ucięty nagłówek TLV")
        tag, length = struct.unpack_from("<BH", data)
        if length > len(data) - 3 or tag in tlvs:
            raise ValueError(f"nieprawidłowa długość lub duplikat TLV 0x{tag:02x}")
        tlvs[tag] = data[3:3 + length]
        data = data[3 + length:]

    if 2 not in tlvs:
        raise ValueError("brak TLV 0x02 z wynikiem operacji")
    result, error = struct.unpack("<HH", tlvs[2])
    output = {"result": result, "error": error}
    if result or error:
        return output

    if 0x11 in tlvs:
        output["dl_bandwidth_enum"] = struct.unpack("<I", tlvs[0x11])[0]
    if 0x12 in tlvs:
        output["scell"] = cell(struct.unpack(SCELL_FORMAT, tlvs[0x12]))
    if 0x13 in tlvs:
        output["pcell"] = cell(struct.unpack(PCELL_FORMAT, tlvs[0x13]))
    if 0x14 in tlvs:
        output["scell_index"] = struct.unpack("<B", tlvs[0x14])[0]
    if 0x15 in tlvs:
        count, *unused = struct.unpack_from("<B", tlvs[0x15])
        entries = list(struct.iter_unpack(INDEXED_SCELL_FORMAT, tlvs[0x15][1:]))
        if count != len(entries):
            raise ValueError("niespójny licznik SCell w TLV 0x15")
        output["secondary_cells"] = [cell(row) for row in entries]
    output["other_tlvs_hex"] = {
        f"0x{tag:02x}": value.hex()
        for tag, value in tlvs.items() if tag not in {2, 0x11, 0x12, 0x13, 0x14, 0x15}
    }
    return output


def nas_table(path):
    elf = path.read_bytes()
    if elf[:6] != b"\x7fELF\x02\x01" or struct.unpack_from("<H", elf, 18)[0] != 183:
        raise ValueError("oczekiwano ELF64 AArch64 little-endian")
    ph_start = struct.unpack_from("<Q", elf, 32)[0]
    ph_size, ph_count = struct.unpack_from("<HH", elf, 54)
    loads = []
    for index in range(ph_count):
        kind, _, offset, address, _, size = struct.unpack_from(
            "<IIQQQQ", elf, ph_start + ph_size * index
        )
        if kind == 1:
            loads.append((offset, address, size))

    def file_offset(address, length):
        for offset, start, size in loads:
            if start <= address and address + length <= start + size:
                return offset + address - start
        raise ValueError(f"adres 0x{address:x} wykracza poza dane PT_LOAD")

    symbols = subprocess.check_output(["readelf", "-W", "--dyn-syms", str(path)], text=True)
    for line in symbols.splitlines():
        columns = line.split()
        if columns and columns[-1] == "nas_qmi_idl_service_object_v01":
            obj_address = int(columns[1], 16)
            break
    else:
        raise ValueError("brak symbolu nas_qmi_idl_service_object_v01")

    obj = file_offset(obj_address, 48)
    if struct.unpack_from("<3I", elf, obj) != (6, 1, 3):
        raise ValueError("nieznany układ obiektu NAS IDL")
    counts = struct.unpack_from("<3H", elf, obj + 16)
    pointers = struct.unpack_from("<3Q", elf, obj + 24)
    print(f"NAS IDL VA=0x{obj_address:x}, plik+0x{obj:x}")
    for direction, count, pointer in zip(("REQ", "RESP", "IND"), counts, pointers):
        start = file_offset(pointer, count * 6)
        print(f"{direction} tablica VA=0x{pointer:x}, wpisy={count}")
        seen = set()
        for index in range(count):
            pos = start + index * 6
            msg, descriptor, length = struct.unpack_from("<3H", elf, pos)
            seen.add(msg)
            if msg in {0x0082, 0x00AC, 0x00B0}:
                print(f"  {direction} 0x{msg:04X}, plik+0x{pos:x}, "
                      f"deskryptor=0x{descriptor:x}, max_len={length}")
        if 0x00B0 not in seen:
            print(f"  {direction} brak 0x00B0")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    idl = commands.add_parser("idl", help="sprawdź tablicę NAS w telefonicznym libqmiservices.so")
    idl.add_argument("elf", type=Path)
    payload = commands.add_parser("decode", help="dekoduj TLV odpowiedzi, pomiń nagłówek QMUX/QMI")
    payload.add_argument("hex", nargs="?", help="payload hex, domyślnie ze stdin")
    args = parser.parse_args()
    try:
        if args.command == "idl":
            nas_table(args.elf)
        else:
            data = bytes.fromhex(args.hex if args.hex is not None else sys.stdin.read())
            print(json.dumps(decode(data), indent=2))
    except (OSError, ValueError, struct.error, subprocess.CalledProcessError) as error:
        parser.exit(2, f"Błąd: {error}\n")


if __name__ == "__main__":
    main()
