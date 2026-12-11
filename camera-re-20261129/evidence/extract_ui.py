"""Indeks właściwości XAML i próbki pikseli z lokalnych zrzutów Windows."""
import hashlib
import json
import re
from pathlib import Path
from xml.etree import ElementTree

from PIL import Image

HERE = Path(__file__).resolve().parent
WORK = HERE.parents[1]
XAML = WORK / "camera-parity-20261113/full-plan/ui-windows-20261122/xaml"
SCREENS = WORK.parent / "outputs/windows-ref-session/screens"

GEOMETRY = set("""Width Height MinWidth MinHeight MaxWidth MaxHeight Margin Padding FontFamily FontSize FontWeight
Foreground Background Fill Stroke StrokeThickness CornerRadius Opacity Visibility HorizontalAlignment
VerticalAlignment RenderTransformOrigin Glyph Text Source""".split())
TIMING = set("""BeginTime Duration GeneratedDuration KeyTime AutoReverse RepeatBehavior EasingMode
KeySpline Storyboard.TargetName Storyboard.TargetProperty From To By From1 To1""".split())


def local(name):
    return name.rsplit("}", 1)[-1]


def ms(duration):
    if duration == "0":
        return 0
    match = re.fullmatch(r"(\d+):(\d+):(\d+(?:\.\d+)?)", duration)
    if match is None:
        return None
    h, m, s = map(float, match.groups())
    return round((h * 3600 + m * 60 + s) * 1000, 6)


def records(element, prefix=""):
    path = f"{prefix}/{local(element.tag)}"
    for attribute in ("Name", "Key", "xbfConnectionId"):
        value = next((value for name, value in element.attrib.items() if local(name) == attribute), None)
        if value is not None:
            path += f"[@{attribute}={value}]"
    tag = local(element.tag)
    attributes = {local(k): v for k, v in element.attrib.items()}
    properties = {k: v for k, v in attributes.items() if k in GEOMETRY}
    timing = {k: v for k, v in attributes.items() if k in TIMING}
    state = tag in {"VisualState", "VisualStateGroup", "VisualTransition", "Storyboard"}
    timed = "Animation" in tag or "KeyFrame" in tag or tag.endswith("Ease") or state or timing
    if timed:
        yield dict(path=path, kind="timing_or_state", attrs=attributes,
                   ms={k: ms(v) for k, v in timing.items() if k in ("BeginTime", "Duration", "GeneratedDuration", "KeyTime")})
    if properties:
        yield dict(path=path, kind="layout", attrs=properties)
    for index, child in enumerate(element, 1):
        yield from records(child, f"{path}/child[{index}]")


def pixels():
    locations = {
        "20261120_0001": [(1439, 2000), (720, 2368)],
        "20261120_0006": [(720, 2368), (720, 2300)],
        "20261120_0015": [(720, 2144), (720, 2010), (720, 2368)],
        "20261120_0016": [(1344, 1250), (720, 2368)],
        "20261124_0019": [(100, 1027), (100, 1028), (0, 1200), (276, 1200),
                          (277, 1200), (282, 1200), (283, 1200), (370, 1280),
                          (100, 1531), (100, 1532), (1320, 1531), (1320, 1532)],
        "20261124_0041": [(80, 1280), (80, 1350), (80, 1450)],
        "20261124_0042": [(720, 1280), (720, 2368)],
        "20261124_0059": [(720, 1027), (720, 1028), (720, 1531), (720, 1532), (720, 2128)],
        "20261124_0063": [(20, 4), (20, 199), (20, 200), (20, 328), (720, 2368)],
        "20261124_0067": [(0, 2180), (720, 2368)],
    }
    results = {}
    for key, points in locations.items():
        path = SCREENS / f"wp_ss_{key}.png"
        with Image.open(path) as image:
            im = image.convert("RGB")
        samples = [{"x": x, "y": y, "rgb": "#" + bytes(im.getpixel((x, y))).hex().upper()}
                   for x, y in points]
        results[path.name] = dict(size=im.size, sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                                  samples=samples)
    return results


def main():
    files = {path.name: list(records(ElementTree.parse(path).getroot())) for path in sorted(XAML.glob("*.xaml"))}
    for name, data in (("xaml-nodes", files), ("ui-pixels", pixels())):
        (HERE / f"{name}.json").write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
    print(f"XAML {len(files)}, rekordy {sum(map(len, files.values()))}")


if __name__ == "__main__":
    main()
