#!/usr/bin/env python3
"""Read-only validation of completed Talkman images. Never flashes or mounts.

Only sparse conversions/logs/reports are written, under work/image-validation
and outputs. Do not run while the selected images or ROM ZIP are being built.
"""
import argparse
from collections import Counter
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import shutil
import struct
import subprocess
import sys
import tempfile
import zipfile
import zlib


PROJECT = Path(__file__).resolve().parent.parent
LIMITS = dict(boot=33554432, recovery=33554432, system=3221225472, vendor=260046848)
VENDOR_PHONE_BYTES = 272629760
# This exact compatibility DTB was verified on RM-1104. It retains the stock
# Qualcomm compatible strings; do not accept arbitrary CDP/MTP device trees.
VERIFIED_TALKMAN_COMPAT_DTB = "03f96a3609bac7245d47a17fe4a1d49fcaf7855b66e5cdf4a4211da9b3b188ae"
BLOCK = 4096
MIB = 1024 * 1024
ZERO = bytes(MIB)


class InvalidImage(Exception):
    pass


def need(condition, text):
    if not condition:
        raise InvalidImage(text)


def align(value, boundary):
    return (value + boundary - 1) // boundary * boundary


def exact(stream, length):
    data = stream.read(length)
    need(len(data) == length, "Unexpected end of file")
    return data


def digest_file(path):
    h = hashlib.sha256()
    with path.open("rb") as stream:
        for data in iter(lambda: stream.read(8 * MIB), b""):
            h.update(data)
    return h.hexdigest()


def file_state(path):
    s = path.stat()
    return s.st_size, s.st_mtime_ns, s.st_ino


