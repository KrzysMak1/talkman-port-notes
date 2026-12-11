#!/usr/bin/env python3
"""Make a guarded, whole-file-signed Lumia 950 TWRP copy of a block OTA."""

import argparse
import copy
from datetime import datetime, timezone
from errno import EXDEV
import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys
import zipfile

sys.dont_write_bytecode = True
from prepare_twrp_zip import GUARD, ORIGINAL_FIRST, SCRIPT, member_sha, sha

WORKSPACE = Path(__file__).resolve().parents[1]
ANDROID = WORKSPACE / 'android'
if not (ANDROID / 'build/make/target/product/security/testkey.x509.pem').is_file():
    ANDROID = WORKSPACE / 'android-19'  # 18.1 tree archived 27.11; same AOSP test key and host tools
ANDROID_19 = WORKSPACE / 'android-19'
BUILD_HOST = [str(WORKSPACE / 'build-host/run-ubuntu'), '--workdir', str(WORKSPACE)]
METADATA = 'META-INF/com/android/metadata'
METADATA_PROTO = METADATA + '.pb'
AUDITOR = WORKSPACE / 'ota-audit/audit_final_ota.py'
CHUNK_SIZE = 4 * 1024 * 1024


def require(condition, message):
    if not condition:
        raise ValueError(message)


def write_new(path, contents):
    with path.open('xb') as stream:
        stream.write(contents)


def require_absent(paths):
    for path in paths:
        if os.path.lexists(path):
            raise FileExistsError(f'Output already exists: {path}')


def write_unsigned(source, path, script):
    with zipfile.ZipFile(path, 'x', allowZip64=True) as target:
        for entry in source.infolist():
            info = copy.copy(entry)
            info.extra = b''
            if entry.filename == SCRIPT:
                target.writestr(info, script)
            else:
                with source.open(entry) as src, target.open(info, 'w') as dst:
                    shutil.copyfileobj(src, dst, CHUNK_SIZE)


def sign(unsigned, signed, log):
    host = ANDROID / 'out/host/linux-x86'
    if not (host / 'framework/signapk.jar').is_file():
        host = ANDROID_19 / 'out/host/linux-x86'
    keys = ANDROID / 'build/make/target/product/security'
    if not (keys / 'testkey.x509.pem').is_file():  # 18.1 tree archived 27.11; same AOSP test key
        keys = ANDROID_19 / 'build/make/target/product/security'
    command = BUILD_HOST + [
        'java', '-Xmx1024m', '-Djava.library.path=' + str(host / 'lib64'),
        '-jar', str(host / 'framework/signapk.jar'), '-w',
        str(keys / 'testkey.x509.pem'), str(keys / 'testkey.pk8'),
        str(unsigned), str(signed),
    ]
    with log.open('xb') as stream:
        result = subprocess.run(command, stdout=stream, stderr=subprocess.STDOUT)
    require(result.returncode == 0, f'SignApk failed ({result.returncode}). See {log}')


def proto_property_files(contents):
    # Use the Android 19 schema and the build host's protobuf runtime.
    read_proto = """
import json
import sys
sys.path.insert(0, sys.argv[1])
from ota_metadata_pb2 import OtaMetadata
metadata = OtaMetadata()
metadata.ParseFromString(sys.stdin.buffer.read())
if metadata.type != OtaMetadata.BLOCK:
    raise ValueError('Expected BLOCK OTA protobuf metadata')
print(json.dumps(dict(metadata.property_files)))
"""
    command = BUILD_HOST + [
        'python3', '-B', '-c', read_proto,
        str(ANDROID_19 / 'build/make/tools/releasetools'),
    ]
    result = subprocess.run(command, input=contents, capture_output=True)
    require(result.returncode == 0, result.stderr.decode(errors='replace').strip())
    return json.loads(result.stdout)


def validate_metadata(archive, signed_path):
    metadata = dict(line.split('=', 1) for line in
                    archive.read(METADATA).decode().splitlines())
    require(metadata.get('ota-type') == 'BLOCK', 'Expected a BLOCK OTA')
    property_files = {key: value for key, value in metadata.items()
                      if key.endswith('-property-files')}
    require('ota-property-files' in property_files, 'Missing ota-property-files')
    if METADATA_PROTO in archive.namelist():
        require(proto_property_files(archive.read(METADATA_PROTO)) == property_files,
                'Text and protobuf property-files records differ')

    # Releasetools advertises raw byte ranges for stored ZIP members. Read the
    # local extra-field length because it can differ from the central directory.
    members_by_basename = {}
    for entry in archive.infolist():
        members_by_basename.setdefault(Path(entry.filename).name, []).append(entry)
    ranges = {}
    with signed_path.open('rb') as stream:
        for key, value in property_files.items():
            for token in value.strip().split(','):
                basename, offset, size = token.split(':')
                entries = members_by_basename.get(basename, [])
                require(len(entries) == 1, f'{key} has an ambiguous or missing member: {basename}')
                entry = entries[0]
                require(entry.compress_type == zipfile.ZIP_STORED,
                        f'{key} references a compressed member: {entry.filename}')
                stream.seek(entry.header_offset)
                header = stream.read(30)
                require(header.startswith(b'PK\x03\x04'), f'Invalid local header: {entry.filename}')
                name_size, extra_size = struct.unpack_from('<HH', header, 26)
                actual_offset = entry.header_offset + 30 + name_size + extra_size
                require((int(offset), int(size)) == (actual_offset, entry.file_size),
                        f'Signing invalidated {key} range for {entry.filename}')
                ranges[entry.filename] = dict(offset=actual_offset, size=entry.file_size)
    require(METADATA in ranges, 'Missing text metadata range')
    if METADATA_PROTO in archive.namelist():
        require(METADATA_PROTO in ranges, 'Missing protobuf metadata range')
    return ranges


