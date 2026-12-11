#!/usr/bin/env python3
"""Use the re8 tone A/B scenarios with a journal in toneidx2."""
from pathlib import Path
import sys

out = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(out.parents[1] / "camera-re8-20261203/toneidx/tools"))
import ab_toneidx

ab_toneidx.OUT = out
raise SystemExit(ab_toneidx.main())
