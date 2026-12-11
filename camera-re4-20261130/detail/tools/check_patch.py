"""Produce a unified patch against the current tree and verify on an isolated copy."""
from difflib import unified_diff
from pathlib import Path
import shutil
import subprocess
import tempfile
import xml.etree.ElementTree as ET

OUT = Path(__file__).resolve().parents[1]
ROOT = OUT.parents[1]
SRC = OUT / "src"
PATCH = OUT / "patches/01-cpp-detail.patch"
VENDOR = "android-19/vendor/msft/talkman"
XML = VENDOR + "/proprietary/etc/camera/mot_imx230_chromatix.xml"


def check_xml():
    providers = set()
    old = ET.parse(ROOT / XML)
    new = ET.parse(SRC / XML)
    for a, b in zip(old.iter(), new.iter(), strict=True):
        assert a.tag == b.tag and a.attrib == b.attrib
        if a.text != b.text:
            assert a.tag in ("CPPPreview", "CPPVideo")
            assert a.text == "mot_imx230_cpp_snapshot"
            assert b.text == "mot_imx230_cpp_fullres_vf"
        if b.tag.startswith("CPP"):
            providers.add(f"libchromatix_{b.text}")
    product = (SRC / VENDOR / "talkman-camera-xml.mk").read_text()
    for name in providers:
        assert product.count(name) == 1 or sum(
            s.strip().split()[:1] == [name] for s in product.splitlines()) == 1
        assert (OUT / "build" / (name + ".so")).is_file()
    print(f"PASS {len(providers)} dostawców wskazanych przez XML", flush=True)


def main():
    paths = [p.relative_to(SRC) for p in sorted(SRC.rglob("*")) if p.is_file()]
    diff = []
    for relative in paths:
        old, new = ROOT / relative, SRC / relative
        diff.extend(unified_diff(
            old.read_text().splitlines(keepends=True) if old.exists() else [],
            new.read_text().splitlines(keepends=True),
            f"a/{relative}" if old.exists() else "/dev/null", f"b/{relative}"))
    assert diff
    PATCH.write_text("".join(diff))
    args = ["patch", "-p1", "--fuzz=0", "--batch", "--forward", "-i", str(PATCH)]
    subprocess.run([*args, "--dry-run"], cwd=ROOT, check=True)
    with tempfile.TemporaryDirectory(dir=OUT / "build") as directory:
        isolated = Path(directory)
        for relative in paths:
            if (ROOT / relative).exists():
                (isolated / relative).parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(ROOT / relative, isolated / relative)
        subprocess.run(args, cwd=isolated, check=True)
        for relative in paths:
            assert (isolated / relative).read_bytes() == (SRC / relative).read_bytes(), relative
    check_xml()
    print(f"PASS {len(paths)} plików po zastosowaniu łaty zgodnych bajtowo z src")


if __name__ == "__main__":
    main()
