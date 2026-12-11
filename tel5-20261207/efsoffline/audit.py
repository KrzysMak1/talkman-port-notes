#!/usr/bin/env python3
"""Read-only Phase 1 audit for the Lumia 950 IMGEFS partition backups."""
import argparse
from collections import Counter
import hashlib
import math
import os
from pathlib import Path
import re
import stat
import struct
import sys


SECTOR = 0x200
PARTITION_SIZE = {
    "modemst1.img": 0x200000,
    "modemst2.img": 0x200000,
    "fsg.img": 0x200000,
    "fsc.img": 0x100000,
}
IMGEFS = {
    "modemst1.img": (16, b"IMGEFS1"),
    "modemst2.img": (17, b"IMGEFS2"),
    "fsg.img": (20, b"IMGEFSG"),
}
DIAG_ITEMS = {
    "/nv/item_files/ims/IMS_enable": "00",
    "/nv/item_files/modem/mmode/voice_domain_pref": "00",
    "/nv/item_files/modem/mmode/sms_domain_pref": "00",
    "/nv/item_files/ims/ims_operation_mode": "02",
}


def read_regular(directory, name, limit):
    # A nonblocking open plus fstat prevents treating FIFOs or block devices as
    # images. Reject final-component symlinks before opening their target.
    path = directory / name
    if not stat.S_ISREG(path.lstat().st_mode):
        raise ValueError(f"{name}: expected a regular file")
    fd = os.open(path, os.O_RDONLY | os.O_NONBLOCK | os.O_NOFOLLOW)
    with os.fdopen(fd, "rb") as stream:
        info = os.fstat(stream.fileno())
        if not stat.S_ISREG(info.st_mode):
            raise ValueError(f"{name}: expected a regular file")
        if info.st_size > limit:
            raise ValueError(f"{name}: unexpected file size")
        result = stream.read(limit + 1)
    if len(result) != info.st_size:
        raise ValueError(f"{name}: file length changed during read")
    return result


def verified_images(directory, label):
    manifest = {}
    manifest_data = read_regular(directory, "SHA256SUMS", 4096)
    for line in manifest_data.splitlines():
        match = re.fullmatch(rb"([0-9a-f]{64}) [ *]([a-z0-9]+\.img)", line)
        if not match:
            raise ValueError("invalid SHA256SUMS entry")
        name = match[2].decode("ascii")
        if name not in PARTITION_SIZE or name in manifest:
            raise ValueError("unexpected or repeated SHA256SUMS entry")
        manifest[name] = match[1]
    if manifest.keys() != PARTITION_SIZE.keys():
        raise ValueError("incomplete SHA256SUMS")

    images = {}
    for name, size in PARTITION_SIZE.items():
        data = read_regular(directory, name, size)
        if len(data) != size:
            raise ValueError(f"{name}: unexpected file size")
        if hashlib.sha256(data).hexdigest().encode("ascii") != manifest[name]:
            raise ValueError(f"{name}: SHA-256 mismatch")
        images[name] = data
    # This capture has one bare digest per line in acquisition order.
    phone = read_regular(directory, "phone-sha.txt", 4096).splitlines()
    if phone != [manifest[name] for name in PARTITION_SIZE]:
        raise ValueError("recorded readback mismatch")
    print(f"{label} local_manifest=4/4 recorded_phone_readback=4/4")
    return images


def imgefs_payload_range(name, image):
    expected_id, marker = IMGEFS[name]
    if image[0x28:0x2F] != marker:
        raise ValueError(f"{name}: unexpected IMGEFS slot marker")
    (image_id, version, header_extra, load_address, image_size, code_size,
     signature_address, signature_size, cert_address, cert_size) = (
        struct.unpack_from("<10I", image)
    )
    if image_id != expected_id or version != 3 or header_extra != SECTOR - 40:
        raise ValueError(f"{name}: unsupported IMGEFS header")
    if image_size == 0 or image_size % SECTOR or image_size > len(image) - SECTOR:
        raise ValueError(f"{name}: invalid payload range")
    if code_size != image_size or signature_size or cert_size:
        raise ValueError(f"{name}: unsupported IMGEFS section sizes")
    end_address = (load_address + image_size) & 0xFFFFFFFF
    if signature_address != end_address or cert_address != end_address:
        raise ValueError(f"{name}: inconsistent IMGEFS section pointers")
    return SECTOR, SECTOR + image_size


