#!/usr/bin/env python3
"""Offline comparison of root-captured gzip partition readbacks with this OTA.

Does not access ADB, fastboot, USB, or block devices. Accepts regular host files
only. An OTA erase range is deliberately not compared with sparse-image zeroes.
The extra 12 MiB of the physical vendor partition is also deliberately ignored.
"""
import argparse
from datetime import datetime, timezone
import gzip
import hashlib
import importlib.util
import json
from pathlib import Path
import struct
import sys
import zipfile

PROJECT = Path(__file__).resolve().parent.parent
BLOCK = 4096
CHUNK = 1024 * 1024
PHYSICAL = {'system': 3221225472, 'vendor': 272629760, 'boot': 35651584}


class Invalid(Exception):
    pass


def need(ok, message):
    if not ok:
        raise Invalid(message)


def file_state(path):
    need(path.is_file() and not path.is_symlink(), 'Expected regular host file: ' + str(path))
    s = path.stat()
    return s.st_dev, s.st_ino, s.st_size, s.st_mtime_ns


def sha_file(path):
    h = hashlib.sha256()
    with path.open('rb') as f:
        for chunk in iter(lambda: f.read(CHUNK), b''):
            h.update(chunk)
    return h.hexdigest()


def exact(stream, size):
    data = stream.read(size)
    need(len(data) == size, 'Readback or reference is truncated')
    return data


def compare_partition(capture, raw, intervals, physical_bytes, expected_new_sha):
    """Return evidence, including mismatches; consume gzip to EOF to check CRC."""
    capture_before, raw_before = file_state(capture), file_state(raw)
    logical_bytes = raw.stat().st_size
    need(logical_bytes <= physical_bytes, 'Logical image exceeds physical partition')
    result = dict(capture=str(capture), reference=str(raw), logical_bytes=logical_bytes,
                  physical_bytes=physical_bytes, checked_bytes=0, ignored_erase_bytes=0,
                  mismatch_blocks=0, mismatch_ranges=[], mismatch_samples_truncated=False)
    expected_new, actual_new = hashlib.sha256(), hashlib.sha256()
    expected_checked, actual_checked = hashlib.sha256(), hashlib.sha256()
    position = 0
    with gzip.open(capture, 'rb') as stream, raw.open('rb') as reference:
        for start, stop, op in sorted(intervals):
            start_byte, stop_byte = start * BLOCK, stop * BLOCK
            need(start_byte == position and stop_byte <= logical_bytes,
                 'Transfer ranges must cover each logical image block exactly once')
            if op != 'erase':
                frame = op.encode('ascii') + struct.pack('<QQ', start_byte, stop_byte)
                expected_checked.update(frame)
                actual_checked.update(frame)
                reference.seek(start_byte)
            while position < stop_byte:
                length = min(CHUNK, stop_byte - position)
                actual = exact(stream, length)
                if op == 'erase':
                    result['ignored_erase_bytes'] += length
                else:
                    expected = exact(reference, length)
                    if op == 'zero':
                        need(not any(expected), 'Non-zero reference bytes in OTA zero range')
                    elif op == 'new':
                        expected_new.update(expected)
                        actual_new.update(actual)
                    else:
                        raise Invalid('Unsupported OTA operation: ' + op)
                    expected_checked.update(expected)
                    actual_checked.update(actual)
                    result['checked_bytes'] += length
                    if actual != expected:
                        for offset in range(0, length, BLOCK):
                            if actual[offset:offset + BLOCK] == expected[offset:offset + BLOCK]:
                                continue
                            block = (position + offset) // BLOCK
                            result['mismatch_blocks'] += 1
                            ranges = result['mismatch_ranges']
                            if ranges and ranges[-1]['end_block_exclusive'] == block and ranges[-1]['operation'] == op:
                                ranges[-1]['end_block_exclusive'] += 1
                            elif len(ranges) < 128:
                                ranges.append(dict(start_block=block, end_block_exclusive=block + 1, operation=op))
                            else:
                                result['mismatch_samples_truncated'] = True
                position += length
        need(position == logical_bytes, 'Transfer ranges do not reach logical image end')
        tail = 0
        for chunk in iter(lambda: stream.read(CHUNK), b''):
            tail += len(chunk)
            need(logical_bytes + tail <= physical_bytes, 'Readback exceeds physical partition size')
    result.update(decompressed_bytes=logical_bytes + tail, ignored_physical_tail_bytes=tail,
                  gzip_crc_ok=True, expected_new_ranges_sha256=expected_new.hexdigest(),
                  actual_new_ranges_sha256=actual_new.hexdigest(),
                  expected_checked_ranges_framed_sha256=expected_checked.hexdigest(),
                  actual_checked_ranges_framed_sha256=actual_checked.hexdigest())
    need(logical_bytes + tail in (logical_bytes, physical_bytes),
         'Readback must contain exactly logical image size or full physical partition')
    need(expected_new.hexdigest() == expected_new_sha, 'Reference new ranges differ from previously verified OTA payload')
    result['capture_sha256'] = sha_file(capture)
    need(file_state(capture) == capture_before and file_state(raw) == raw_before,
         'A readback/reference changed during verification')
    result['status'] = 'PASS' if result['mismatch_blocks'] == 0 else 'FAIL'
    return result


