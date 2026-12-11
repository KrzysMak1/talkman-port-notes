#!/usr/bin/env python3
"""Verify completed Talkman firmware files, target-files and full OTA without mounting.

Requires a complete PASS from validate_images.py. Input images, archives, sources
and phone are never modified. Fresh sparse copies and debugfs dumps are confined
to work/final-firmware-validation; reports reach outputs only on actual PASS.
Run with host Python, debugfs and brotli (Ubuntu wrapper lacks brotli).
"""
import argparse
from collections import Counter
from datetime import datetime, timezone
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
import stat
import struct
import subprocess
import sys
import tempfile
import threading
import zipfile

PROJECT = Path(__file__).resolve().parent.parent
MIB, GIB, BLOCK = 1024 ** 2, 1024 ** 3, 4096
ZERO = bytes(MIB)

class Invalid(Exception):
    pass

def need(ok, message):
    if not ok:
        raise Invalid(message)

def state(path):
    s = path.stat()
    return (s.st_dev, s.st_ino, s.st_size, s.st_mtime_ns)

def sha_file(path):
    h = hashlib.sha256()
    with path.open('rb') as f:
        for data in iter(lambda: f.read(8 * MIB), b''):
            h.update(data)
    return h.hexdigest()

def sha_stream(f):
    h = hashlib.sha256()
    for data in iter(lambda: f.read(MIB), b''):
        h.update(data)
    return h.hexdigest()

def reserve(work, minimum):
    free = shutil.disk_usage(work).free
    need(free >= minimum, 'Disk reserve below 45 GiB')
    return free

def real_file(path, label):
    need(path.is_file() and not path.is_symlink(), label + ' missing or symbolic link: ' + str(path))

