#!/usr/bin/env python3
"""Dekoduje DCC, Chromatix, próbki Windows VFE i LTM na lokalnym hoście."""
import csv
import hashlib
import importlib.util
import json
import struct
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORK = HERE.parents[1]
BASE = WORK / "camera-parity-20261113"
DCC = WORK / "local-resources/extracted/windows-camera-dsp/dcc"
ANDROID = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib"
GAMMA_SETS = (0x4234, 0x4E34, 0x5A34)  # Offsety od nagłówka, z 0x2818 Androida.
LTM_PROFILES = (
    "mot_imx230_snapshot", "mot_imx230_default_video", "mot_imx230_snapshot_night",
    "mot_imx230_video_4k", "mot_imx230_hfr_120", "mot_imx230_video_ihdr",
    "mot_imx230_video_ihdr_4k", "ov5693_snapshot", "ov5693_video",
)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def parse_dcc(data):
    if len(data) < 60 or struct.unpack_from(">II", data) != (31, len(data)):
        raise ValueError("Niepoprawny nagłówek DCC")
    count = struct.unpack_from("<I", data, 52)[0]
    start = 56 + count * 6
    end = len(data) - 4
    if start > end:
        raise ValueError("Katalog DCC wykracza poza plik")
    blocks = {}
    for pos in range(56, start, 6):
        kind, size = struct.unpack_from(">HI", data, pos)
        if kind in blocks or not 0 < size <= end - start:
            raise ValueError(f"Niepoprawny wpis DCC {kind:#x} przy {pos:#x}")
        blocks[kind] = (start, data[start:start + size])
        start += size
    if start != end:
        raise ValueError("DCC zawiera nieprzydzielone bajty")
    return blocks


def hardware_subblocks(data, origin):
    if len(data) < 4:
        raise ValueError("Brakuje nagłówka 0006")
    result = []
    position = 4
    while position < len(data):
        if len(data) - position < 4:
            raise ValueError("Ucięty nagłówek podbloku 0006")
        kind, size, version = struct.unpack_from("<BHB", data, position)
        if not 4 <= size <= len(data) - position:
            raise ValueError("Niepoprawna długość podbloku 0006")
        result.append(dict(type=kind, version=version, size=size, relative_offset=position,
                           file_offset=origin + position, sha256=sha(data[position:position + size])))
        position += size
    return result


def rgb_tables(data):
    return [tuple(struct.unpack_from("<512H", data, start + channel * 0x400) for channel in range(3))
            for start in GAMMA_SETS]


def downsample_android(values):
    if len(values) != 512 or any(not 0 <= n <= 16383 for n in values):
        raise ValueError("Oczekiwano 512 próbek 14-bitowych")
    samples = [n << 2 for n in values[::2]]
    for _ in range(2):
        # 0x2d38 i 0x2d58: lewy sąsiad po aktualizacji, prawy przed aktualizacją.
        for i in range(1, 255):
            samples[i] = (samples[i - 1] + samples[i + 1]) >> 1
    return [n >> 4 for n in samples]


def downsample_windows(values):
    if len(values) != 512 or any(not 0 <= n <= 16383 for n in values):
        raise ValueError("Oczekiwano 512 próbek 14-bitowych")
    samples = [n << 2 for n in values[::2]]
    for _ in range(2):
        # 0x52c34c i 0x52c398: oba sąsiednie punkty z poprzedniego bufora.
        samples = [values[0] << 2, *((a + b) >> 1 for a, b in zip(samples, samples[2:])),
                   values[-1] << 2]
    return [n >> 4 for n in samples]


def pack_vfe12(values):
    if len(values) != 256 or any(not 0 <= n <= 4095 for n in values):
        raise ValueError("Oczekiwano 256 próbek 12-bitowych")
    right = [*values[1:], 4096]
    return [((min(2047, max(-2048, b - a)) << 12) | a) & 0xFFFFFFFF
            for a, b in zip(values, right)]


def windows_temporal_reference(raw):
    if len(raw) != 1792:
        raise ValueError("Oczekiwano 256 bajtów i trzech kanałów po 256 uint16")
    mono = list(raw[:256])
    public = [n * 257 for n in mono]
    vfe = [n >> 4 for n in public]
    reference = struct.unpack_from("<768H", raw, 256)
    if tuple(vfe * 3) != reference:
        raise ValueError("Krzywa VFE nie odpowiada referencji Windows")
    return dict(nips8=mono, wb16=public, vfe12=vfe, dmi32=pack_vfe12(vfe))


