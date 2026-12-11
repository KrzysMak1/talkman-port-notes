#!/usr/bin/env python3
"""Materialize only touched v21 files, then check exact-context Hill stacks."""
import argparse
from pathlib import Path
import shutil
import subprocess

out = Path(__file__).resolve().parents[1]
root = out.parents[1]
first = out.parent / 'hill/patches'
integration = root / 'android-19-port/v22-integracja/hill-02-wrapper-mk-po-stosie.patch'
args = argparse.ArgumentParser()
args.add_argument('--baseline-only', action='store_true')
options = args.parse_args()


def patches(folder, pattern):
    return sorted((root / folder / 'patches').glob(pattern))


def paths(patch, header):
    return [Path(line[len(header):].split('\t')[0])
            for line in patch.splitlines() if line.startswith(header)]


def stage(name, stack):
    tree = out / 'build' / name
    if tree.exists():
        shutil.rmtree(tree)
    tree.mkdir()
    for label, patch in stack:
        for rel in paths(patch, '--- a/'):
            if not (tree / rel).exists():
                (tree / rel).parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(root / rel, tree / rel)
        print(f'{name} {label}', flush=True)
        cmd = ['patch', '-p1', '--fuzz=0', '--forward', '--batch', '--no-backup-if-mismatch']
        for run in (cmd + ['--dry-run'], cmd):
            subprocess.run(run, input=patch, text=True, cwd=tree, check=True)


def vendor_split():
    original = (first / '02-vendor-hill-clark.patch').read_text()
    sections = original.split('\n--- ')
    return '\n'.join((section if i == 0 else '--- ' + section)
                     for i, section in enumerate(sections)
                     if '/imx230_long_exposure/' not in section.splitlines()[0]) + '\n'


hill_boot = first / '01-kernel-dt-hill-oddzielny-boot.patch'
hill_vendor = first / '02-vendor-hill-clark.patch'
v22 = ('camera-re9-20261204/', 'camera-re10-20261204/')
pending = []
for directory, pattern in (
    ('camera-re8-20261203/gainstats', '*.patch'),
    (v22[0] + 'pdaf2', '*.patch'),
    (v22[0] + 'temp2', '*kernel*'),
    (v22[0] + 'temp2', '03-*'),
    (v22[1] + 'pdafall', '*.patch'),
    (v22[1] + 'modes', '*.patch'),
):
    matches = patches(directory, pattern)
    assert matches, (directory, pattern)
    pending.extend(matches)


def read(files):
    return [(str(p.relative_to(root)), p.read_text()) for p in files]


if options.baseline_only:
    stage('rebase-base', read(pending + [hill_boot]) +
          [('hill/02 except wrapper and Android.mk', vendor_split())] + read([integration]))
else:
    delta = read(sorted((out / 'patches').glob('*.patch')))
    assert len(delta) == 2
    stage('v21-with-hill1', read([hill_boot, hill_vendor]) + delta)
    stage('v22-stack', read(pending + [hill_boot]) +
          [('hill/02 except wrapper and Android.mk', vendor_split())] + read([integration]) + delta)

    kernel_deltas = [p for p in pending if 'kernel' in p.name]
    stage('v22-kernel-reversed', read([hill_boot]) + delta[:1] + read(kernel_deltas))

    touched = {rel for _, patch in delta for rel in paths(patch, '+++ b/')}
    for rel in touched:
        assert (out / 'src' / rel).read_bytes() == (out / 'build/v22-stack' / rel).read_bytes()
        if 'kernel/mmo' in str(rel):
            assert (out / 'build/v22-kernel-reversed' / rel).read_bytes() == (
                out / 'build/v22-stack' / rel).read_bytes()

    for round_dir, names in {
        'camera-re8-20261203': ('detail2', 'eiswarp', 'toneidx', 'colour3', 'gainstats'),
        'camera-re9-20261204': ('pdaf2', 'temp2', 'flash2', 'toneidx2'),
        'camera-re10-20261204': ('pdafall', 'frontcol', 'modes', 'blacklevel'),
    }.items():
        for name in names:
            for patch in patches(f'{round_dir}/{name}', '*.patch'):
                overlap = touched.intersection(paths(patch.read_text(), '+++ b/'))
                print(f'{patch.relative_to(root)}: ' +
                      (', '.join(map(str, sorted(overlap))) or 'disjoint'))
    print('PASS exact-context patches on v21+Hill1, v22 stack and reversed kernel order')
