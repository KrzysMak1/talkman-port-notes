#!/usr/bin/env python3
"""Run the re7 A/B harness with the toneidx matrix and a local session journal."""
from pathlib import Path
import sys

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
sys.path.insert(0, str(WORK / "camera-re7-20261203/abkit"))
import ab_kit as kit


def main():
    source = str(OUT.relative_to(WORK) / "README.md")
    common = ("wintoneidx=0 windowsae=2 wingamma=0 wingammaauto=1 wingammabase=-1 "
              "winltm=1 winltmalgo=1 gammadiag=1 ispackdiag=0")
    scene = (kit.WINDOW + " Zmień oświetlenie w pięciu krokach, 3 s na krok, "
             "po czym wróć w odwrotnej kolejności. Zachowaj kadrowanie i moc lampy w A/B/A1.")
    cases = [
        kit.Case(f"rampa-{camera}-{mode}", scene, count=9 if mode == "jpg" else 3,
                 camera=camera, mode=mode,
                 seconds=35, arc=False, manual=mode == "mp4")
        for camera in (0, 1) for mode in ("jpg", "mp4")
    ]
    cases += [kit.Case("skok-tyl", kit.WINDOW + " Przysłaniaj okno na 1 s i odsłaniaj na 3 s, "
                       "dziesięć cykli. Nagraj 1080p30.", mode="mp4", arc=False,
                       manual=True, seconds=45)]
    kit.PLANS = {"tone": kit.plan(source, common, {
        "B": "wintoneidx=1",
        "A1": "wintoneidx=0",
        "G137": "wingammabase=137 winltmalgo=0",
        "G374": "wingammabase=374 winltmalgo=0",
        "NOAEC": "wintoneidx=1 windowsae=0",
        "NIPS": "wintoneidx=1 wingamma=1",
        "ACK": "wintoneidx=1 ispackdiag=1",
    }, cases, restart=True,
        gate="Potwierdź zgodny obraz z mostem toneidx i hookami Gamma44/LTM44. "
             "Zakończ inne sesje A/B przed rozpoczęciem.")}
    kit.KIT = OUT
    return kit.main()


if __name__ == "__main__":
    sys.exit(main())
