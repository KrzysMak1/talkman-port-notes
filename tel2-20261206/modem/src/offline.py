#!/usr/bin/env python3
"""Odczyt kopii i budowa propozycji IMS. Wyniki na stdout, brak transportu do telefonu."""
import argparse
from collections import Counter
import hashlib
import json
import math
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "android-19-port/volte"))
sys.dont_write_bytecode = True
from mbn_items import items, load_segment

CONFIGS = ROOT / "local-resources/extracted/modem-firmware/image/modem_pr/mcfg/configs"
CATALOGUE = CONFIGS / "mcfg_sw/generic"
BACKUP = ROOT / "flash-12l-20261126/modem-efs-20261206"
BACKUP_FILES = ("modemst1.img", "modemst2.img", "fsg.img", "fsc.img")
ATT = "na/att/volte"
EE = "eu/ee/consumer"
IMS = "/nv/item_files/ims/"
MMODE = "/nv/item_files/modem/mmode/"
SAFE_VALUES = {
    IMS + "IMS_enable": b"\x01",
    IMS + "ims_operation_mode": b"\x05",
    MMODE + "voice_domain_pref": b"\x03",
    MMODE + "sms_domain_pref": b"\x01",
    MMODE + "ue_usage_setting": b"\x00",
    MMODE + "supplement_service_domain_pref": b"\x01",
}
WFC_TEXT = "/data/iwlan_s2b_config.txt"
WFC_PATHS = {
    WFC_TEXT,
    IMS + "qp_ims_wifi_config",
    IMS + "ims_rat_ho_config",
    "/efsprofiles/imshandoverconfig",
    "/nv/item_files/data/wlan_config/wlan_offload_config",
    "/nv/item_files/data/wlan_config/iwlan_s2b_mtu_val",
    MMODE + "wifi_config",
}
SOURCE_HASHES = {
    ATT: "d479a60e25205dd685553bf53e2c69000d7bf93738409c7728890db57b02bc56",
    EE: "a0874f23c922a500b4098fe833203308c46a059fd0ca49e5f73d5708de17714b",
}
ZERO_RANGES = {
    # Offsets are relative to the TLV 2 value, including its envelope byte.
    IMS + "qp_ims_reg_config": ((39, b"155.165.125.199:5060"),),
    IMS + "qp_ims_sms_config": ((1, b"10138"), (258, b"0x640E"), (326, b"one.att.net")),
    IMS + "qp_ims_ut_config": ((2, b"nxtgenphone"), (578, b"simservs.ngn.etsi.org")),
    IMS + "qp_ims_voip_config": ((137, b"n-way_voice"),),
}
FORBIDDEN_MARKERS = (
    b"155.165.125.199", b"one.att.net", b"nxtgenphone", b"23433,23430",
    b"simservs.ngn.etsi.org", b"n-way_voice",
)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def backup_images(base):
    manifest = {}
    for line in (base / "SHA256SUMS").read_text(encoding="ascii").splitlines():
        match = re.fullmatch(r"([0-9a-f]{64}) [ *](modemst[12]\.img|fsg\.img|fsc\.img)", line)
        if not match or match[2] in manifest:
            raise ValueError("invalid or duplicate SHA256SUMS entry")
        manifest[match[2]] = match[1]
    if set(manifest) != set(BACKUP_FILES):
        raise ValueError("incomplete SHA256SUMS")
    images = {}
    for name in BACKUP_FILES:
        data = (base / name).read_bytes()
        if sha(data) != manifest[name]:
            raise ValueError(f"{name}: SHA-256 mismatch")
        images[name] = data
    return images


def entropy(data):
    return -sum(n / len(data) * math.log2(n / len(data)) for n in Counter(data).values())


def audit(base):
    paths = efs_probe_paths(generated_profile())
    signatures = {Path(path).name.encode("ascii") for path in paths}
    signatures.update({b"/nv/item_files", b"qp_ims_", b"MCFG", b"gen_3gpp", b"efs_raw"})
    images = backup_images(base)
    print("Kopie: 4/4 zgodne z SHA256SUMS")
    for name, data in images.items():
        header = next((s.decode("ascii") for s in (b"IMGEFS1", b"IMGEFS2", b"IMGEFS")
                       if data[40:].startswith(s)), "brak")
        pages = [data[i:i + 4096] for i in range(4096, min(len(data), 0x180000), 4096)]
        random_like = sum(entropy(page) >= 7.8 for page in pages)
        hits = sorted((s.decode("ascii"), data.count(s)) for s in signatures if s in data)
        print(f"{name} size={len(data)} marker_at_0x28={header} "
              f"pages_entropy_ge_7.8={random_like}/{len(pages)} plain_matches={hits}")
    print("Stan plików IMS/WFC/mmode oraz aktywny PDC: unknown")


