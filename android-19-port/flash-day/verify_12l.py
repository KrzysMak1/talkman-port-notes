#!/usr/bin/env python3
"""Host-only check that the phone's system, vendor and boot hold exactly what the 12L v6 package writes.

  python3 verify_12l.py reference          # once: rebuild system/vendor raw images from the package
  python3 verify_12l.py verify --readback DIR   # DIR from: backup_12l.py backup --parts boot,system,vendor

`reference` reads the original (signed) 12L v6 package: brotli-decodes system/vendor new.dat and
places the blocks by the transfer list into sparse raw files under ROM-12L-v25/reference/, with
their SHA-256 in reference.json. `verify` compares the readbacks block by block with them using the
25.10 comparison code (work/verify_flashed_rom.py: OTA erase ranges are ignored, zero ranges must
be zero, new ranges must match) and checks boot.img as a prefix. No adb, no phone access.
"""
import argparse
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess
import sys
import zipfile

WORK = Path(__file__).resolve().parents[2]
ROM = WORK / 'rom-current-20261124/ROM-12L-v27'
OTA = ROM / 'lineage-19.1-20261210-UNOFFICIAL-talkman.zip'
OTA_SHA = '7407808723d70e575309ef8b12f48ef6f5a8d6a11a361e33398167e8a78d4947'
REF = ROM / 'reference'
BLOCK = 4096


def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


rom = load('verify_flashed_rom', WORK / 'verify_flashed_rom.py')
fw = load('verify_final_firmware', WORK / 'verify_final_firmware.py')


def transfer(z, name):
    data = z.read(name + '.transfer.list')
    lines = data.decode('ascii').splitlines()
    maximum = 0
    for line in lines[4:]:
        if line.strip():
            nums = [int(x) for x in line.split()[1].split(',')[1:]]
            maximum = max([maximum] + nums[1::2])
    parsed = fw.parse_full_transfer(data, maximum)
    return parsed, maximum, hashlib.sha256(data).hexdigest()


def reference():
    if rom.sha_file(OTA) != OTA_SHA:
        sys.exit('package SHA-256 differs from ROM-12L-v25/SHA256SUMS')
    REF.mkdir(exist_ok=True)
    out = dict(ota=str(OTA), ota_sha256=OTA_SHA, partitions={})
    with zipfile.ZipFile(OTA) as z:
        boot = z.read('boot.img')
        (REF / 'boot.img').write_bytes(boot)
        out['boot_sha256'] = hashlib.sha256(boot).hexdigest()
        for name in ('system', 'vendor'):
            parsed, maximum, tl_sha = transfer(z, name)
            raw_path = REF / (name + '.raw.img')
            dec = subprocess.Popen(['brotli', '-d', '-c'], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
            src = z.open(name + '.new.dat.br')

            import threading
            def feed():
                for chunk in iter(lambda: src.read(1 << 20), b''):
                    dec.stdin.write(chunk)
                dec.stdin.close()
            t = threading.Thread(target=feed)
            t.start()
            new_sha = hashlib.sha256()
            with raw_path.open('wb') as raw:
                raw.truncate(maximum * BLOCK)
                for op, ranges in parsed['commands']:
                    if op != 'new':
                        continue
                    for start, stop in ranges:
                        raw.seek(start * BLOCK)
                        left = (stop - start) * BLOCK
                        while left:
                            chunk = dec.stdout.read(min(left, 8 << 20))
                            if not chunk:
                                sys.exit(name + ': new.dat ended early')
                            raw.write(chunk)
                            left -= len(chunk)
                if dec.stdout.read(1):
                    sys.exit(name + ': new.dat longer than the transfer list')
            t.join()
            if dec.wait():
                sys.exit(name + ': brotli failed')
            # same hash compare_partition computes over the reference new ranges
            with raw_path.open('rb') as raw:
                for start, stop, op in sorted((s, e, o) for o, rs in parsed['commands'] for s, e in rs):
                    if op == 'new':
                        raw.seek(start * BLOCK)
                        left = (stop - start) * BLOCK
                        while left:
                            c = raw.read(min(left, 8 << 20))
                            new_sha.update(c)
                            left -= len(c)
            out['partitions'][name] = dict(raw=raw_path.name, raw_bytes=maximum * BLOCK,
                                           raw_sha256=rom.sha_file(raw_path),
                                           new_ranges_sha256=new_sha.hexdigest(),
                                           transfer_list_sha256=tl_sha,
                                           block_counts=parsed['block_counts'])
            print(name, out['partitions'][name]['block_counts'], flush=True)
    (REF / 'reference.json').write_text(json.dumps(out, indent=2) + '\n')
    print('reference written to', REF)


def verify(readback):
    ref = json.loads((REF / 'reference.json').read_text())
    if ref['ota_sha256'] != OTA_SHA:
        sys.exit('reference was made from another package')
    report = dict(status='FAIL', partitions={}, errors=[], readback=str(readback))
    try:
        # Readbacks must come from a complete backup_12l.py run (whole physical partitions).
        rb = json.loads((readback / 'manifest.json').read_text())
        have = {f['partition']: f for f in rb.get('files', [])}
        if rb.get('state') != 'complete' or not {'boot', 'system', 'vendor'} <= set(have):
            raise ValueError('readback manifest is not complete for boot, system, vendor')
        for name in ('boot', 'system', 'vendor'):
            if have[name]['raw_bytes'] != rom.PHYSICAL[name]:
                raise ValueError('%s readback is %d bytes, expected the full partition %d'
                                 % (name, have[name]['raw_bytes'], rom.PHYSICAL[name]))
            if rom.sha_file(readback / have[name]['file']) != have[name]['compressed_sha256']:
                raise ValueError(name + ' readback file differs from its manifest')
        with zipfile.ZipFile(OTA) as z:
            for name in ('system', 'vendor'):
                parsed, maximum, _ = transfer(z, name)
                intervals = [(s, e, op) for op, rs in parsed['commands'] for s, e in rs]
                report['partitions'][name] = rom.compare_partition(
                    readback / (name + '.img.gz'), REF / (name + '.raw.img'), intervals,
                    rom.PHYSICAL[name], ref['partitions'][name]['new_ranges_sha256'])
        report['partitions']['boot'] = rom.compare_boot(readback / 'boot.img.gz', REF / 'boot.img',
                                                       ref['boot_sha256'])
        for name, value in report['partitions'].items():
            if value.get('decompressed_bytes') != rom.PHYSICAL[name]:
                value['status'] = 'FAIL'
                report['errors'].append(name + ': readback does not cover the full partition')
        if all(v['status'] == 'PASS' for v in report['partitions'].values()):
            report['status'] = 'PASS'
    except Exception as exc:
        report['errors'].append(type(exc).__name__ + ': ' + str(exc))
    (readback / 'verify-12l.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps(dict(status=report['status'],
                          partitions={n: v['status'] for n, v in report['partitions'].items()},
                          errors=report['errors'])))
    return 0 if report['status'] == 'PASS' else 1


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('mode', choices=['reference', 'verify'])
    ap.add_argument('--readback', type=Path)
    a = ap.parse_args()
    if a.mode == 'reference':
        reference()
    else:
        if not a.readback:
            sys.exit('--readback DIR is required')
        sys.exit(verify(a.readback))


if __name__ == '__main__':
    main()
