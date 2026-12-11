"""Extend the existing CPP suite with modes 2 for a future phone session."""
from dataclasses import replace
from pathlib import Path
import sys

OUT = Path(__file__).resolve().parents[1]
KIT = OUT.parents[1] / "camera-re7-20261203/abkit"
sys.path.insert(0, str(KIT))
import ab_kit


def main():
    old = ab_kit.PLANS["cpp"]
    template = next(case for case in old.cases if case.iso == 400)
    front = replace(template, id="przod-kontrola", camera=1)
    new = {
        "ASF2": "winasf=2",
        "WNR2": "winwnr=2",
        "BOTH2": "winasf=2 winwnr=2",
        "ARC_CPP2": "windowsarc=1 winasf=2 winwnr=2",
    }
    variants = old.variants | {label: old.base | ab_kit.props(spec) for label, spec in new.items()}
    ab_kit.PLANS["cpp"] = replace(old, source=str(OUT / "README.md"),
                                 variants=variants, cases=(*old.cases, front))
    prepare = ab_kit.prepare_prefs

    def prepare_prefs(original, case, variant, suite):
        if suite == "cpp" and variant == "ARC_CPP2":
            case = replace(case, arc=True)
        return prepare(original, case, variant, suite)

    ab_kit.prepare_prefs = prepare_prefs
    return ab_kit.main()


if __name__ == "__main__":
    raise SystemExit(main())