def config(path):
    parsed = items(load_segment(path.read_bytes()))
    if len(parsed["items"]) != parsed["declared_items"]:
        raise ValueError("incomplete MCFG record stream")
    return [row for row in parsed["items"] if row["type"] == 2]


def catalogue_evidence():
    population = Counter()
    ordinary = set()
    wrapped = set()
    for path in sorted(CATALOGUE.rglob("*.mbn")):
        for record in config(path):
            attr, data, name = record["attrib"], record["data"], record["path"]
            population[(attr, data[:2])] += 1
            if name.startswith((IMS, MMODE)):
                if attr == 0x09:
                    ordinary.add((name, data))
                if attr == 0x19 and data[:2] == "07":
                    wrapped.add((name, data[2:]))
    return {
        "attr_0x19_with_07": population[(0x19, "07")],
        "attr_0x19_total": sum(count for (a, _), count in population.items() if a == 0x19),
        "matching_prefix_pairs": len({name for name, data in ordinary & wrapped}),
    }


def candidate(path, original):
    if not original.startswith(b"\x07"):
        raise ValueError("unexpected envelope")
    value = bytearray(original)
    transformations = []
    for offset, expected in ZERO_RANGES.get(path, ()):
        end = offset + len(expected)
        if value[offset:end] != expected:
            raise ValueError(f"source value mismatch in {path} at {offset}")
        value[offset:end] = bytes(len(expected))
        transformations.append(f"zero TLV-2 [{offset}:{end}]")
    if path == WFC_TEXT:
        line = b"epdg_plmn_list:23433,23430;\n"
        if value.count(line) != 1 or not value.startswith(b"\x07static_fqdn_enabled:FALSE;\n"):
            raise ValueError("unexpected WFC structure")
        value = value.replace(line, b"")
        transformations.append("remove EE epdg_plmn_list line")
    if path == MMODE + "supplement_service_domain_pref":
        if original != b"\x07\x02":
            raise ValueError("unexpected supplementary domain")
        value[1] = 1
        transformations.append("candidate CS policy using reference non_volt")
    proposed = bytes(value[1:])
    if path in SAFE_VALUES and proposed != SAFE_VALUES[path]:
        raise ValueError(f"unexpected scalar {path}")
    if any(marker in proposed for marker in FORBIDDEN_MARKERS):
        raise ValueError(f"unremoved carrier data in {path}")
    return proposed, transformations


def generated_profile():
    rows = {}
    for source in (ATT, EE):
        path = CATALOGUE / source / "mcfg_sw.mbn"
        if sha(path.read_bytes()) != SOURCE_HASHES[source]:
            raise ValueError(f"source MBN checksum mismatch ({source})")
        for record in config(path):
            name = record["path"]
            selected = ((name.startswith(IMS) or name in SAFE_VALUES) if source == ATT
                        else name in WFC_PATHS)
            if not selected:
                continue
            if name in rows or record["attrib"] != 0x19:
                raise ValueError(f"duplicate or unsupported record {name}")
            original = bytes.fromhex(record["data"])
            proposed, changes = candidate(name, original)
            rows[name] = {
                "path": name,
                "source": source,
                "mcfg_offset": f"0x{record['offset']:x}",
                "source_tlv2_sha256": sha(original),
                "candidate_hex": proposed.hex(),
                "candidate_sha256": sha(proposed),
                "changes": changes,
                "old_state": "unknown",
            }
    if not (WFC_PATHS | SAFE_VALUES.keys()) <= rows.keys():
        raise ValueError("incomplete proposed profile")
    return {
        "format": "talkman-ims-candidate-v1",
        "write_ready": False,
        "envelope": "strip 07 for comparison only; verify file bytes and subscription mapping on device",
        "source_sha256": SOURCE_HASHES,
        "catalogue": catalogue_evidence(),
        "files": [rows[path] for path in sorted(rows)],
    }


def efs_probe_paths(plan):
    paths = {row["path"] for row in plan["files"]}
    for mbn in sorted(CATALOGUE.rglob("*.mbn")):
        paths.update(row["path"] for row in config(mbn) if row["path"].startswith(IMS))
    if any(not re.fullmatch(r"/[A-Za-z0-9_/.]+", path) or ".." in path for path in paths):
        raise ValueError("unexpected path in MCFG catalogue")
    return paths