def load_ltm():
    path = BASE / "full-plan/r01-ltm-tuning-20261123/decode_ltm.py"
    spec = importlib.util.spec_from_file_location("ltm_reference", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def block_inventory(filename):
    path = DCC / filename
    raw = path.read_bytes()
    blocks = parse_dcc(raw)
    start, hardware = blocks[6]
    return dict(file=str(path.relative_to(WORK)), sha256=sha(raw),
                blocks={f"{key:04x}": dict(offset=offset, size=len(chunk), sha256=sha(chunk))
                        for key, (offset, chunk) in blocks.items()},
                hardware_header=hardware[:4].hex(),
                hardware_subblocks=hardware_subblocks(hardware, start))


def windows_profiles(ltm):
    profiles = {}
    for sensor, filename in ltm.SENSORS.items():
        blob, source = ltm.sensor_data(sensor, filename)
        curves = rgb_tables(blob)
        profiles[sensor] = dict(source=source, curves_u14=curves,
                                curves_vfe12=[[downsample_windows(c) for c in triplet] for triplet in curves],
                                trigger_byte=blob[0x4210],
                                trigger_ranges=[struct.unpack_from("<2f2i", blob, off) for off in (0x4214, 0x4224)])
    return profiles


def android_profiles(ltm, reference):
    profiles = {}
    for profile in LTM_PROFILES:
        path = ANDROID / f"libchromatix_{profile}.so"
        binary = path.read_bytes()
        offset = ltm.elf_offset(binary, 0x4004, ltm.CHROMATIX_SIZE)
        blob = binary[offset:offset + ltm.CHROMATIX_SIZE]
        if blob[:2] != b"\x04\x03":
            raise ValueError(f"Niepoprawna wersja Chromatix {path}")
        curves = rgb_tables(blob)
        profiles[profile] = dict(file=str(path.relative_to(WORK)), sha256=sha(binary), offset=offset,
                                 ltm=ltm.tuning(blob, offset), curves_u14=curves,
                                 curves_vfe12=[[downsample_android(c) for c in triplet] for triplet in curves],
                                 equal_u14_counts=[[sum(a == b for a, b in zip(c, w))
                                                    for c, w in zip(triplet, win)]
                                                   for triplet, win in zip(curves, reference)])
    return profiles


def temporal_fixtures():
    folder = BASE / "gamma"
    manifest = json.loads((folder / "temporal-gamma-original-oracle.json").read_text())
    output = {}
    for sensor in manifest["sensors"]:
        name = sensor["sensor"]
        raw = (folder / f"{name}-temporal-gamma-expected.bin").read_bytes()
        if len(raw) != 1792 * len(sensor["frames"]) or sha(raw) != sensor["sha256"]:
            raise ValueError(f"Niezgodny pakiet referencyjny {name}")
        cases = []
        for index, frame in enumerate(sensor["frames"]):
            start = 1792 * index
            block = raw[start:start + 1792]
            if sha(block) != frame["sha256"]:
                raise ValueError(f"Niezgodna klatka {name}/{index}")
            cases.append({**frame, "offset": start, **windows_temporal_reference(block)})
        output[name] = cases
    return output


def capture_curves():
    source = BASE / "full-plan/r01-capture-tone-20261121/pairs.json"
    rows = json.loads(source.read_text())
    result = {}
    for row in rows:
        # Nazwy w archiwum zachowano po korekcie etykiet z 21.11.
        stages = {}
        for key, stage in (("preview", "arc_jpeg"), ("capture", "live_3a")):
            stages[stage] = {name.split("/")[-1]: value for name, value in row[key].items()}
        result[row["file"]] = stages
    return result


def serializer_data(inventory):
    parser = WORK / "windows-rear-camera-20261030/parser-port"
    result = {}
    for tag, filename in (("0006", "complete-parameters-0006"), ("fe9b", "complete-parameters-fe9b"),
                          ("fe9c", "parameters-fe9c")):
        d = json.loads((parser / f"{filename}.json").read_text())
        row = dict(source=str((parser / f"{filename}.json").relative_to(WORK)),
                   status=d.get("original_parser_status", d.get("parser_status")))
        if tag != "fe9c":
            if inventory["rear"]["blocks"][tag]["sha256"] != d["source_sha256"]:
                raise ValueError(f"Archiwum dekodera i DCC różnią się dla {tag}")
            block = next(x for x in d["components"] if x["object_offset"] == "0x510")
            row.update(runtime_offset=block["object_offset"], serializer=block["original_serializer_va"],
                       fields={x["name"]: x.get("values", x.get("value")) for x in block["fields"]})
        else:
            row["components"] = d["components"]
        result[tag] = row
    return result


def stock_fixtures(windows):
    result = {}
    folder = BASE / "gamma"
    manifest = json.loads((folder / "stock-gamma-original-oracle.json").read_text())
    for sensor in manifest["sensors"]:
        name = sensor["sensor"]
        raw = (folder / f"{name}-stock-gamma-expected.bin").read_bytes()
        cases = sensor["fixture_exposure_indices"]
        if sha(raw) != sensor["sha256"] or len(raw) != 4608 * len(cases):
            raise ValueError(f"Niezgodna referencja Chromatix {name}")
        result[name] = []
        for index, case in enumerate(cases):
            start = index * 4608
            samples = struct.unpack_from("<768H", raw, start)
            packed = struct.unpack_from("<768I", raw, start + 1536)
            rgb = [samples[i:i+256] for i in range(0, 768, 256)]
            if tuple(word for channel in rgb for word in pack_vfe12(channel)) != packed:
                raise ValueError(f"Packer Chromatix niezgodny dla {name}/{index}")
            exposure = case["index"]
            curves = windows[name]["curves_vfe12"]
            if exposure <= 118:
                first, last, fraction = 2, 2, 0.0
            elif exposure < 157:
                first, last, fraction = 2, 0, (exposure - 118) / (157 - 118)
            elif exposure <= 354:
                first, last, fraction = 0, 0, 0.0
            elif exposure < 394:
                first, last, fraction = 0, 1, (exposure - 354) / (394 - 354)
            else:
                first, last, fraction = 1, 1, 0.0
            single = lambda x: struct.unpack("<f", struct.pack("<f", x))[0]
            decoded = [[int(single(a + single((b - a) * single(fraction))) + 0.5)
                        for a, b in zip(x, y)] for x, y in zip(curves[first], curves[last])]
            result[name].append(dict(index=exposure, offset=start, vfe12=rgb,
                                     selector_diff_samples=sum(a != b for x, y in zip(rgb, decoded)
                                                               for a, b in zip(x, y))))

    return result


def write_csv(path, stock, android, temporal, captures):
    with path.open("w", newline="") as out:
        writer = csv.writer(out)
        writer.writerow(("source", "profile", "mode", "slot", "frame", "sample", "value"))
        for name, cases in stock.items():
            for row in cases:
                for slot, channel in enumerate(row["vfe12"]):
                    writer.writerows(("win_chromatix_vfe12", name, row["index"], slot, "", i, v)
                                     for i, v in enumerate(channel))
        for name, profile in android.items():
            for mode, triplet in enumerate(profile["curves_vfe12"]):
                for slot, channel in enumerate(triplet):
                    writer.writerows(("android_chromatix_vfe12", name, mode, slot, "", i, v)
                                     for i, v in enumerate(channel))
        for name, cases in temporal.items():
            for row in cases:
                writer.writerows(("win_temporal_vfe12", name, row["sequence"], 0, row["frame"], i, v)
                                 for i, v in enumerate(row["vfe12"]))

        for filename, stages in captures.items():
            for stage, fields in stages.items():
                for tag in ("GammaLUT", "ContrastLUTY", "ContrastLUTUV"):
                    writer.writerows((tag, filename, stage, 0, "", i, v)
                                     for i, v in enumerate(fields.get(tag, [])))


def main():
    ltm = load_ltm()
    windows = windows_profiles(ltm)
    android = android_profiles(ltm, windows["rear"]["curves_u14"])
    core = ltm.PE(ltm.CORE)
    lib = ANDROID / "libmmcamera_isp_ltm44.so"
    ltm_tables = ltm.lut_tables(core, lib.read_bytes())
    inventory = {sensor: block_inventory(filename)
                 for sensor, filename in (("rear", "0AEACA05.dcc"), ("front", "0A214000.dcc"))}
    stock, temporal, captures = stock_fixtures(windows), temporal_fixtures(), capture_curves()
    result = dict(dcc=inventory, dcc_serializer=serializer_data(inventory), win_chromatix=windows,
                  android_chromatix=android, win_static_vfe=stock, win_temporal=temporal,
                  ltm_luts=ltm_tables, captured_tone=captures)
    (HERE / "curves.json").write_text(json.dumps(result, ensure_ascii=False, separators=(",", ":"), allow_nan=False) + "\n")
    write_csv(HERE / "curves.csv", stock, android, temporal, captures)
    print(f"DCC {len(inventory)}, profile Androida {len(android)}, krzywe statyczne {sum(map(len, stock.values()))}, "
          f"próbki czasowe {sum(map(len, temporal.values()))}, pary JPEG/3A {len(captures)}")


if __name__ == "__main__":
    main()