def observe_image(name, image):
    start, end = imgefs_payload_range(name, image)
    # MPSS processes the first payload sector as 0x1c0 bytes plus a 0x40
    # trailer. Shape checks here do not authenticate the stored superblock.
    trailer = image[start + 0x1C0:start + SECTOR]
    matches_trailer = (
        len(trailer) == 64 and any(trailer[:32]) and trailer[32] == 1
        and any(trailer[33:49]) and not any(trailer[49:])
    )
    trailer_status = "matches_layout" if matches_trailer else "unrecognized"
    page_size = 4096
    first_page = ((start + page_size - 1) // page_size) * page_size
    pages = range(first_page, end - page_size + 1, page_size)
    high_entropy = 0
    for offset in pages:
        counts = Counter(image[offset:offset + page_size])
        entropy = -sum(
            (count / page_size) * math.log2(count / page_size)
            for count in counts.values()
        )
        high_entropy += entropy >= 7.8
    raw_magic_count = image.count(b"EFSSuper") + image.count(b"SSFErepu")
    names_found = sum(Path(path).name.encode("ascii") in image for path in DIAG_ITEMS)
    print(
        f"{name} size={len(image)} marker={IMGEFS[name][1].decode('ascii')}@0x28 "
        f"mbn_version=3 payload=[0x{start:x},0x{end:x}) "
        f"aligned_4k_entropy_ge_7.8={high_entropy}/{len(pages)} "
        f"raw_efs2_magic_count={raw_magic_count} approved_item_names_found={names_found}/4 "
        f"rmts_superblock_crypto_trailer={trailer_status}"
    )


def compare_sectors(before, after):
    """Report contiguous differing ranges in partition coordinates, end exclusive."""
    ranges = []
    count = 0
    for offset in range(0, len(before), SECTOR):
        end = offset + SECTOR
        if before[offset:end] == after[offset:end]:
            continue
        count += 1
        if ranges and ranges[-1][1] == offset:
            ranges[-1] = (ranges[-1][0], end)
        else:
            ranges.append((offset, end))
    return count, " ".join(f"[0x{start:x},0x{end:x})" for start, end in ranges) or "none"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("backup", type=Path, help="directory with the four images and manifests")
    parser.add_argument("--older", type=Path, help="compare against a second verified backup")
    args = parser.parse_args()
    try:
        images = verified_images(args.backup, "input")
        older = verified_images(args.older, "older") if args.older else None
        for name in IMGEFS:
            observe_image(name, images[name])
        if older:
            print("historical_comparison=older_to_input sector_size=512")
            for name in images:
                count, ranges = compare_sectors(older[name], images[name])
                print(f"{name} changed_sectors={count} ranges={ranges}")
    except ValueError as exc:
        print(f"audit: {exc}", file=sys.stderr)
        return 1
    except OSError as exc:
        print(f"audit: could not read backup files (errno={exc.errno})", file=sys.stderr)
        return 1

    for path, expected in DIAG_ITEMS.items():
        print(f"{path} diag_expected={expected} modemst1=unknown modemst2=unknown")
    print("efs2_superblock=unknown log=unknown allocation=unknown record_integrity=unknown")
    print("mirror_current=unknown diag_cross_check=unavailable")
    print("phase1=BLOCKED reason=IMGEFS_payload_has_no_validated_decoder")
    print("phase2=NOT_RUN candidate_images=0 candidate_diff=unavailable")
    return 2


if __name__ == "__main__":
    sys.exit(main())
