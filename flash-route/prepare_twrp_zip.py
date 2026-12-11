#!/usr/bin/env python3
"""Make a guarded, signed compatibility copy for the existing Lumia TWRP port.

No phone access. No change to the original ROM or Android source tree.
"""
from pathlib import Path
from datetime import datetime, timezone
import copy
import hashlib
import importlib.util
import json
import re
import struct
import subprocess
import zipfile
import argparse

P = Path(__file__).resolve().parents[2]
W = P / 'work/flash-route'
O = P / 'outputs/flash'
ORIGINAL = P / 'outputs/rom/lineage-18.1-20261025-UNOFFICIAL-talkman.zip'
UNSIGNED = W / 'lineage-18.1-20261025-UNOFFICIAL-talkman-lumia-twrp-unsigned.zip'
SIGNED = O / 'lineage-18.1-20261025-UNOFFICIAL-talkman-lumia-twrp.zip'
SCRIPT = 'META-INF/com/google/android/updater-script'
EXPECTED_ORIGINAL_SHA = '4d586f060018d556c401e432b6cdd97d7ca942d8c630ec1b7794e0d38c276e11'
ORIGINAL_FIRST = 'assert(getprop("ro.product.device") == "talkman" || getprop("ro.build.product") == "talkman" || abort("E3004: This package is for device: talkman; this device is " + getprop("ro.product.device") + "."););\n'
GUARD = '''assert(getprop("ro.product.device") == "talkman" || getprop("ro.build.product") == "talkman" || (getprop("ro.product.device") == "bullhead" && getprop("ro.build.product") == "bullhead" && getprop("ro.product.model") == "Lumia 950") || abort("E3004: This package requires talkman or the Lumia 950 bullhead recovery port."););
assert(read_file("/sys/class/block/mmcblk0p53/size") == "6291456\\n" && read_file("/sys/class/block/mmcblk0p52/size") == "532480\\n" && read_file("/sys/class/block/mmcblk0p37/size") == "69632\\n" || abort("E3005: Unexpected Lumia 950 partition sizes; refusing all writes."););
'''


def sha(p):
    h = hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda: f.read(4 * 1024 * 1024), b''):
            h.update(b)
    return h.hexdigest()


def member_sha(z, name):
    h = hashlib.sha256()
    with z.open(name) as f:
        for b in iter(lambda: f.read(4 * 1024 * 1024), b''):
            h.update(b)
    return h.hexdigest()


