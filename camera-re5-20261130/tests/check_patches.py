#!/usr/bin/env python3
"""Verify patches against the current tree and reproduce the delivered sources."""
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parent


def paths(patch):
    return {
        Path(line[6:].split('\t', 1)[0]) for line in patch.read_text().splitlines()
        if line.startswith(('--- a/', '+++ b/'))
    }


def apply(patch, directory, dry_run):
    args = ['patch', '-p1', '--fuzz=0', '--batch', '--forward']
    if dry_run:
        args.append('--dry-run')
    with patch.open('rb') as stream:
        subprocess.run(args, cwd=directory, stdin=stream, check=True,
                       env={**os.environ, 'TMPDIR': str(OUT / 'build')})


def main():
    build = OUT / 'build'
    build.mkdir(exist_ok=True)
    patches = sorted((OUT / 'patches').glob('*.patch'))
    proposals = sorted((OUT / 'proposals').glob('*.patch'))
    originals = sorted((WORK / 'camera-re4-20261130/flashhdr/patches').glob('*.patch'))
    r02 = WORK / 'camera-parity-20261113/full-plan/r02-sensor-temp-20261121/sensor-temp.patch'
    targets = set().union(*(paths(patch) for patch in patches + proposals))
    assert patches and proposals and originals
    assert targets == {file.relative_to(OUT / 'src') for file in (OUT / 'src').rglob('*')
                       if file.is_file()}
    assert not (targets & set().union(*(paths(patch) for patch in originals)))
    baseline = {path: hashlib.sha256((WORK / path).read_bytes()).hexdigest()
                for path in targets if (WORK / path).exists()}
    for patch in patches + proposals:
        print(f'DRY {patch.relative_to(WORK)}', flush=True)
        apply(patch, WORK, dry_run=True)
    print(f'DRY {r02.relative_to(WORK)} (w katalogu sterownika)', flush=True)
    apply(r02, WORK / 'android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor',
          dry_run=True)

    with tempfile.TemporaryDirectory(prefix='patch-check-', dir=build) as temp:
        stage = Path(temp)
        for path in baseline:
            copy = stage / path
            copy.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(WORK / path, copy)
        for patch in patches + proposals:
            apply(patch, stage, dry_run=False)
        for path in sorted(targets):
            payload = (stage / path).read_bytes()
            assert payload == (OUT / 'src' / path).read_bytes(), path
            if path in baseline:
                assert baseline[path] == hashlib.sha256((WORK / path).read_bytes()).hexdigest()
            print(f'MATCH {hashlib.sha256(payload).hexdigest()} {path}')
    print('PASS copies match; RE4 flashhdr has no overlapping targets')


if __name__ == '__main__':
    main()