def load_validator():
    spec = importlib.util.spec_from_file_location('talkman_image_validator', PROJECT / 'work/validate_images.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module

def debug_stat(raw, path, debugfs):
    need(re.fullmatch(r'/[A-Za-z0-9_./-]*', path) is not None, 'Unsafe image path')
    p = subprocess.run([debugfs, '-R', 'stat ' + path, str(raw)], text=True,
                       stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=30)
    need(p.returncode == 0, 'debugfs stat failed: ' + p.stderr)
    text = p.stdout
    m = re.search(r'Inode:\s+(\d+)\s+Type:\s+(\S+)\s+Mode:\s+(\d+)', text)
    if not m:
        return None
    link = re.search(r'Fast link dest: "([^"\n]+)"', text)
    label = re.search(r'security\.selinux\s+\(\d+\)\s*=\s*"([^"\\]+)(?:\\000)?"', text)
    size = re.search(r'\bSize:\s+(\d+)', text)
    return dict(inode=int(m.group(1)), type=m.group(2), mode=int(m.group(3), 8),
                bytes=int(size.group(1)) if size else None,
                link_target=link.group(1) if link else None,
                selinux=label.group(1) if label else None, debugfs_stat=text)

def debug_dump_sha(raw, image_path, scratch, debugfs, expected_size):
    fd, filename = tempfile.mkstemp(prefix='payload-', dir=str(scratch))
    os.close(fd)
    out = Path(filename)
    try:
        # No -w: debugfs opens the image read-only. Only the scratch dump is written.
        p = subprocess.run([debugfs, '-R', 'dump ' + image_path + ' ' + str(out), str(raw)],
                           text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=30)
        need(p.returncode == 0 and out.stat().st_size == expected_size,
             'debugfs dump size failure for ' + image_path + ': ' + p.stderr)
        return sha_file(out)
    finally:
        out.unlink(missing_ok=True)

def verify_ext4(raws, rows, scratch, debugfs):
    result = dict(file_count=len(rows), files=[], directories={})
    candidate_roots = ['/system/etc/firmware/talkman', '/etc/firmware/talkman']
    roots = {p: debug_stat(raws['system'], p, debugfs) for p in candidate_roots}
    roots = {p: info for p, info in roots.items() if info is not None}
    if len(roots) == 2:
        # system-as-root deliberately exposes /etc -> /system/etc. debugfs
        # follows this intermediate symlink, so these two names denote one inode.
        alias = debug_stat(raws['system'], '/etc', debugfs)
        need(alias and alias['type'] == 'symlink' and alias['link_target'] == '/system/etc'
             and roots[candidate_roots[0]]['type'] == 'directory'
             and roots[candidate_roots[1]]['type'] == 'directory'
             and roots[candidate_roots[0]]['inode'] == roots[candidate_roots[1]]['inode'],
             'Two firmware directories must be the proven /etc -> /system/etc SAR alias')
        result['system_as_root_alias'] = dict(alias=alias, canonical_path=candidate_roots[0],
                                             alias_path=candidate_roots[1],
                                             shared_directory_inode=roots[candidate_roots[0]]['inode'])
        system_root = candidate_roots[0]
    else:
        need(len(roots) == 1, 'Expected one unambiguous system firmware directory, found ' + str(list(roots)))
        system_root = next(iter(roots))
    system_parents = ['/']
    parts = system_root.strip('/').split('/')
    system_parents += ['/' + '/'.join(parts[:i]) for i in range(1, len(parts) + 1)]
    for partition, paths in [('vendor', ['/', '/firmware']), ('system', system_parents)]:
        for path in paths:
            info = debug_stat(raws[partition], path, debugfs)
            need(info and info['type'] == 'directory' and info['mode'] & stat.S_IXOTH,
                 'Image directory not world searchable: ' + partition + ':' + path)
            # The root of system-as-root is rootfs, not system_file.
            if partition == 'system' and path != '/':
                need(info['selinux'] == 'u:object_r:system_file:s0', 'Unexpected system directory SELinux type: ' + path)
            if partition == 'vendor':
                need(info['selinux'] == 'u:object_r:vendor_file:s0', 'Unexpected vendor directory SELinux type: ' + path)
            result['directories'][partition + ':' + path] = info
    for row in rows:
        name = row['destination'].rsplit('/', 1)[1]
        vpath, spath = '/firmware/' + name, system_root + '/' + name
        v, s = debug_stat(raws['vendor'], vpath, debugfs), debug_stat(raws['system'], spath, debugfs)
        need(v and v['type'] == 'symlink' and v['link_target'] == row['runtime_symlink']
             and v['bytes'] == len(row['runtime_symlink']), 'Wrong actual vendor symlink: ' + name)
        need(v['selinux'] == 'u:object_r:vendor_file:s0', 'Wrong vendor link label: ' + name)
        need(s and s['type'] == 'regular' and s['mode'] & stat.S_IROTH
             and s['bytes'] == row['size'], 'Wrong actual system payload type/mode/size: ' + name)
        need(s['selinux'] == 'u:object_r:system_file:s0', 'Wrong system payload label: ' + name)
        actual_sha = debug_dump_sha(raws['system'], spath, scratch, debugfs, row['size'])
        need(actual_sha == row['sha256'], 'Actual system firmware SHA mismatch: ' + name)
        result['files'].append(dict(name=name, vendor_path=vpath, system_path=spath,
                                    vendor=v, system=s, sha256=actual_sha, status='PASS'))
    result.update(system_image_firmware_directory=system_root, status='PASS')
    return result

def zip_regular(info):
    mode = info.external_attr >> 16
    # Some ZIP creators omit S_IFREG; exclude a declared conflicting type.
    return stat.S_IFMT(mode) in (0, stat.S_IFREG) and not info.is_dir()

def verify_target_files(path, rows, image_shas):
    result = dict(path=str(path), sha256=sha_file(path), files=[], images={})
    with zipfile.ZipFile(path) as z:
        names = z.namelist()
        need(len(names) == len(set(names)), 'Duplicate target-files ZIP entries')
        bad = z.testzip()
        need(bad is None, 'Target-files ZIP CRC failed: ' + str(bad))
        roots = [p for p in ('SYSTEM/system/etc/firmware/talkman/', 'SYSTEM/etc/firmware/talkman/')
                 if p + rows[0]['destination'].rsplit('/', 1)[1] in names]
        need(len(roots) == 1, 'Ambiguous target-files system firmware layout')
        root = roots[0]
        expected_names = {r['destination'].rsplit('/', 1)[1] for r in rows}
        for prefix in ('VENDOR/firmware/', root):
            found = {n[len(prefix):] for n in names if n.startswith(prefix + 'modem.') and not n.endswith('/')}
            need(found == expected_names, 'Target-files modem set mismatch at ' + prefix)
        for row in rows:
            name = row['destination'].rsplit('/', 1)[1]
            vname, sname = 'VENDOR/firmware/' + name, root + name
            vi, si = z.getinfo(vname), z.getinfo(sname)
            vmode, smode = vi.external_attr >> 16, si.external_attr >> 16
            need(stat.S_ISLNK(vmode) and vi.file_size == len(row['runtime_symlink'])
                 and z.read(vi) == row['runtime_symlink'].encode('ascii'), 'Wrong target-files link: ' + name)
            need(zip_regular(si) and si.file_size == row['size'], 'Wrong target-files payload type/size: ' + name)
            with z.open(si) as f:
                actual = sha_stream(f)
            need(actual == row['sha256'], 'Target-files payload SHA mismatch: ' + name)
            result['files'].append(dict(name=name, vendor_entry=vname, system_entry=sname,
                                        vendor_zip_mode=oct(vmode), system_zip_mode=oct(smode),
                                        link_target=row['runtime_symlink'], payload_sha256=actual, status='PASS'))
        for name, expected in image_shas.items():
            member = 'IMAGES/' + name + '.img'
            info = z.getinfo(member)
            need(zip_regular(info), 'Target-files packaged image is not regular: ' + member)
            with z.open(info) as f:
                actual = sha_stream(f)
            need(actual == expected, 'Target-files packaged image differs from validated final ' + name)
            result['images'][name] = dict(entry=member, sha256=actual, status='PASS')
        result.update(entries=len(names), crc_ok=True, system_firmware_prefix=root, status='PASS')
    return result

def parse_ranges(text, maximum):
    parts = text.split(',')
    need(all(re.fullmatch(r'\d+', p) is not None for p in parts), 'Non-integer transfer range')
    numbers = [int(p) for p in parts]
    need(numbers and numbers[0] == len(numbers) - 1 and numbers[0] > 0 and numbers[0] % 2 == 0,
         'Malformed transfer range count')
    result, last = [], 0
    for start, stop in zip(numbers[1::2], numbers[2::2]):
        need(0 <= start < stop <= maximum and start >= last, 'Out-of-bounds or overlapping transfer ranges')
        result.append((start, stop))
        last = stop
    return result

def parse_full_transfer(data, maximum):
    lines = data.decode('ascii').splitlines()
    need(len(lines) >= 4 and all(re.fullmatch(r'\d+', n) is not None for n in lines[:4]), 'Malformed transfer header')
    version, written, slots, stash = map(int, lines[:4])
    need(version in (3, 4) and slots == 0 and stash == 0, 'Expected full OTA v3/v4 without stashes')
    commands, intervals, counts = [], [], Counter()
    for line in lines[4:]:
        if not line.strip():
            continue
        tokens = line.split()
        need(len(tokens) == 2 and tokens[0] in ('new', 'zero', 'erase'),
             'Unsupported non-full OTA command: ' + line)
        op = tokens[0]
        rs = parse_ranges(tokens[1], maximum)
        commands.append((op, rs))
        for start, stop in rs:
            intervals.append((start, stop, op))
            counts[op] += stop - start
    need(written == counts['new'] + counts['zero'], 'Written transfer block count mismatch')
    last = 0
    for start, stop, op in sorted(intervals):
        need(start == last, 'Full OTA ranges overlap or fail to cover raw image at block ' + str(last))
        last = stop
    need(last == maximum, 'Full OTA range coverage does not end at image block count')
    return dict(version=version, written_blocks=written, commands=commands, block_counts=dict(counts))

class NewDataStream:
    """Stream a ZIP new.dat[.br] entry, without storing its uncompressed data."""
    def __init__(self, z, entry, brotli):
        self.source, self.process, self.writer, self.writer_errors = z.open(entry), None, None, []
        if entry.endswith('.br'):
            need(brotli is not None, 'brotli executable needed for OTA verification')
            self.process = subprocess.Popen([brotli, '--decompress', '--stdout'],
                                            stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            self.stream = self.process.stdout
            def write_input():
                try:
                    for data in iter(lambda: self.source.read(MIB), b''):
                        self.process.stdin.write(data)
                    self.process.stdin.close()
                except Exception as exc:
                    self.writer_errors.append(str(exc))
                    try:
                        self.process.stdin.close()
                    except Exception:
                        pass
            self.writer = threading.Thread(target=write_input, daemon=True)
            self.writer.start()
        else:
            self.stream = self.source
    def finish(self):
        need(self.stream.read(1) == b'', 'OTA new.dat has extra decompressed data')
        if self.process:
            self.writer.join(timeout=30)
            need(not self.writer.is_alive(), 'Brotli input did not complete')
            self.process.wait(timeout=30)
            error = self.process.stderr.read(16384).decode(errors='replace')
            need(not self.writer_errors and self.process.returncode == 0,
                 'Brotli decompression failed: ' + str(self.writer_errors) + error)
    def close(self):
        if self.process and self.process.poll() is None:
            self.process.kill()
        if self.process:
            self.process.wait(timeout=30)
            for stream in (self.process.stdout, self.process.stdin, self.process.stderr):
                try:
                    stream.close()
                except Exception:
                    pass
        if self.writer:
            self.writer.join(timeout=30)
        self.source.close()

def verify_ota(path, raws, image_shas, brotli, scratch, minimum):
    result = dict(path=str(path), sha256=sha_file(path), partitions={})
    with zipfile.ZipFile(path) as z:
        names = z.namelist()
        need(len(names) == len(set(names)), 'Duplicate ROM ZIP entries')
        # validate_images already checked CRC globally; this check also forces CRC
        # verification while fully reading each firmware-related payload below.
        for name in ('system', 'vendor'):
            reserve(scratch, minimum)
            raw = raws[name]
            size = raw.stat().st_size
            need(size % BLOCK == 0, 'Raw image not block aligned')
            info = z.getinfo(name + '.transfer.list')
            need(info.file_size <= 16 * MIB, 'Transfer list too large')
            transfer = parse_full_transfer(z.read(info), size // BLOCK)
            entries = [s for s in (name + '.new.dat', name + '.new.dat.br') if s in names]
            need(len(entries) == 1, 'Expected exactly one full OTA new.dat[.br] entry for ' + name)
            entry = entries[0]
            need(z.getinfo(entry).file_size <= size + 16 * MIB, 'Implausible compressed new.dat size')
            reader = NewDataStream(z, entry, brotli)
            dat_sha, raw_sha, new_bytes, zero_bytes = hashlib.sha256(), hashlib.sha256(), 0, 0
            try:
                with raw.open('rb') as f:
                    for op, rs in transfer['commands']:
                        for start, stop in rs:
                            if op == 'erase':
                                continue
                            f.seek(start * BLOCK)
                            left = (stop - start) * BLOCK
                            while left:
                                reserve(scratch, minimum)
                                chunk = f.read(min(MIB, left))
                                need(len(chunk) == min(MIB, left), 'Short raw image read')
                                if op == 'new':
                                    data = reader.stream.read(len(chunk))
                                    need(len(data) == len(chunk), 'Truncated decompressed new.dat')
                                    need(data == chunk, 'OTA bytes differ from image at ' + name + ' offset ' + str(f.tell() - len(chunk)))
                                    dat_sha.update(data)
                                    raw_sha.update(chunk)
                                    new_bytes += len(chunk)
                                else:
                                    need(chunk == ZERO[:len(chunk)], 'OTA zero range is not zero in final image')
                                    zero_bytes += len(chunk)
                                left -= len(chunk)
                reader.finish()
            finally:
                reader.close()
            need(new_bytes == transfer['block_counts'].get('new', 0) * BLOCK, 'Decompressed new byte count mismatch')
            result['partitions'][name] = dict(status='PASS', new_data_entry=entry, transfer_version=transfer['version'],
                raw_image_bytes=size, transfer_block_counts=transfer['block_counts'], coverage_all_image_blocks=True,
                decompressed_new_bytes=new_bytes, checked_zero_bytes=zero_bytes,
                decompressed_new_stream_sha256=dat_sha.hexdigest(), image_new_ranges_sha256=raw_sha.hexdigest(),
                erased_blocks_not_compared=transfer['block_counts'].get('erase', 0),
                erase_semantics='Do-not-care blocks; post-erase bytes are not required to equal sparse logical zeroes')
        for name in ('boot', 'recovery'):
            entry = name + '.img'
            if entry in names:
                with z.open(entry) as f:
                    actual = sha_stream(f)
                need(actual == image_shas[name], 'ROM ZIP ' + entry + ' differs from validated final image')
                result[entry + '_sha256'] = actual
        result['status'] = 'PASS'
    return result

def write_report(report, folder):
    folder.mkdir(parents=True, exist_ok=True)
    (folder / 'final-firmware-validation.json').write_text(json.dumps(report, indent=2) + '\n')
    lines = ['# Końcowa kontrola firmware i pakowania ROM', '', 'Wynik: **' + report['status'] + '**. UTC: ' + report['generated_at_utc'] + '.', '',
             'Weryfikacja odczytuje ukończone obrazy i archiwa. Nie montuje filesystemów, nie używa ADB i nie zapisuje na telefonie.', '']
    if report['status'] == 'PASS':
        lines += ['- Pełny wcześniejszy test czterech obrazów i ZIP: PASS; ich SHA-256 ponownie zgodne.',
                  '- Wszystkie 19 rzeczywistych linków vendor mają właściwy cel i etykietę vendor_file.',
                  '- Wszystkie 19 payloadów w rzeczywistym system.img mają oryginalne SHA-256, etykietę system_file i czytelne prawa DAC.',
                  '- Target-files zachowuje 19 symlinków, 19 identycznych payloadów oraz wszystkie cztery zgodne obrazy.',
                  '- Dane OTA new.dat.br rozpakowano strumieniowo w całości i porównano bajt po bajcie z odpowiednimi zakresami obrazów system i vendor. Zakresy zero także są zgodne. Wszystkie bloki obrazu są objęte new/zero/erase; erase to dane nieistotne dla nowego filesystemu.',
                  '', '**System i vendor stanowią pasującą parę.** Nowy vendor wymaga systemu zawierającego przeniesione payloady. Test plików nie potwierdza uruchamiania ani działania aparatu, radia lub OIS na sprzęcie.', '']
    if report['errors']:
        lines += ['Błędy:', ''] + ['- ' + x for x in report['errors']] + ['']
    lines += ['Szczegóły, ścieżki i hashe: [final-firmware-validation.json](final-firmware-validation.json).', '']
    (folder / 'final-firmware-validation.md').write_text('\n'.join(lines))

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--product', type=Path, default=PROJECT / 'work/android/out/target/product/talkman')
    p.add_argument('--target-files', type=Path, required=True)
    p.add_argument('--rom-zip', type=Path, required=True)
    p.add_argument('--image-report', type=Path, default=PROJECT / 'outputs/image-validation.json')
    p.add_argument('--work', type=Path, default=PROJECT / 'work/final-firmware-validation')
    p.add_argument('--outputs', type=Path, default=PROJECT / 'outputs')
    p.add_argument('--brotli', default=shutil.which('brotli'))
    p.add_argument('--debugfs', default=shutil.which('debugfs'))
    p.add_argument('--reserve-gib', type=int, default=45)
    args = p.parse_args()
    product, scratch = args.product.resolve(), args.work.resolve()
    need(args.reserve_gib >= 45, 'Minimum disk reserve is 45 GiB')
    need(scratch != product and product not in scratch.parents, 'Scratch must be outside build product directory')
    scratch.mkdir(parents=True, exist_ok=True)
    minimum = args.reserve_gib * GIB
    report = dict(status='RUNNING', generated_at_utc=datetime.now(timezone.utc).isoformat(timespec='seconds'),
                  phone_operations=False, source_mutations=False, errors=[], minimum_reserve_gib=args.reserve_gib)
    watched = {}
    try:
        reserve(scratch, minimum)
        need(args.debugfs is not None, 'debugfs executable unavailable')
        image_report = args.image_report.resolve()
        target, ota = args.target_files.resolve(), args.rom_zip.resolve()
        for path, label in [(image_report, 'Base image report'), (target, 'Target-files'), (ota, 'ROM ZIP')]:
            real_file(path, label)
            watched[path] = state(path)
        parent = json.loads(image_report.read_text())
        need(parent.get('status') == 'PASS' and parent.get('complete') is True
             and set(parent.get('images', {})) == {'boot', 'recovery', 'system', 'vendor'},
             'Complete PASS of four images and ROM ZIP is required before final firmware validation')
        image_shas = {}
        for name in ('boot', 'recovery', 'system', 'vendor'):
            path = product / (name + '.img')
            real_file(path, name + ' image')
            watched[path] = state(path)
            actual = sha_file(path)
            need(parent['images'][name].get('status') == 'PASS' and actual == parent['images'][name].get('sha256'),
                 'Final image differs from base PASS: ' + name)
            image_shas[name] = actual
        need(sha_file(ota) == parent.get('rom_zip', {}).get('sha256'), 'ROM ZIP differs from base PASS')
        report['base_validation'] = dict(path=str(image_report), sha256=sha_file(image_report), status='PASS', image_sha256=image_shas)
        ledger_path = PROJECT / 'work/vendor-audit/vendor-provenance.json'
        real_file(ledger_path, 'Vendor provenance')
        watched[ledger_path] = state(ledger_path)
        rows = [r for r in json.loads(ledger_path.read_text())['files'] if r.get('runtime_symlink')]
        need(len(rows) == 19 and len({r['destination'] for r in rows}) == 19, 'Expected exactly 19 unique modem aliases')
        for r in rows:
            need(re.fullmatch(r'vendor/firmware/modem\.(?:mdt|b\d\d)', r['destination']) is not None
                 and r['storage_destination'] == 'system/etc/firmware/talkman/' + r['destination'].rsplit('/', 1)[1]
                 and r['runtime_symlink'] == '/' + r['storage_destination']
                 and re.fullmatch(r'[0-9a-f]{64}', r['sha256']) is not None,
                 'Invalid explicit modem alias provenance')
        report['provenance'] = dict(path=str(ledger_path), sha256=sha_file(ledger_path), file_count=19,
                                    payload_bytes=sum(r['size'] for r in rows))
        validator = load_validator()
        raws = {}
        for name in ('system', 'vendor'):
            source = product / (name + '.img')
            with source.open('rb') as f:
                magic = f.read(4)
            if magic == struct.pack('<I', 0xed26ff3a):
                raw = scratch / (name + '.raw.img')
                need(not raw.is_symlink(), 'Scratch raw image must not be symlink')
                validator.sparse_to_raw(source, raw, validator.LIMITS[name], minimum)
            else:
                raw = source
            raws[name] = raw
            watched[raw] = state(raw)
        report['ext4_firmware'] = verify_ext4(raws, rows, scratch, args.debugfs)
        report['target_files'] = verify_target_files(target, rows, image_shas)
        report['ota_data'] = verify_ota(ota, raws, image_shas, args.brotli, scratch, minimum)
        reserve(scratch, minimum)
        for path, before in watched.items():
            need(state(path) == before, 'Input changed during final validation: ' + str(path))
        report['stable_inputs'] = True
        report['free_bytes_after'] = shutil.disk_usage(scratch).free
        report['status'] = 'PASS'
    except Exception as exc:
        report['status'] = 'FAIL'
        report['errors'].append(str(exc))
    write_report(report, scratch)
    if report['status'] == 'PASS':
        write_report(report, args.outputs.resolve())
        print('PASS: ' + str(args.outputs.resolve() / 'final-firmware-validation.md'))
    else:
        print('FAIL (reports confined to work): ' + str(scratch / 'final-firmware-validation.md'), file=sys.stderr)
        for error in report['errors']:
            print(error, file=sys.stderr)
    return 0 if report['status'] == 'PASS' else 1

if __name__ == '__main__':
    sys.exit(main())