def main():
    global W, O, ORIGINAL, UNSIGNED, SIGNED, EXPECTED_ORIGINAL_SHA
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--input', type=Path)
    parser.add_argument('--output-dir', type=Path)
    parser.add_argument('--work-dir', type=Path)
    parser.add_argument('--expected-sha256')
    args = parser.parse_args()
    if any((args.input, args.output_dir, args.work_dir, args.expected_sha256)):
        assert all((args.input, args.output_dir, args.work_dir, args.expected_sha256))
        ORIGINAL = args.input.resolve()
        O, W = args.output_dir.resolve(), args.work_dir.resolve()
        EXPECTED_ORIGINAL_SHA = args.expected_sha256
        SIGNED = O / (ORIGINAL.stem + '-lumia-twrp.zip')
        UNSIGNED = W / (ORIGINAL.stem + '-lumia-twrp-unsigned.zip')
    W.mkdir(parents=True, exist_ok=True)
    O.mkdir(parents=True, exist_ok=True)
    assert sha(ORIGINAL) == EXPECTED_ORIGINAL_SHA
    assert not SIGNED.exists(), 'Preserve any previous signed copy; inspect before rebuilding'
    with zipfile.ZipFile(ORIGINAL) as source:
        names = source.namelist()
        assert len(names) == len(set(names)) == 13
        old = source.read(SCRIPT).decode()
        assert old.startswith(ORIGINAL_FIRST)
        new = GUARD + old[len(ORIGINAL_FIRST):]
        assert new[len(GUARD):] == old[len(ORIGINAL_FIRST):]
        (W / 'updater-script.original').write_text(old)
        (W / 'updater-script.twrp').write_text(new)
        (W / 'guard-only.edify').write_text(GUARD)
        with zipfile.ZipFile(UNSIGNED, 'w', allowZip64=True) as target:
            for entry in source.infolist():
                info = copy.copy(entry)
                info.extra = b''
                info.flag_bits &= ~0x08
                if entry.filename == SCRIPT:
                    target.writestr(info, new.encode())
                else:
                    with source.open(entry) as src, target.open(info, 'w') as dst:
                        for block in iter(lambda: src.read(4 * 1024 * 1024), b''):
                            dst.write(block)
    android = P / 'work/android'
    args = [str(P / 'work/build-host/run-ubuntu'), '--workdir', str(P),
            'java', '-Xmx1024m', '-Djava.library.path=' + str(android / 'out/host/linux-x86/lib64'),
            '-jar', str(android / 'out/host/linux-x86/framework/signapk.jar'), '-w',
            str(android / 'build/make/target/product/security/testkey.x509.pem'),
            str(android / 'build/make/target/product/security/testkey.pk8'), str(UNSIGNED), str(SIGNED)]
    result = subprocess.run(args, capture_output=True, text=True)
    (W / 'signapk.log').write_text(result.stdout + result.stderr)
    assert result.returncode == 0, result.stderr
    comparisons = []
    with zipfile.ZipFile(ORIGINAL) as original, zipfile.ZipFile(SIGNED) as signed:
        assert set(original.namelist()) == set(signed.namelist())
        assert len(signed.namelist()) == len(set(signed.namelist())) == 13
        assert signed.testzip() is None
        assert signed.read(SCRIPT).decode() == new
        for name in original.namelist():
            a, b = member_sha(original, name), member_sha(signed, name)
            if name != SCRIPT:
                assert a == b, name
            else:
                assert a != b
            comparisons.append(dict(name=name, original_sha256=a, compatible_sha256=b,
                                    unchanged=(a == b)))
        # SignApk must preserve the immutable metadata offset advertised in metadata.
        meta = signed.read('META-INF/com/android/metadata').decode()
        info = signed.getinfo('META-INF/com/android/metadata')
        with SIGNED.open('rb') as f:
            f.seek(info.header_offset)
            hdr = f.read(30)
        filename_size, extra_size = struct.unpack_from('<HH', hdr, 26)
        metadata_offset = info.header_offset + 30 + filename_size + extra_size
        assert f'metadata:{metadata_offset}:{info.file_size}' in meta

    # Reuse the previously reviewed detached whole-file verifier, with new paths.
    spec = importlib.util.spec_from_file_location('readonly_ota_signature_auditor', W.parent / 'ota-audit/audit_final_ota.py')
    auditor = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(auditor)
    auditor.ROM, auditor.W = SIGNED, W
    signature = auditor.signature_audit()
    assert sha(ORIGINAL) == EXPECTED_ORIGINAL_SHA, 'Original changed'
    digest = sha(SIGNED)
    (O / 'TWRP-SHA256SUMS').write_text(f'{digest}  {SIGNED.name}\n')
    report = dict(status='PASS', generated_at_utc=datetime.now(timezone.utc).isoformat(),
                  scope='Local compatibility package and cryptographic validation only; no phone access',
                  original=dict(path=str(ORIGINAL), sha256=EXPECTED_ORIGINAL_SHA),
                  compatible=dict(path=str(SIGNED), bytes=SIGNED.stat().st_size, sha256=digest),
                  guard=new[:len(GUARD)], other_12_members_byte_identical=True,
                  metadata_offset=metadata_offset, member_comparison=comparisons,
                  wholefile_signature=signature,
                  edify_source_evidence=dict(read_file='bootable/recovery/updater/install.cpp:1075-1096 returns STRING',
                                             registration='bootable/recovery/updater/install.cpp:1331',
                                             newline_escape='bootable/recovery/edify/lexer.ll:63'),
                  physical_sizes_512_byte_sectors=dict(mmcblk0p53=6291456, mmcblk0p52=532480, mmcblk0p37=69632))
    (O / 'twrp-compatibility-validation.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps(report['compatible'], indent=2))


if __name__ == '__main__':
    main()
