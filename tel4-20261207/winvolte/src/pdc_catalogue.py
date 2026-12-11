#!/usr/bin/env python3
"""Compare read-only PDC results with the local factory MBN catalogue."""

import argparse
from collections import defaultdict
from hashlib import sha256
from pathlib import Path
import re

from mbn_items import items, load_segment

ROOT = Path("local-resources/extracted/modem-firmware/image/modem_pr/mcfg/configs")
SCALARS = {
    "ims_enable", "ims_operation_mode", "voice_domain_pref", "sms_domain_pref",
    "supplement_service_domain_pref", "ue_usage_setting", "lte_bandpref",
    "rat_acq_order", "mode_pref",
}
QUERY = re.compile(r"PDC msg=0x(22|24) type=([01]) sub=(-1|[01])")
ID = re.compile(r"  (active|pending|config) len=([0-9]{1,3}) sha256=([0-9a-f]{64})")


def catalogue(root):
    profiles = sorted(f for f in root.rglob("*.mbn")
                      if f.name in ("mcfg_sw.mbn", "mcfg_hw.mbn"))
    if not profiles:
        raise ValueError(f"empty MBN catalogue: {root}")
    return {f.relative_to(root).as_posix(): f for f in profiles}


def digest(raw):
    return sha256(raw).hexdigest()


def id_index(profiles):
    index = defaultdict(set)
    for label in profiles:
        for directory in ("", "modem_pr/mcfg/configs/", "/modem_pr/mcfg/configs/"):
            for ending in (b"", b"\0"):
                raw = (directory + label).encode("ascii") + ending
                index[len(raw), digest(raw)].add(label)
    return index


def describe(path, show_rows):
    data = path.read_bytes()
    config = items(load_segment(data))
    rows = config["items"]
    if len(rows) != config["declared_items"] or not rows or not rows[-1].get("trailer"):
        raise ValueError(f"incomplete MCFG item table: {path}")
    files = [r for r in rows if r["type"] == 2]
    selected = [r for r in files if "/ims/" in r["path"].lower()
                or r["path"].rsplit("/", 1)[-1].lower() in SCALARS]
    ims = sum("/ims/" in r["path"].lower() for r in files)
    qp = sum(r["path"].rsplit("/", 1)[-1].lower().startswith("qp_ims_") for r in files)
    print(f'  version={config["mcfg_version"]} items={len(rows)} ims={ims} qp_ims={qp}'
          f" mbn_sha256={digest(data)}")
    if show_rows:
        print("  nv_ids=" + ",".join(str(r["nv_id"]) for r in rows if r["type"] == 1))
        for row in selected:
            raw = bytes.fromhex(row["data"])
            name = row["path"].rsplit("/", 1)[-1].lower()
            value = f" raw_tlv2={raw.hex()}" if name in SCALARS else ""
            print(f'  {row["offset"]:#06x} attrib={row["attrib"]:#04x} '
                  f'{row["path"]} bytes={len(raw)} sha256={digest(raw)}{value}')


def observations(report):
    """Emit complete ACK+indication blocks only and retain the query scope."""
    instance = None
    scope = None
    rows = []
    ack = False
    for line in report.splitlines():
        if match := re.fullmatch(r"PDC instance_arg=(-?\d+) init_rc=0", line):
            instance = int(match[1])
            scope = None
        elif match := QUERY.fullmatch(line):
            if scope is not None:
                yield scope, None
            scope = (instance, *match.groups())
            rows = []
            ack = False
        elif scope is not None:
            rows.append(line)
            if line == "  ack=0":
                ack = True
            if line.startswith("  indication="):
                yield scope, rows if ack and line == "  indication=0" else None
                scope = None
        if line.startswith("PDC release_rc=") and scope is not None:
            yield scope, None
            scope = None
    if scope is not None:
        yield scope, None


def replay(report, profiles):
    index = id_index(profiles)
    found = False
    for (instance, message, kind, sub), rows in observations(report):
        found = True
        print(f"instance_arg={instance} message=0x{message} type={kind} sub={sub}")
        if rows is None:
            print("  odczyt_niekompletny")
            continue
        printed = set()
        for line in rows:
            if match := ID.fullmatch(line):
                role, size, hash_id = match.groups()
                labels = sorted(label for label in index[int(size), hash_id]
                                if label.startswith("mcfg_sw/" if kind == "1" else "mcfg_hw/"))
                label = labels[0] if len(labels) == 1 else None
                print(f"  {role} len={size} sha256={hash_id} "
                      f"lokalna_sciezka={label or 'nieustalona'}")
                if label and label not in printed:
                    describe(profiles[label], show_rows=kind == "1")
                    printed.add(label)
            elif re.fullmatch(r"  ((active|pending) absent_tlv|list_count=[0-9]+)", line):
                print(line)
    if not found:
        print("PDC: brak bloków GET_SELECTED/LIST_CONFIGS")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--all", action="store_true", help="summarize the 20 factory SW MBNs")
    mode.add_argument("--profile", action="append", help="show records of a catalogue SW profile")
    mode.add_argument("--pdc-log", type=Path, help="join hashed PDC IDs to exact local path forms")
    args = parser.parse_args()
    profiles = catalogue(args.root)
    software = {label.removeprefix("mcfg_sw/generic/").removesuffix("/mcfg_sw.mbn"): path
                for label, path in profiles.items() if label.startswith("mcfg_sw/generic/")}
    if args.pdc_log:
        replay(args.pdc_log.read_text(encoding="utf-8", errors="replace"), profiles)
        return
    names = sorted(software) if args.all else args.profile
    for name in names:
        if name not in software:
            parser.error(f"unknown SW profile: {name}")
        print(name)
        describe(software[name], show_rows=not args.all)


if __name__ == "__main__":
    main()
