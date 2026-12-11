#!/usr/bin/env python3
"""Wariant A/B warpu dla istniejącego abkit i osobnego katalogu prób."""
from dataclasses import replace
from pathlib import Path
import re
import sys

out = Path(__file__).resolve().parents[1]
sys.dont_write_bytecode = True
sys.path.insert(0, str(out.parents[1] / "camera-re7-20261203/abkit"))
import ab_kit

native = ab_kit.PLANS["eis"]
cases = tuple(
    replace(case, seconds=60,
            scene=case.scene + " Po 10 s statyw, panorama pozioma, pionowa i roll. Marsz 20 s.")
    for case in native.cases
)
base = ("wineis=1 wineiswarp=0 wineisclark=1 native.eis.enable=1 "
        "type.is_type=0 native.gyro.android=1 native.stats.debug=1")
ab_kit.PLANS = {"eis": ab_kit.plan(
    str(out / "README.md"), base, {"B": "wineiswarp=1"}, cases, restart=True,
    gate="Potwierdź ROM v21 z obiema łatami warpu, Aparat 9656 i zapis do DCIM/LumiaCameraTest.",
)}
ab_kit.KIT = out
ab_kit.MARKER = re.compile(ab_kit.MARKER.pattern + r"|\bWINEISWARP_\w+\b")

if __name__ == "__main__":
    sys.exit(ab_kit.main())