def reserve(path, minimum, additional=0):
    free = shutil.disk_usage(path).free
    need(free - additional >= minimum,
         "Disk reserve would fall below {} GiB (free {}, additional {})".format(minimum // (1024 ** 3), free, additional))
    return free


def sparse_to_raw(source, destination, limit, minimum_reserve):
    """Strict Android sparse v1 parser, matching libsparse's cumulative CRC32."""
    with source.open("rb") as inp:
        head = exact(inp, 28)
        magic, major, minor, file_h, chunk_h, blocksize, blocks, chunks, image_crc = struct.unpack("<I4H4I", head)
        need(magic == 0xED26FF3A and major == 1, "Unsupported sparse magic/version")
        need(28 <= file_h <= source.stat().st_size and chunk_h >= 12, "Invalid sparse header lengths")
        need(blocksize > 0 and blocksize % 4 == 0, "Invalid sparse block size")
        expanded = blocksize * blocks
        need(0 < expanded <= limit, "Expanded sparse image exceeds partition limit")
        need(chunks <= (source.stat().st_size - file_h) // chunk_h, "Impossible sparse chunk count")
        exact(inp, file_h - 28)
        reserve(destination.parent, minimum_reserve, expanded)
        fd, temporary = tempfile.mkstemp(prefix=destination.name + ".", dir=str(destination.parent))
        crc, output_blocks, counts = 0, 0, Counter()
        try:
            with os.fdopen(fd, "w+b") as out:
                for index in range(chunks):
                    typ, reserved, chunk_blocks, total = struct.unpack("<2H2I", exact(inp, 12))
                    need(total >= chunk_h, "Sparse chunk total smaller than header")
                    need(inp.tell() - 12 + total <= source.stat().st_size, "Sparse chunk extends beyond file")
                    exact(inp, chunk_h - 12)
                    payload, logical = total - chunk_h, chunk_blocks * blocksize
                    counts[hex(typ)] += 1
                    if typ != 0xCAC4:
                        need(chunk_blocks > 0 and output_blocks + chunk_blocks <= blocks, "Sparse chunk exceeds declared output blocks")
                    reserve(destination.parent, minimum_reserve)
                    if typ == 0xCAC1:  # RAW
                        need(payload == logical, "RAW chunk length mismatch")
                        remaining = logical
                        while remaining:
                            reserve(destination.parent, minimum_reserve)
                            data = exact(inp, min(MIB, remaining))
                            out.write(data)
                            crc = zlib.crc32(data, crc)
                            remaining -= len(data)
                    elif typ == 0xCAC2:  # FILL
                        need(payload == 4, "FILL chunk must contain one 32-bit value")
                        value = exact(inp, 4)
                        pattern = value * (MIB // 4)
                        remaining = logical
                        while remaining:
                            reserve(destination.parent, minimum_reserve)
                            data = pattern[:min(MIB, remaining)]
                            out.write(data)
                            crc = zlib.crc32(data, crc)
                            remaining -= len(data)
                    elif typ == 0xCAC3:  # DONT_CARE; logical zeros in a fresh sparse output
                        need(payload == 0, "DONT_CARE chunk has payload")
                        out.seek(logical, os.SEEK_CUR)
                        remaining = logical
                        while remaining:
                            n = min(MIB, remaining)
                            crc = zlib.crc32(ZERO[:n], crc)
                            remaining -= n
                    elif typ == 0xCAC4:  # cumulative CRC32, no logical blocks
                        need(payload == 4 and chunk_blocks == 0, "Invalid CRC32 chunk")
                        expected = struct.unpack("<I", exact(inp, 4))[0]
                        need(expected == (crc & 0xFFFFFFFF), "Sparse CRC32 chunk mismatch")
                    else:
                        raise InvalidImage("Unknown sparse chunk type " + hex(typ))
                    if typ != 0xCAC4:
                        output_blocks += chunk_blocks
                need(output_blocks == blocks, "Sparse output block count mismatch")
                need(inp.read(1) == b"", "Unexpected data after sparse chunks")
                need(image_crc == 0 or image_crc == (crc & 0xFFFFFFFF), "Sparse image checksum mismatch")
                out.truncate(expanded)
                out.flush()
                os.fsync(out.fileno())
            reserve(destination.parent, minimum_reserve)
            os.replace(temporary, destination)
        finally:
            if os.path.exists(temporary):
                os.unlink(temporary)
        return dict(sparse=True, major=major, minor=minor, block_size=blocksize,
                    total_blocks=blocks, chunks=chunks, chunk_types=dict(counts),
                    expanded_bytes=expanded, computed_crc32="{:08x}".format(crc & 0xFFFFFFFF),
                    header_crc32="{:08x}".format(image_crc), raw_file=str(destination))


def ext4_validate(source, name, work, minimum_reserve):
    with source.open("rb") as stream:
        magic = stream.read(4)
    if magic == struct.pack("<I", 0xED26FF3A):
        raw = work / (name + ".raw.img")
        need(not raw.is_symlink(), "Raw output path must not be a symbolic link")
        info = sparse_to_raw(source, raw, LIMITS[name], minimum_reserve)
    else:
        raw = source
        info = dict(sparse=False, expanded_bytes=source.stat().st_size, raw_file=str(raw))
        need(0 < info["expanded_bytes"] <= LIMITS[name], "Raw image exceeds partition limit")
    with raw.open("rb") as stream:
        stream.seek(1024)
        sb = exact(stream, 1024)
    need(struct.unpack_from("<H", sb, 56)[0] == 0xEF53, "Missing ext4 superblock magic")
    log_block = struct.unpack_from("<I", sb, 24)[0]
    need(log_block <= 6, "Invalid ext4 block size")
    blocksize = 1024 << log_block
    incompat = struct.unpack_from("<I", sb, 96)[0]
    fsblocks = struct.unpack_from("<I", sb, 4)[0]
    if incompat & 0x80:
        fsblocks |= struct.unpack_from("<I", sb, 336)[0] << 32
    fsbytes = fsblocks * blocksize
    need(0 < fsbytes <= info["expanded_bytes"] <= LIMITS[name], "Ext4 filesystem extends beyond image or partition")
    fsck = shutil.which("e2fsck")
    if not fsck:
        candidate = PROJECT / "work/android/out/host/linux-x86/bin/e2fsck"
        fsck = str(candidate) if candidate.is_file() else None
    need(fsck is not None, "e2fsck is unavailable")
    before = file_state(raw)
    # -n opens read-only; -f forces all checks. No repairs, mounts or journal writes.
    argv = [fsck, "-f", "-n", str(raw)]
    result = subprocess.run(argv, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=600)
    log = work / (name + ".e2fsck.log")
    log.write_text(result.stdout)
    info.update(ext4_block_size=blocksize, ext4_blocks=fsblocks, ext4_bytes=fsbytes,
                partition_limit_bytes=LIMITS[name], partition_margin_bytes=LIMITS[name] - info["expanded_bytes"],
                e2fsck_command=argv, e2fsck_exit_code=result.returncode, e2fsck_log=str(log))
    need(file_state(raw) == before, "e2fsck changed the image")
    need(result.returncode == 0, "e2fsck -fn did not report a clean filesystem; see " + str(log))
    if name == "vendor":
        info.update(actual_phone_partition_bytes=VENDOR_PHONE_BYTES,
                    actual_phone_margin_bytes=VENDOR_PHONE_BYTES - info["expanded_bytes"])
    return info


def gunzip(data, maximum):
    need(data.startswith(b"\x1f\x8b"), "Expected gzip data")
    decoder = zlib.decompressobj(16 + zlib.MAX_WBITS)
    raw = decoder.decompress(data, maximum + 1)
    need(len(raw) <= maximum and not decoder.unconsumed_tail, "Gzip expands beyond safety limit")
    raw += decoder.flush()
    need(decoder.eof and len(raw) <= maximum, "Incomplete or oversized gzip stream")
    return raw, decoder.unused_data


def fdt_sequence(data):
    results, offset = [], 0
    while offset < len(data):
        if not any(data[offset:]):
            break
        need(len(data) - offset >= 40, "Truncated appended FDT header")
        h = struct.unpack_from(">10I", data, offset)
        need(h[0] == 0xD00DFEED and 40 <= h[1] <= len(data) - offset, "Bad FDT magic/size")
        b = data[offset:offset + h[1]]
        need(h[2] + h[9] <= len(b) and h[3] + h[8] <= len(b), "FDT sections outside blob")
        strings, pos, end = b[h[3]:h[3] + h[8]], h[2], h[2] + h[9]
        nodes, props, sensors, ended = [], {}, [], False
        while pos + 4 <= end:
            token = struct.unpack_from(">I", b, pos)[0]
            pos += 4
            if token == 1:
                n = b.find(b"\0", pos, end)
                need(n >= 0, "Unterminated FDT node name")
                nodes.append(b[pos:n].decode(errors="replace"))
                pos = align(n + 1, 4)
            elif token == 2:
                need(bool(nodes), "Unbalanced FDT node end")
                nodes.pop()
            elif token == 3:
                need(pos + 8 <= end, "Truncated FDT property")
                length, nameoff = struct.unpack_from(">II", b, pos)
                pos += 8
                need(nameoff < len(strings) and pos + length <= end, "FDT property outside sections")
                n = strings.find(b"\0", nameoff)
                need(n >= 0, "Unterminated FDT property name")
                name = strings[nameoff:n].decode(errors="replace")
                value = b[pos:pos + length]
                pos = align(pos + length, 4)
                if len(nodes) == 1 and name in ("model", "compatible"):
                    props[name] = value.rstrip(b"\0").decode(errors="replace").split("\0")
                if name == "qcom,sensor-name":
                    sensors.append(value.rstrip(b"\0").decode(errors="replace"))
            elif token == 4:
                pass
            elif token == 9:
                need(not nodes, "FDT ended inside a node")
                ended = True
                break
            else:
                raise InvalidImage("Unknown FDT structure token " + str(token))
        need(ended, "FDT_END missing")
        results.append(dict(offset=offset, bytes=len(b), properties=props, sensor_names=sensors,
                            sha256=hashlib.sha256(b).hexdigest()))
        offset += len(b)
    return results


def cpio_newc(data):
    position, names = 0, []
    while position < len(data):
        need(position + 110 <= len(data), "Truncated cpio header")
        head = data[position:position + 110]
        need(head[:6] in (b"070701", b"070702"), "Unsupported cpio format")
        values = [int(head[6 + i * 8:14 + i * 8], 16) for i in range(13)]
        size, name_size = values[6], values[11]
        need(0 < name_size <= len(data) - position - 110, "Invalid cpio name size")
        name_start = position + 110
        name_bytes = data[name_start:name_start + name_size]
        need(name_bytes.endswith(b"\0"), "Unterminated cpio filename")
        name = name_bytes[:-1].decode(errors="replace")
        payload = align(name_start + name_size, 4)
        need(payload + size <= len(data), "cpio file outside ramdisk")
        position = align(payload + size, 4)
        if name == "TRAILER!!!":
            return dict(format="newc", entries=len(names), names=names, trailer=True)
        names.append(name)
    raise InvalidImage("cpio trailer missing")


def boot_validate(path):
    data = path.read_bytes()
    need(data[:8] == b"ANDROID!" and len(data) >= 1632, "Missing Android boot header")
    ksize, kaddr, rsize, raddr, ssize, saddr, tags, page, version, osversion = struct.unpack_from("<10I", data, 8)
    need(version in (0, 1, 2), "Unsupported boot header version/legacy dt-size field: " + str(version))
    need(page in (2048, 4096, 8192, 16384, 32768, 65536), "Invalid boot page size")
    header_size = (1632, 1648, 1660)[version]
    need(header_size <= page and len(data) >= header_size and ksize > 0 and rsize > 0, "Invalid boot section/header sizes")
    koff, roff = page, page + align(ksize, page)
    soff = roff + align(rsize, page)
    need(soff + ssize <= len(data), "Boot sections extend beyond file")
    kernel, ramdisk = data[koff:koff + ksize], data[roff:roff + rsize]
    second = data[soff:soff + ssize]
    raw_kernel, appended = gunzip(kernel, 128 * MIB)
    need(len(raw_kernel) >= 64 and raw_kernel[56:60] == b"ARM\x64", "Invalid decompressed ARM64 Image header")
    dtbs = fdt_sequence(appended)
    dtbo, dtb = b"", b""
    used = soff + align(ssize, page)
    if version >= 1:
        dtbo_size, dtbo_offset, declared_header = struct.unpack_from("<IQI", data, 1632)
        need(declared_header == header_size, "Boot declared header size mismatch")
        need(not dtbo_size or (dtbo_offset >= used and dtbo_offset + dtbo_size <= len(data)), "Recovery DTBO outside boot file")
        dtbo = data[dtbo_offset:dtbo_offset + dtbo_size] if dtbo_size else b""
        if dtbo_size:
            used = dtbo_offset + align(dtbo_size, page)
    if version >= 2:
        dtb_size, dtb_addr = struct.unpack_from("<IQ", data, 1648)
        need(dtb_size > 0 and used + dtb_size <= len(data), "DTB outside boot file")
        dtb = data[used:used + dtb_size]
        dtbs += fdt_sequence(dtb)
    talkman = [d for d in dtbs if
               "mmo,talkman" in d["properties"].get("compatible", []) or
               d["sha256"] == VERIFIED_TALKMAN_COMPAT_DTB]
    need(bool(talkman), "Talkman DTB was not found in boot image")
    need(any("mot_imx230" in d["sensor_names"] for d in talkman), "Talkman DTB does not identify mot_imx230")
    need(b"talkman-cci-scan" in raw_kernel, "Compiled talkman-cci-scan driver string missing")
    if ramdisk.startswith(b"\x1f\x8b"):
        raw_ramdisk, unused = gunzip(ramdisk, 256 * MIB)
        need(not any(unused), "Unexpected data after ramdisk gzip")
        rinfo = cpio_newc(raw_ramdisk)
        rinfo.update(compression="gzip", expanded_bytes=len(raw_ramdisk))
    elif ramdisk[:6] in (b"070701", b"070702"):
        rinfo = cpio_newc(ramdisk)
        rinfo.update(compression="none", expanded_bytes=len(ramdisk))
    else:
        raise InvalidImage("Ramdisk compression is unsupported; no silent pass")
    # Lineage's legacy mkbootimg includes an extra zero-size dt field in the ID.
    ids = []
    for legacy_zero_dt in (False, True):
        h = hashlib.sha1()
        sections = [kernel, ramdisk, second]
        if legacy_zero_dt:
            sections.append(b"")
        if version >= 1:
            sections.append(dtbo)
        if version >= 2:
            sections.append(dtb)
        for section in sections:
            h.update(section)
            h.update(struct.pack("<I", len(section)))
        ids.append(h.digest())
    need(data[576:596] in ids, "Boot image ID SHA1 mismatch")
    return dict(header_version=version, page_size=page, kernel_bytes=ksize, ramdisk_bytes=rsize,
                second_bytes=ssize, kernel_sha256=hashlib.sha256(kernel).hexdigest(),
                raw_kernel_bytes=len(raw_kernel), arm64_magic="41524d64", talkman_cci_scan=True,
                talkman_mot_imx230=True, dtbs=dtbs, ramdisk=rinfo, boot_id_sha1_valid=True,
                cmdline=(data[64:576].split(b"\0")[0] + data[608:1632].split(b"\0")[0]).decode(errors="replace"))


def ranges(text, maximum):
    values = [int(n) for n in text.split(",")]
    need(values and values[0] == len(values) - 1 and values[0] % 2 == 0, "Malformed transfer-list range")
    total, end = 0, 0
    for start, stop in zip(values[1::2], values[2::2]):
        need(0 <= start < stop <= maximum, "Transfer range exceeds partition limit")
        total += stop - start
        end = max(end, stop)
    return total, end


def transfer_validate(data, partition):
    lines = data.decode("utf-8").splitlines()
    need(len(lines) >= 2, "Truncated transfer list")
    version, written = int(lines[0]), int(lines[1])
    need(version in (1, 2, 3, 4), "Unknown transfer list version")
    start = 2 if version == 1 else 4
    need(len(lines) >= start, "Truncated transfer list header")
    maximum = LIMITS[partition] // BLOCK
    need(0 <= written <= maximum, "Transfer-list written block count exceeds partition")
    if version >= 2:
        need(0 <= int(lines[2]) <= maximum and 0 <= int(lines[3]) <= maximum,
             "Invalid transfer-list stash header")
    maximum_end, new_blocks, commands = 0, 0, Counter()
    for line in lines[start:]:
        if not line.strip():
            continue
        tokens = line.split()
        op = tokens[0]
        commands[op] += 1
        if op in ("new", "zero", "erase"):
            need(len(tokens) == 2, "Invalid full-transfer command")
            count, end = ranges(tokens[1], maximum)
            maximum_end = max(maximum_end, end)
            if op == "new":
                new_blocks += count
        elif op == "move" and version >= 3:
            need(len(tokens) >= 5, "Malformed move command")
            _, end = ranges(tokens[2], maximum)
            maximum_end = max(maximum_end, end)
            if tokens[4] != "-":
                _, end = ranges(tokens[4], maximum)
                maximum_end = max(maximum_end, end)
        elif op in ("bsdiff", "imgdiff") and version >= 3:
            need(len(tokens) >= 8, "Malformed diff command")
            _, end = ranges(tokens[5], maximum)
            maximum_end = max(maximum_end, end)
            if tokens[7] != "-":
                _, end = ranges(tokens[7], maximum)
                maximum_end = max(maximum_end, end)
        elif op == "stash":
            need(len(tokens) == 3, "Malformed stash command")
            _, end = ranges(tokens[2], maximum)
            maximum_end = max(maximum_end, end)
        elif op == "free":
            need(len(tokens) == 2, "Malformed free command")
        elif op == "compute_hash_tree":
            need(len(tokens) == 6, "Malformed hash-tree command")
            for r in tokens[1:3]:
                _, end = ranges(r, maximum)
                maximum_end = max(maximum_end, end)
        else:
            raise InvalidImage("Unsupported transfer command/version: " + line)
    return dict(version=version, written_blocks=written, commands=dict(commands),
                maximum_range_end_block=maximum_end, maximum_range_extent_bytes=maximum_end * BLOCK,
                partition_limit_bytes=LIMITS[partition], new_data_bytes=new_blocks * BLOCK)


def zip_validate(path, image_results):
    before = file_state(path)
    info = dict(path=str(path), bytes=before[0], sha256=digest_file(path), transfer_lists={})
    with zipfile.ZipFile(path) as z:
        names = z.namelist()
        need(len(names) == len(set(names)), "ROM ZIP contains duplicate entry names")
        bad = z.testzip()
        need(bad is None, "ROM ZIP CRC failure: " + str(bad))
        info.update(crc_ok=True, entries=len(names))
        for partition in ("system", "vendor"):
            name = partition + ".transfer.list"
            need(name in names, "ROM ZIP missing " + name)
            need(z.getinfo(name).file_size <= 16 * MIB, "Transfer list too large")
            tinfo = transfer_validate(z.read(name), partition)
            plain, brotli = partition + ".new.dat", partition + ".new.dat.br"
            need(plain in names or brotli in names, "ROM ZIP missing partition new.dat(.br)")
            if plain in names:
                need(z.getinfo(plain).file_size == tinfo["new_data_bytes"], "new.dat size does not match new block ranges")
            tinfo["new_data_entry"] = plain if plain in names else brotli
            info["transfer_lists"][partition] = tinfo
        for name in ("boot", "recovery"):
            member = name + ".img"
            if member in names:
                need(z.getinfo(member).file_size <= LIMITS[name], "ZIP boot/recovery exceeds partition")
                h = hashlib.sha256()
                with z.open(member) as stream:
                    for data in iter(lambda: stream.read(MIB), b""):
                        h.update(data)
                expected = image_results.get(name, {}).get("sha256")
                need(expected is None or h.hexdigest() == expected, "ZIP image differs from validated standalone " + name)
                info[member + "_sha256"] = h.hexdigest()
    need(file_state(path) == before, "ROM ZIP changed during validation")
    return info


def write_reports(report, outputs):
    outputs.mkdir(parents=True, exist_ok=True)
    (outputs / "image-validation.json").write_text(json.dumps(report, indent=2) + "\n")
    sums = ["{}  {}".format(d["sha256"], d["path"]) for d in report["images"].values() if d.get("sha256")]
    if report.get("rom_zip", {}).get("sha256"):
        sums.append("{}  {}".format(report["rom_zip"]["sha256"], report["rom_zip"]["path"]))
    (outputs / "image-validation-SHA256SUMS").write_text("\n".join(sums) + "\n")
    lines = ["# Walidacja obrazów ROM", "", "Wynik: **{}**. UTC: {}.".format(report["status"], report["generated_at_utc"]), "",
             "Kontrola czytała gotowe pliki. Rozwinięte kopie sparse i logi fsck są w `work/image-validation`. Nie używała ADB, flashowania, partycjonowania ani montowania. `e2fsck -f -n` działa bez napraw i zapisów do obrazów.", "",
             "| Obraz | Rozmiar pliku | Rozmiar rozwinięty | Limit | Wynik |", "|---|---:|---:|---:|---|"]
    for name, data in report["images"].items():
        lines.append("| {} | {} | {} | {} | {} |".format(name, data.get("bytes", "—"), data.get("expanded_bytes", data.get("bytes", "—")), LIMITS[name], data["status"]))
    lines += ["", "Vendor: limit obrazu 260 046 848 B; odczytany wcześniej rozmiar partycji telefonu 272 629 760 B. Rozmiar sparse pliku nie jest rozmiarem wymaganym na partycji.", ""]
    if report.get("rom_zip"):
        z = report["rom_zip"]
        lines += ["ZIP: `{}`, CRC: {}, SHA256: `{}`.".format(z.get("path"), z.get("crc_ok", False), z.get("sha256", "—")), ""]
    if report["errors"]:
        lines += ["Błędy:", ""] + ["- " + e for e in report["errors"]] + [""]
    lines += ["Pełne sumy SHA256, nagłówki boot, ramdisk, DTB, zakresy transfer list i ścieżki logów: [image-validation.json](image-validation.json).", "", "Ten wynik dotyczy integralności, struktury i rozmiarów plików. Uruchamianie i działanie sprzętu wymagają osobnych testów właściciela; niczego nie instalowano na telefonie.", ""]
    (outputs / "image-validation.md").write_text("\n".join(lines))


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--product", type=Path, default=PROJECT / "work/android/out/target/product/talkman")
    p.add_argument("--work", type=Path, default=PROJECT / "work/image-validation")
    p.add_argument("--outputs", type=Path, default=PROJECT / "outputs")
    p.add_argument("--images", nargs="+", choices=tuple(LIMITS), default=list(LIMITS))
    p.add_argument("--rom-zip", type=Path)
    p.add_argument("--skip-zip", action="store_true", help="Partial validation only; never reported as complete PASS")
    p.add_argument("--reserve-gib", type=int, default=45)
    args = p.parse_args()
    need(args.reserve_gib >= 45, "Minimum reserve is 45 GiB")
    product, work = args.product.resolve(), args.work.resolve()
    need(work != product and product not in work.parents, "Validation output must be outside build product directory")
    work.mkdir(parents=True, exist_ok=True)
    report = dict(generated_at_utc=datetime.now(timezone.utc).isoformat(timespec="seconds"),
                  status="RUNNING", images={}, errors=[], reserve_gib=args.reserve_gib,
                  complete=False, phone_operations=False)
    minimum = args.reserve_gib * 1024 ** 3
    for name in args.images:
        path = product / (name + ".img")
        data = dict(path=str(path), status="FAIL")
        report["images"][name] = data
        try:
            reserve(work, minimum)
            need(path.is_file() and not path.is_symlink(), "Image missing or symbolic link: " + str(path))
            before = file_state(path)
            data.update(bytes=before[0], sha256=digest_file(path), partition_limit_bytes=LIMITS[name])
            if name in ("system", "vendor"):
                data.update(ext4_validate(path, name, work, minimum))
            else:
                need(0 < before[0] <= LIMITS[name], "Boot/recovery file exceeds partition limit")
                data.update(boot_validate(path))
            need(file_state(path) == before, "Image changed during validation: " + name)
            data["status"] = "PASS"
        except Exception as exc:
            data["error"] = str(exc)
            report["errors"].append(name + ": " + str(exc))
    if not args.skip_zip:
        try:
            if args.rom_zip:
                zpath = args.rom_zip.resolve()
            else:
                candidates = list(product.glob("lineage-18.1-*-talkman.zip"))
                need(len(candidates) == 1, "Specify --rom-zip: expected exactly one finished ROM ZIP, found " + str(len(candidates)))
                zpath = candidates[0]
            report["rom_zip"] = zip_validate(zpath, report["images"])
        except Exception as exc:
            report["errors"].append("ROM ZIP: " + str(exc))
    try:
        reserve(work, minimum)
    except InvalidImage as exc:
        report["errors"].append("Disk reserve: " + str(exc))
    report["complete"] = not args.skip_zip and set(args.images) == set(LIMITS) and not report["errors"]
    report["status"] = "FAIL" if report["errors"] else ("PASS" if report["complete"] else "PARTIAL_PASS")
    report["free_bytes_after"] = shutil.disk_usage(work).free
    write_reports(report, args.outputs.resolve())
    print(report["status"] + ": " + str(args.outputs.resolve() / "image-validation.md"))
    for error in report["errors"]:
        print(error, file=sys.stderr)
    return 1 if report["errors"] else 0


if __name__ == "__main__":
    sys.exit(main())
