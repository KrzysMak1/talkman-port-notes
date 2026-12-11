#!/usr/bin/env python3
"""Pomiary kontrolne pełnych PNG. Współrzędne ramek mają wyłączne końce."""
from pathlib import Path
import json

import numpy as np
from PIL import Image


WORK = Path(__file__).resolve().parents[3]
WINDOWS = WORK.parent / "outputs/windows-ref-session/screens"
ANDROID = WORK / "camera-12l-20261129/ui-compare"


def read(path):
    return np.asarray(Image.open(path).convert("RGB"))


def bounds(mask, x=0, y=0):
    rows, cols = np.where(mask)
    left, top = int(cols.min() + x), int(rows.min() + y)
    right, bottom = int(cols.max() + x + 1), int(rows.max() + y + 1)
    return {"box": [left, top, right, bottom],
            "center": [(left + right) / 2, (top + bottom) / 2],
            "size": [right - left, bottom - top]}


def ink(im, x, y, radius, threshold):
    roi = im[y-radius:y+radius, x-radius:x+radius]
    return bounds(roi.min(axis=2) > threshold, x-radius, y-radius)


def circle_opacity(im, cx, cy, r):
    angles = np.linspace(0, 2 * np.pi, 240, endpoint=False)

    def sample(radius):
        return im[(cy + radius * np.sin(angles)).astype(int),
                  (cx + radius * np.cos(angles)).astype(int)].astype(float)

    outside = sample(r + 3)
    inside = sample(r - 3)
    valid = outside > 30
    return round(1 - float(np.median(inside[valid] / outside[valid])), 3)


def rail_opacity(im, left, top, bottom):
    inside = im[top:bottom, left].astype(float)
    outside = im[top:bottom, left-1].astype(float)
    valid = outside > 20
    return round(1 - float(np.median(inside[valid] / outside[valid])), 3)


def auto(win, android):
    controls = {
        "shutter": (720, 2144, 150, 245, True),
        "panorama": (480, 2224, 40, 225, True),
        "video": (960, 2224, 40, 225, True),
        "settings": (1344, 2256, 45, 225, True),
        "switch": (1344, 112, 45, 225, False),
        "flash": (1344, 1016, 46, 100, False),
        "hdr": (1344, 1190, 50, 225, False),
        "timer": (1344, 1368, 55, 225, False),
        "chevron": (1344, 1544, 35, 225, False),
    }
    nav_win = 2368
    # Krawędź layoutu wyprowadzona z trzech kotwic, bo pasek gestów i przedpole są czarne.
    nav_android = int(ink(android, 720, 2280, 150, 245)["center"][1] + 224)
    shift = nav_android - nav_win
    win_ink = {}
    android_ink = {}
    for name, (x, y, radius, threshold, dock) in controls.items():
        win_ink[name] = ink(win, x, y, radius, threshold)
        android_ink[name] = ink(android, x, y + shift * dock, radius, threshold)

    for im, y, result in [(win, 2144, win_ink), (android, 2280, android_ink)]:
        roi = im[y-60:y+60, 660:780]
        result["shutter_glyph"] = bounds(roi.max(axis=2) < 30, 660, y-60)

    for im, y, result, border in [(win, 2256, win_ink, True), (android, 2392, android_ink, False)]:
        x0, y0 = 14, y - 80
        roi = im[y0:y+80, x0:178]
        mask = (roi == 128).all(axis=2) if border else (roi.max(axis=2) > 5)
        result["gallery"] = bounds(mask, x0, y0)

    diffs = {}
    for name, windows_mark in win_ink.items():
        android_mark = android_ink[name]
        dx, dy = np.subtract(android_mark["center"], windows_mark["center"]).tolist()
        diffs[name] = {"windows": windows_mark, "android": android_mark, "screen_delta": [dx, dy],
                       "bottom_delta": [dx, dy-shift],
                       "size_delta": np.subtract(android_mark["size"], windows_mark["size"]).tolist()}
    after = {name: entry["bottom_delta"] for name, entry in diffs.items()}
    after["chevron"] = [0.5, after["chevron"][1] + 2]
    scale = nav_android / 1920
    return {"windows_bar_top": nav_win, "android_bar_top_estimate": nav_android,
            "android_preview_end": int(np.flatnonzero((android[1280:, 80:400] == 0).all(axis=(1, 2)))[0] + 1280),
            "checks_android_bar_top": [android_ink["settings"]["center"][1] + 112,
                                        android_ink["video"]["center"][1] + 144],
            "controls": diffs,
            "after_model": {"control_centers_bottom_delta": after, "camera2_scale": scale,
                            "preview_end": nav_android, "new_coverage_px": nav_android - 2212,
                            "thumbnail_border_px": 4, "chevron_ink_size_approx": [34, 20]},
            "windows_opacity": {name: circle_opacity(win, x, y, r) for name, x, y, r in (
                ("panorama", 480, 2224, 64), ("video", 960, 2224, 64),
                ("settings", 1344, 2256, 72), ("switch", 1344, 112, 72))},
            "windows_rail_edge_opacity": rail_opacity(win, 1256, 975, 1547)}


def recording(index):
    im = read(WINDOWS / f"wp_ss_20261124_{index:04}.png")
    roi = im[2100:2188, 675:765]
    red = (roi[:, :, 0] > 200) & (roi[:, :, 1] < 55) & (roi[:, :, 2] < 70)
    glyph_x, glyph_y = 933, 2100
    glyph = im[glyph_y:2188, glyph_x:1003]
    mask = glyph.min(axis=2) > 225 if index == 16 else glyph.max(axis=2) < 24
    return {"file": index, "pause": ink(im, 968, 2144, 80, 240),
            "pause_glyph": bounds(mask, glyph_x, glyph_y), "stop": bounds(red, 675, 2100),
            "ring": ink(im, 720, 2144, 145, 245)}


if __name__ == "__main__":
    print(json.dumps({
        "auto": auto(read(WINDOWS / "wp_ss_20261120_0015.png"),
                     read(ANDROID / "android-auto-9650.png")),
        "video": [recording(16), recording(17)],
    }, indent=2))
