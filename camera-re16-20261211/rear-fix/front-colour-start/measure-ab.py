"""Measure the same center crop in the original A/B screen recordings."""
from pathlib import Path
from PIL import Image, ImageStat

capture = Path(__file__).resolve().parent / "ab"
frames = (24, 25, 28, 30, 33, 38, 41, 46, 136, 140, 145, 150, 155, 160)
print("frame    fs0 RGB        fs1 RGB")
for number in frames:
    measurements = []
    for variant in ("fs0", "fs1"):
        with Image.open(capture / f"{variant}.fr/f{number:03}.png") as file:
            im = file.convert("RGB")
            w, h = im.size
            center = im.crop((int(.45*w), int(.45*h), int(.55*w), int(.55*h)))
            measurements.append(tuple(round(value) for value in ImageStat.Stat(center).mean))
    print(number, *measurements)
