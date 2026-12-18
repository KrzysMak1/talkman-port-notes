"""Average RGB in the middle 10% of each saved 10 fps screen sample."""
import argparse
from pathlib import Path
from PIL import Image, ImageStat

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("frames", nargs="+", type=Path)
args = parser.parse_args()
print("capture,frame,t_s,red,green,blue")
for directory in args.frames:
    for frame in sorted(directory.glob("f*.png")):
        index = int(frame.stem[1:])
        with Image.open(frame) as source:
            image = source.convert("RGB")
            w, h = image.size
            roi = image.crop((int(w * .45), int(h * .45), int(w * .55), int(h * .55)))
            r, g, b = map(round, ImageStat.Stat(roi).mean)
        print(f"{directory.name},{index},{(index - 1) / 10:.1f},{r},{g},{b}")