def compare_boot(capture, reference, expected_sha):
    before, ref_before = file_state(capture), file_state(reference)
    count = reference.stat().st_size
    need(sha_file(reference) == expected_sha, 'Boot reference changed from validated OTA')
    actual = hashlib.sha256()
    with gzip.open(capture, 'rb') as stream:
        left = count
        while left:
            chunk = exact(stream, min(CHUNK, left))
            actual.update(chunk)
            left -= len(chunk)
        tail = 0
        for chunk in iter(lambda: stream.read(CHUNK), b''):
            tail += len(chunk)
            need(count + tail <= PHYSICAL['boot'], 'Boot readback exceeds physical partition')
    need(count + tail in (count, PHYSICAL['boot']), 'Unexpected boot readback length')
    result = dict(status='PASS' if actual.hexdigest() == expected_sha else 'FAIL',
                  capture=str(capture), reference=str(reference), checked_prefix_bytes=count,
                  expected_sha256=expected_sha, actual_prefix_sha256=actual.hexdigest(),
                  ignored_partition_tail_bytes=tail, decompressed_bytes=count + tail,
                  gzip_crc_ok=True, capture_sha256=sha_file(capture))
    need(file_state(capture) == before and file_state(reference) == ref_before,
         'Boot readback/reference changed during verification')
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('boot', 'system', 'vendor'):
        parser.add_argument('--' + name + '-gz', type=Path)
    parser.add_argument('--report', type=Path, default=PROJECT / 'work/flash-readback-validation.json')
    args = parser.parse_args()
    need(any(getattr(args, n + '_gz') for n in ('boot', 'system', 'vendor')), 'Supply at least one captured gzip file')
    report = dict(status='FAIL', generated_at_utc=datetime.now(timezone.utc).isoformat(),
                  phone_operations=False, source_mutations=False, partitions={}, errors=[],
                  limitations=['Only supplied host readbacks are assessed; capture provenance is supplied by the operator.',
                               'OTA erase ranges and bytes beyond each written image are deliberately not compared.',
                               'This verifies written bytes before first boot, not hardware operation or preserved user data.'])
    try:
        proof_path = PROJECT / 'outputs/final-firmware-validation.json'
        proof_before = file_state(proof_path)
        proof = json.loads(proof_path.read_text())
        need(proof['status'] == 'PASS' and proof['ota_data']['status'] == 'PASS', 'Final OTA validation is not PASS')
        ota = Path(proof['ota_data']['path'])
        ota_before = file_state(ota)
        need(sha_file(ota) == proof['ota_data']['sha256'], 'OTA ZIP differs from previously validated build')
        report.update(ota_zip=str(ota), ota_sha256=proof['ota_data']['sha256'],
                      reference_validation=str(proof_path), reference_validation_sha256=sha_file(proof_path))
        spec = importlib.util.spec_from_file_location('talkman_final_validator', PROJECT / 'work/verify_final_firmware.py')
        validator = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(validator)
        with zipfile.ZipFile(ota) as z:
            for name in ('system', 'vendor'):
                capture = getattr(args, name + '_gz')
                if capture is None:
                    continue
                raw = PROJECT / ('work/final-firmware-validation/' + name + '.raw.img')
                maximum = raw.stat().st_size // BLOCK
                transfer_data = z.read(name + '.transfer.list')
                parsed = validator.parse_full_transfer(transfer_data, maximum)
                intervals = [(start, stop, op) for op, ranges in parsed['commands'] for start, stop in ranges]
                expected = proof['ota_data']['partitions'][name]
                need(raw.stat().st_size == expected['raw_image_bytes'], 'Reference size differs from verified OTA')
                value = compare_partition(capture, raw, intervals, PHYSICAL[name], expected['image_new_ranges_sha256'])
                value.update(transfer_list_sha256=hashlib.sha256(transfer_data).hexdigest(),
                             transfer_block_counts=parsed['block_counts'])
                report['partitions'][name] = value
        if args.boot_gz is not None:
            report['partitions']['boot'] = compare_boot(args.boot_gz, PROJECT / 'outputs/rom/boot.img', proof['ota_data']['boot.img_sha256'])
        need(file_state(ota) == ota_before and file_state(proof_path) == proof_before,
             'OTA or its validation record changed during verification')
        if all(v['status'] == 'PASS' for v in report['partitions'].values()):
            report['status'] = 'PASS' if len(report['partitions']) == 3 else 'PARTIAL_PASS'
    except Exception as exc:
        report['errors'].append(type(exc).__name__ + ': ' + str(exc))
    args.report.parent.mkdir(parents=True, exist_ok=True)
    args.report.write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps(dict(status=report['status'], report=str(args.report),
                         partitions={n: v['status'] for n, v in report['partitions'].items()},
                         errors=report['errors'])))
    return 0 if report['status'] in ('PASS', 'PARTIAL_PASS') else 1


if __name__ == '__main__':
    try:
        sys.exit(main())
    except Invalid as exc:
        sys.exit(str(exc))
