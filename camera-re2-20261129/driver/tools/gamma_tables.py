"""Generuje lokalny nagłówek VFE12 z referencyjnych krzywych R01."""
import importlib.util
import sys
from pathlib import Path

DRIVER = Path(__file__).resolve().parents[1]
WORK = DRIVER.parents[1]
SOURCE = WORK / "camera-re-20261129/r01/decode.py"

def render():
    spec = importlib.util.spec_from_file_location("r01_decode", SOURCE)
    decoder = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(decoder)
    print("/* Lokalny eksport R01. Źródło 0x502f8 w obu sterownikach sensorów. */")
    print("static const uint16_t windows_base_gamma[2][3][768] = {")
    paths = decoder.DCC.parent
    for sensor in ("rearsensor_primary", "frontsensor_secondary"):
        chroma = (paths / f"qccam{sensor}SMIApp8992.sys").read_bytes()[0x502f8:]
        print("  {")
        for triplet in decoder.rgb_tables(chroma):
            flat = [value for samples in triplet for value in decoder.downsample_windows(samples)]
            print("    {")
            for i in range(0, len(flat), 16):
                print("      " + ", ".join(map(str, flat[i:i+16])) + ",")
            print("    },")
        print("  },")
    print("};")

if __name__ == "__main__":
    sys.dont_write_bytecode = True
    render()