def audit_signature(signed, audit_dir):
    spec = importlib.util.spec_from_file_location('readonly_ota_signature_auditor', AUDITOR)
    auditor = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(auditor)
    auditor.ROM, auditor.W = signed, audit_dir
    return auditor.signature_audit()


def publish_zip(staged, destination):
    try:
        destination.hardlink_to(staged)
    except OSError as error:
        if error.errno != EXDEV:
            raise
        with staged.open('rb') as src, destination.open('xb') as dst:
            shutil.copyfileobj(src, dst, CHUNK_SIZE)


def prepare(original, output_dir, work_dir, expected_sha):
    require(__debug__, 'Run without Python optimization so the signature audit checks are active')
    require(sha(original) == expected_sha, 'Input SHA-256 mismatch')
    base = original.stem + '-lumia-twrp'
    signed = output_dir / (base + '.zip')
    unsigned = work_dir / (base + '-unsigned.zip')
    original_script = work_dir / 'updater-script.original'
    guarded_script = work_dir / 'updater-script.twrp'
    guard_only = work_dir / 'guard-only.edify'
    log = work_dir / 'signapk.log'
    audit_dir = work_dir / 'signature-audit'
    checksums = output_dir / 'TWRP-SHA256SUMS'
    validation = output_dir / 'twrp-compatibility-validation.json'
    require_absent([signed, unsigned, original_script, guarded_script, guard_only,
                    log, audit_dir, checksums, validation])

    with zipfile.ZipFile(original) as source:
        names = source.namelist()
        require(len(names) == len(set(names)), 'Input ZIP has duplicate members')
        old_script = source.read(SCRIPT)
        first_line = ORIGINAL_FIRST.encode()
        guard = GUARD.encode()
        require(old_script.startswith(first_line), 'Unexpected first updater-script line')
        new_script = guard + old_script[len(first_line):]

        # A private staging directory also keeps the auditor's fixed filenames
        # away from any prior work. Keep all intermediates for inspection.
        audit_dir.mkdir(parents=True)
        staged = audit_dir / signed.name
        write_new(original_script, old_script)
        write_new(guarded_script, new_script)
        write_new(guard_only, guard)
        write_unsigned(source, unsigned, new_script)
        sign(unsigned, staged, log)

        comparisons = []
        with zipfile.ZipFile(staged) as result:
            require(sorted(result.namelist()) == sorted(names), 'Signed ZIP member list changed')
            require(result.read(SCRIPT) == new_script, 'Signed updater-script differs from guard-only edit')
            # Reading all members to hash them also checks ZIP CRCs.
            for name in names:
                before, after = member_sha(source, name), member_sha(result, name)
                if name != SCRIPT:
                    require(before == after, f'Signed member contents changed: {name}')
                comparisons.append(dict(name=name, original_sha256=before,
                                        compatible_sha256=after, unchanged=(before == after)))
            ranges = validate_metadata(result, staged)

    signature = audit_signature(staged, audit_dir)
    require(sha(original) == expected_sha, 'Input changed during preparation')
    digest = sha(staged)
    report = dict(
        status='PASS',
        generated_at_utc=datetime.now(timezone.utc).isoformat(),
        scope='Local compatibility package and cryptographic validation only; no phone access',
        original=dict(path=str(original), sha256=expected_sha),
        compatible=dict(path=str(signed), bytes=staged.stat().st_size, sha256=digest),
        guard=GUARD,
        member_count=len(names),
        other_members_byte_identical=len(names) - 1,
        metadata_offset=ranges[METADATA]['offset'],
        property_file_ranges=ranges,
        member_comparison=comparisons,
        wholefile_signature=signature,
        physical_sizes_512_byte_sectors=dict(mmcblk0p53=6291456, mmcblk0p52=532480, mmcblk0p37=69632),
    )
    output_dir.mkdir(parents=True, exist_ok=True)
    publish_zip(staged, signed)
    write_new(checksums, f'{digest}  {signed.name}\n'.encode())
    write_new(validation, (json.dumps(report, indent=2) + '\n').encode())
    print(json.dumps(report['compatible'], indent=2))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--input', type=Path, required=True)
    parser.add_argument('--output-dir', type=Path, required=True)
    parser.add_argument('--work-dir', type=Path, required=True,
                        help='Directory accessible to the Ubuntu build host')
    parser.add_argument('--expected-sha256', required=True)
    args = parser.parse_args()
    if not re.fullmatch(r'[0-9a-fA-F]{64}', args.expected_sha256):
        parser.error('--expected-sha256 must be a 64-digit hexadecimal digest')
    try:
        prepare(args.input.resolve(), args.output_dir.resolve(), args.work_dir.resolve(),
                args.expected_sha256.lower())
    except (AssertionError, KeyError, OSError, ValueError, zipfile.BadZipFile) as error:
        parser.exit(1, f'{parser.prog}: {error}\n')


if __name__ == '__main__':
    main()
