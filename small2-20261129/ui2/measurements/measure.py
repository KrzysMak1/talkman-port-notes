#!/usr/bin/env python3
"""Odczyt lokalnych PNG oraz jawny model 9652 i ui2 w skali 1440 px."""
import importlib.util
import json
import math
import sys
from pathlib import Path

from PIL import Image, ImageFont

folder = Path(__file__).resolve().parent
work = folder.parents[2]
screens = work.parent / 'outputs/windows-ref-session/screens'
fonts = folder.parent / 'app-src/app/src/main/assets/fonts'
tool = work / 'small-20261129/tools/windows-ref-tools/ui_compare.py'
spec = importlib.util.spec_from_file_location('ui_compare', tool)
compare = importlib.util.module_from_spec(spec)
sys.dont_write_bytecode = True
spec.loader.exec_module(compare)


def load(tag):
    return Image.open(screens / f'wp_ss_202611{tag}.png').convert('RGB')


def matching(image, region, match):
    x0, y0, x1, y1 = region
    pixels = image.load()
    return [(x, y) for y in range(y0, y1) for x in range(x0, x1) if match(pixels[x, y])]


def bbox(image, region, match):
    x, y = zip(*matching(image, region, match))
    return [min(x), min(y), max(x) + 1, max(y) + 1]


def colour(rgb):
    return lambda pixel: pixel == rgb


white = colour((255, 255, 255))
accent = colour((62, 101, 255))
images = {tag: load(tag) for tag in [
    '20_0001', '20_0002', '20_0006', '24_0041', '24_0042', '24_0026', '24_0031']}
first, second, popup, zoom, timer, af, af_inner_only = images.values()
# Scan away from label and chevron.
border_rows = [y for y in range(780, 940) if min(first.getpixel((1000, y))) > 95
               and max(first.getpixel((1000, y))) < 135]
toggle_mask = lambda pixel: min(pixel) >= 185
angles = [math.degrees(math.atan2(y + .5 - 1280, x + .5 - 720)) % 360
          for x, y in matching(timer, (500, 1050, 950, 1500), accent)]
# Require a complete horizontal edge to exclude unrelated grey in the live preview.
list_border = (118, 118, 118)
frame_rows = [y for y in range(360, 1000)
              if all(popup.getpixel((x, y)) == list_border for x in range(48, 1392))]
regular_descent = ImageFont.truetype(str(fonts / 'segoeui.ttf'), 60).getmetrics()[1]
title_descent = ImageFont.truetype(str(fonts / 'segoeuisl.ttf'), 94).getmetrics()[1]
# First combo follows the title, one label, a two-line description and the link.
new_combo_top = 164 + 168 + 80 + 80 + 112 + 142 + 50
old_combo_top_model = new_combo_top - 1 + title_descent + 3 * regular_descent
results = {
    'bbox_convention': '[x0,y0,x1,y1), koniec wyłączny',
    'windows': {
        'bar_top': compare.bar_top(timer, 'windows', 192),
        '20_0001_title_ink': bbox(first, (48, 70, 1200, 190), white),
        '20_0001_combo_vertical_border_rows_at_x1000': border_rows,
        '20_0001_link_accent_ink': bbox(first, (48, 500, 900, 640), accent),
        '20_0002_interval_off_track': bbox(second, (48, 1100, 224, 1190), toggle_mask),
        '20_0002_living_off_track': bbox(second, (48, 1420, 224, 1515), toggle_mask),
        '20_0002_description_gray_ink': bbox(second, (48, 820, 1300, 1060), colour((153, 153, 153))),
        '20_0006_popup_border': [48, min(frame_rows), 1392, max(frame_rows) + 1],
        '20_0006_selected_fill': bbox(popup, (48, 360, 1392, 1000), colour((54, 78, 170))),
        '20_0006_list_rgb': popup.getpixel((400, 400)),
        '20_0006_white_row_ink': [bbox(popup, (80, top, 630, top + 176), white)
                                   for top in (420, 596, 772)],
        '24_0041_accent_thumb_and_track': bbox(zoom, (0, 900, 150, 1650), accent),
        '24_0041_accent_rail_at_y1550': bbox(zoom, (60, 1550, 105, 1551), accent),
        '24_0041_accent_thumb_at_y1425': bbox(zoom, (0, 1425, 150, 1426), accent),
        '24_0042_accent_arc': bbox(timer, (500, 1050, 950, 1500), accent),
        '24_0042_accent_sweep_degrees': [round(min(angles), 2), round(max(angles), 2)],
        '24_0042_arc_stroke_at_3_oclock': bbox(timer, (870, 1280, 930, 1281), accent),
        '24_0026_af_outer_ink': bbox(af, (580, 460, 1040, 920), white),
        '24_0026_af_inner_ink': bbox(af, (775, 665, 860, 735), white),
        '24_0031_af_inner_ink': bbox(af_inner_only, (688, 1248, 752, 1312),
                                     lambda pixel: min(pixel) >= 170),
    },
    'model': {
        'android_bar_top_at_56_px': compare.bar_top(timer, 'android', 56),
        'host_font_descents_px': {'regular_60em': regular_descent, 'semilight_94em': title_descent},
        'combo_top_px_before_after': [old_combo_top_model, new_combo_top],
        'popup_top_px_before_after': [old_combo_top_model - 408, new_combo_top - 408],
        'popup_border_px_before_after': [0, 4],
        'popup_dimensions_px_before_after': [[1344, 592], [1344, 592]],
        'selected_row_y_px_before_after': [[old_combo_top_model - 24, old_combo_top_model + 152],
                                           [new_combo_top - 24, new_combo_top + 152]],
        'toggle_top_delta_px_before_after': [318 + regular_descent, 320],
        'combo_dimensions_px': [1344, 128],
        'toggle_track_dimensions_px': [176, 80],
        'zoom_track_px_and_thumb_px': [8, [96, 32]],
        'zoom_fade_ms': 300,
        'af_outer_px_and_inner_px': [404, 48],
        'af_lock_alpha_ms_and_expansion_ms': [50, 150],
        'timer_track_outer_diameter_px_and_stroke_px': [388, 28],
    }
}
print(json.dumps(results, indent=2, ensure_ascii=False))