def efs_report(plan, report):
    compared = {row["path"] for row in plan["files"]}
    paths = efs_probe_paths(plan)
    found = {}
    seen = set()
    path = None
    for line in report.splitlines():
        if line.startswith("EFS path="):
            path = line.removeprefix("EFS path=")
            if path not in paths or path in seen:
                raise ValueError("unexpected or repeated EFS path")
            seen.add(path)
        elif path and line.startswith("  state="):
            match = re.fullmatch(
                r"  state=present bytes=([0-9]{1,4}) leading_07=[01] "
                r"sha256=([0-9a-f]{64})(?: value=([0-9a-f]{2}|07[0-9a-f]{2}))?", line
            )
            if match:
                size, digest, scalar = int(match[1]), match[2], match[3]
                if size > 4096 or (scalar and (path not in SAFE_VALUES or size != len(scalar) // 2
                                                or sha(bytes.fromhex(scalar)) != digest)):
                    raise ValueError("invalid EFS report item")
                found[path] = {"state": "present", "sha256": digest, "size": size}
                if scalar:
                    found[path]["hex"] = scalar
            elif line == "  state=absent stat_errno=2":
                found[path] = {"state": "absent"}
            path = None
    return {path: value for path, value in found.items() if path in compared}


def compare(plan, old=None):
    old = {} if old is None else old
    if not isinstance(old, dict) or set(old) - {row["path"] for row in plan["files"]}:
        raise ValueError("unexpected paths in old snapshot")
    for row in plan["files"]:
        path = row["path"]
        record = old.get(path, {"state": "unknown"})
        state = record["state"]
        if state == "present":
            if "hex" in record:
                data = bytes.fromhex(record["hex"])
                size, digest = len(data), sha(data)
                safe_scalar = size == 1 or (size == 2 and data[0] == 7)
                scalar = data.hex() if path in SAFE_VALUES and safe_scalar else None
            else:
                size, digest, scalar = record["size"], record["sha256"], None
                if not isinstance(size, int) or not 0 <= size <= 4096 or not re.fullmatch(
                        r"[0-9a-f]{64}", digest):
                    raise ValueError("invalid EFS digest row")
            value = scalar if scalar else f"present:{size}B:sha256={digest}"
            comparison = "equal" if digest == row["candidate_sha256"] else "different"
        elif state in ("unknown", "absent") and "hex" not in record:
            value = state
            comparison = "unknown" if state == "unknown" else "would_create"
        else:
            raise ValueError("invalid old snapshot row")
        yield f"{path} old={value} new={row['candidate_hex']} comparison={comparison}"


def pdc_labels(report):
    known = {}
    for path in sorted(CONFIGS.rglob("*.mbn")):
        if path.name not in {"mcfg_sw.mbn", "mcfg_hw.mbn"}:
            continue
        label = path.relative_to(CONFIGS).as_posix()
        variants = (label, "/modem_pr/mcfg/configs/" + label, "modem_pr/mcfg/configs/" + label)
        for variant in variants:
            for ending in (b"", b"\0"):
                data = variant.encode("ascii") + ending
                known.setdefault((len(data), sha(data)), set()).add(label)
    found = re.findall(r"^  (active|pending|config) len=([0-9]{1,3}) sha256=([0-9a-f]{64})$",
                       report, re.MULTILINE)
    for kind, size, digest in sorted(set(found)):
        labels = sorted(known.get((int(size), digest), ()))
        print(f"{kind} len={size} sha256={digest} catalogue={' '.join(labels) or 'unresolved'}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    audit_args = sub.add_parser("audit")
    audit_args.add_argument("--backup", type=Path, default=BACKUP)
    sub.add_parser("profile")
    sub.add_parser("paths")
    pdc = sub.add_parser("pdc-labels")
    pdc.add_argument("report", type=Path)
    dry = sub.add_parser("dry-run")
    old_input = dry.add_mutually_exclusive_group()
    old_input.add_argument("--old-json", type=Path)
    old_input.add_argument("--efs-report", type=Path)
    args = parser.parse_args()
    if args.command == "audit":
        audit(args.backup)
    elif args.command == "profile":
        print(json.dumps(generated_profile(), indent=2))
    elif args.command == "paths":
        paths = efs_probe_paths(generated_profile()) - {IMS + "IMS_enable"}
        print("// Generated by offline.py paths.")
        for path in sorted(paths):
            print(f'    "{path}",')
    elif args.command == "pdc-labels":
        pdc_labels(args.report.read_text())
    else:
        plan = generated_profile()
        snapshot = json.loads(args.old_json.read_text()) if args.old_json else None
        if args.efs_report:
            snapshot = efs_report(plan, args.efs_report.read_text())
        print("write_ready=false; old=unknown means no verified readback")
        for line in compare(plan, snapshot):
            print(line)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, TypeError) as error:
        # Arguments and arbitrary content from private files stay out of logs.
        if isinstance(error, ValueError) and str(error).startswith((
            "source ", "unexpected ", "invalid ", "incomplete ", "modemst", "fsg.", "fsc.",
            "unremoved ", "duplicate ",
        )):
            sys.exit(str(error))
        sys.exit(f"Offline input rejected ({type(error).__name__})")
