#!/usr/bin/env python3
"""Check strict patch ordering on copies of the current source files."""
from itertools import combinations
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

OUT = Path(__file__).resolve().parents[1]
ROOT = OUT.parents[1]
PATCHES = sorted(ROOT.glob("camera-re[89]-*/*/patches/*.patch"))
PATCHES += sorted(ROOT.glob("camera-re10-*/*/patches/*.patch"))
PATCHES += sorted(OUT.glob("patches/*.patch"))
CHANGES = re.compile(rb"^\+\+\+ b/([^\t\n ]+)", re.M)


def paths(patch, content=None):
    return {Path(name.decode()) for name in CHANGES.findall(
        patch.read_bytes() if content is None else content)}


def label(patch):
    return str(patch.relative_to(ROOT))


def stack(tree, patch, apply=True, content=None):
    args = ["patch", "-p1", "--fuzz=0", "--forward", "--batch"]
    if content is None:
        content = patch.read_bytes()
    for options in (["--dry-run"], []) if apply else (["--dry-run"],):
        result = subprocess.run(args + options, cwd=tree, input=content,
                                env={**os.environ, "TMPDIR": str(OUT / "build")},
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if result.returncode:
            return False, result.stdout.decode(errors="replace")
    return True, ""


# These follow-ups modify files created by the original patches.
PARENTS = {
    "01-kernel-dt-hill2-oddzielny-boot.patch": ["01-kernel-dt-hill-oddzielny-boot.patch"],
    "02-vendor-hill2-gotowosc.patch": ["02-vendor-hill-clark.patch"],
    "10-modes-dcc-params.patch": ["01-winmodes-clark.patch"],
    "11-boot-modes-identity.patch": ["02-kernel-winmodes-readback.patch"],
    "14-flash2-aec-on-toneidx2.patch": ["01-wintoneidx-shadow.patch"],
}
BY_NAME = {patch.name: patch for patch in PATCHES}


def build_order(order):
    result = []
    for patch in order:
        for name in PARENTS.get(patch.name, []):
            parent = BY_NAME[name]
            if parent not in order and parent not in result:
                result.append(parent)
        result.append(patch)
    return result


def run(order, overrides=None):
    overrides = overrides or {}
    complete = build_order(order)
    files = set().union(*(paths(patch, overrides.get(patch)) for patch in complete))
    with tempfile.TemporaryDirectory(dir=OUT / "build") as directory:
        tree = Path(directory)
        for file in files:
            if (ROOT / file).is_file():
                dest = tree / file
                dest.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(ROOT / file, dest)
        for patch in complete:
            ok, detail = stack(tree, patch, content=overrides.get(patch))
            if not ok:
                return False, f"{label(patch)}\n{detail}"
        return True, {file: (tree / file).read_bytes() for file in files if (tree / file).is_file()}


def hill_variant(main_v22):
    # Same split as re10/hill2/tests/patch_stack.py. The project already
    # provides the wrapper/Android.mk rebase for the exact v22 stack.
    vendor = BY_NAME["02-vendor-hill-clark.patch"]
    sections = re.split(rb"(?=^--- )", vendor.read_bytes(), flags=re.M)
    split = b"".join(section for section in sections
                     if b"/imx230_long_exposure/" not in section.partition(b"\n")[0])
    integration = ROOT / "android-19-port/v22-integracja/hill-02-wrapper-mk-po-stosie.patch"
    boot = BY_NAME["01-kernel-dt-hill-oddzielny-boot.patch"]
    boot2 = BY_NAME["01-kernel-dt-hill2-oddzielny-boot.patch"]
    vendor2 = BY_NAME["02-vendor-hill2-gotowosc.patch"]
    userspace_hill = [vendor, integration, vendor2]
    overrides = {vendor: split}
    trees = []
    for name, order in (
        ("Hill2 po v22", main_v22 + [boot, boot2] + userspace_hill),
        ("Hill2 boot przed bazą v22", [boot, boot2] + main_v22 + userspace_hill),
    ):
        passed, detail = run(order, overrides)
        print(f"{'PASS' if passed else 'FAIL'}\tBAZA\t{name}")
        if not passed:
            print(detail.rstrip())
        else:
            trees.append(detail)
    if len(trees) == 2:
        print(f"{'PASS' if trees[0] == trees[1] else 'FAIL'}\tBAZA\tHill2 identyczne pliki")


def main():
    (OUT / "build").mkdir(exist_ok=True)
    for patch in PATCHES:
        passed, detail = stack(ROOT, patch, apply=False)
        if not passed and patch.name in PARENTS:
            passed, detail = run([patch])
        print(f"{'PASS' if passed else 'FAIL'}\tBAZA\t{label(patch)}")
        if not passed:
            print(detail.rstrip())
    main_v22 = [patch for patch in PATCHES
                if patch.relative_to(ROOT).parts[1] not in {"hill", "hill2"}
                and patch.name != "03-aec-native-flash.patch"]
    passed, detail = run(main_v22)
    print(f"{'PASS' if passed else 'FAIL'}\tBAZA\tGłówny stos v22 bez osobnego Hill")
    if not passed:
        print(detail.rstrip())
    hill_variant(main_v22)
    for left, right in combinations(PATCHES, 2):
        if not paths(left) & paths(right):
            continue
        direct, first = run([left, right])
        reverse, second = run([right, left])
        result = ("identyczne" if first == second else "różne") if direct and reverse else "—"
        print(f"PARA\t{'PASS' if direct else 'FAIL'}/{'PASS' if reverse else 'FAIL'}"
              f"\t{result}\t{label(left)}\t{label(right)}")
        for passed, detail in ((direct, first), (reverse, second)):
            if not passed:
                print(detail.rstrip())


if __name__ == "__main__":
    main()
