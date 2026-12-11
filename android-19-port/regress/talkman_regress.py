#!/usr/bin/env python3
"""Post-flash checks for LineageOS 19.1 on Lumia 950 (talkman)."""

import argparse
from collections import Counter
from functools import cached_property
import ipaddress
import json
import math
from pathlib import Path
import re
import subprocess
import sys
import time


PRIVATE_PATTERN = re.compile(
    r"(?i)[\w.+%'-]+(?:@|%40)[\w.-]+\.[a-z]{2,}"
    r"|(?<![0-9a-f])(?:[0-9a-f]{2}[:-]){5}[0-9a-f]{2}(?![0-9a-f])"
    r"|(?<![0-9a-f])(?:[0-9a-f]{4}\.){2}[0-9a-f]{4}(?![0-9a-f])"
    r"|(?<![0-9a-f])[0-9a-f]{12,16}(?![0-9a-f])"
    r"|(?<![\d.])(?:\d{1,3}\.){3}\d{1,3}(?![\d.])"
    r"|(?<![\w.])[-+]?\d{1,3}\.\d+\s*[,;/]\s*[-+]?\d{1,3}\.\d+(?![\d.])"
    r"|\d{9,}"
    r"|(?<!\w)\+(?:\d[ .()-]*){7,15}(?!\d)"
    r"|(?<!\w)\(?\d{2,4}\)?(?:[ .()-]+\d{2,4}){2,4}(?!\d)"
)
SENSITIVE_LINE = re.compile(
    r"(?i)\b(?:imei\d*|meid\d*|imsi|iccid|msisdn|serial(?:[ _-]?(?:number|no))?"
    r"|(?:ro(?:\.boot)?\.)serialno|e[ _-]?mail|m?b?ssid|mac(?:[ _-]?address)?"
    r"|(?:wifi|bluetooth)[ _-]?address|ip(?:v[46])?(?:[ _-]?address)?"
    r"|m?accounts?(?:[ _-]?name)?|user[ _-]?name|gps(?:[ _-]?(?:location|coordinates))?"
    r"|latitude|longitude|lat|lon|lng|phone(?:[ _-]?number)?|tel(?:ephone)?)"
    r"[\x22'\]]?\s*[:=]|\bAccount\s*\{|\b(?:GPS|coordinates)\s+[-+]?\d"
)
IPV6_CANDIDATE = re.compile(
    r"(?i)(?<![\w:])(?=[0-9a-f:]*:)[0-9a-f:]+(?:%[\w.-]+)?(?![\w:])"
)


def private_text(text, serial):
    if serial and serial.casefold() in text.casefold():
        return True
    if SENSITIVE_LINE.search(text) or PRIVATE_PATTERN.search(text):
        return True
    for match in IPV6_CANDIDATE.finditer(text):
        address = match.group().split("%", 1)[0]
        if address.count(":") >= 2:
            try:
                ipaddress.IPv6Address(address)
            except ValueError:
                continue
            return True
    return False


def scrub_value(value, serial):
    """Filter typed report data after projecting it from the device output."""
    if isinstance(value, dict):
        return {key: scrub_value(item, serial) for key, item in value.items()
                if not private_text(key, serial)}
    if isinstance(value, list):
        return [scrub_value(item, serial) for item in value]
    if isinstance(value, str) and private_text(value, serial):
        return None
    if type(value) is int and abs(value) >= 10**8:
        return None
    return value


def match_value(pattern, text, flags=0):
    match = re.search(pattern, text, flags)
    return match.group(1) if match else None


def is_root(text):
    return bool(re.match(r"\s*uid=0(?:\(|\s|$)", text))


def parse_uptime(text):
    value = match_value(r"^\s*([0-9]{1,8}(?:\.[0-9]{1,9})?)(?:\s|$)", text)
    if value is None:
        return None
    return float(value)


def init_seconds(text):
    text = text.strip()
    return int(text) / 1e9 if re.fullmatch(r"\d{1,19}", text) else None


def parse_tombstones(text, boot_epoch):
    groups = Counter()
    unattributed = 0
    for line in text.splitlines():
        epoch, sep, content = line.partition("\t")
        if not sep or not re.fullmatch(r"[0-9]{1,11}", epoch):
            raise AdbError("Nieprawidłowy format spisu tombstones.")
        if int(epoch) < math.floor(boot_epoch):
            continue
        cmd = match_value(r"^Cmdline:\s*([a-zA-Z0-9_./:@+-]+)(?:\s|$)", content)
        if cmd:
            groups[cmd] += 1
        else:
            unattributed += 1
    return dict(groups), unattributed


def parse_services(services):
    expected_stopped = {"vendor.configstore-hal", "vendor.cnd", "cnd"}
    restarting = sorted(name for name in services if services[name] == "restarting")
    stopped = sorted(name for name in services
                     if (name.startswith("vendor.") or name == "cnd") and services[name] == "stopped")
    return restarting, stopped, [name for name in stopped if name not in expected_stopped]


def log_entries(text, boot_epoch):
    """Return (epoch, logger PID, priority, tag, message) for this boot."""
    pattern = re.compile(r"^\s*([0-9]{9,11}(?:\.[0-9]{1,9})?)\s+([0-9]{1,10})\s+[0-9]{1,10}\s+([VDIWEFAS])\s+([^:]+):\s*(.*)")
    entries = []
    for line in text.splitlines():
        match = pattern.match(line)
        if match and float(match[1]) >= boot_epoch:
            entries.append((float(match[1]), int(match[2]), match[3], match[4].strip(), match[5]))
    return entries


def avc_keys(lines):
    for line in lines:
        if not re.search(r"\bavc:\s+denied\b", line):
            continue
        fields = dict(re.findall(r"\b(scontext|tcontext|tclass)=([^\s]+)", line))
        yield " ".join(fields.get(field, "?") for field in ("scontext", "tcontext", "tclass"))


def avc_groups(lines):
    return dict(Counter(avc_keys(lines)))


AVC_GROUP = re.compile(
    r"(?:u:[a-z_]+:[a-z0-9_]+:s\d+(?::c\d+(?:[.,]c\d+)*)?|\?) "
    r"(?:u:[a-z_]+:[a-z0-9_]+:s\d+(?::c\d+(?:[.,]c\d+)*)?|\?) "
    r"(?:[a-z_][a-z0-9_]*|\?)"
)


def safe_avc_groups(groups, serial):
    return {key: n for key, n in groups.items()
            if AVC_GROUP.fullmatch(key) and not private_text(key, serial)
            and type(n) is int and n > 0}


def new_avc_groups(sources, previous):
    if not previous or previous["status"] not in {"PASS", "WARN"}:
        return None
    old = previous.get("value", {})
    old_groups = old.get("groups")
    if old_groups is None:
        return None
    if "by_source" not in old:  # Older reports may contain only aggregate counts.
        comparable = [groups for groups in sources.values() if groups is not None]
    else:
        comparable = [groups for source, groups in sources.items()
                      if groups is not None and old["by_source"].get(source) is not None]
    return sorted(set().union(*comparable) - old_groups.keys()) if comparable else None


def parse_subsystems(text):
    return dict(re.findall(r"^(modem|adsp|AR6320)[ \t]+([A-Za-z0-9_-]+)[ \t]*$", text, re.M))


def fifo_count(text):
    return len(re.findall(r"^[ \t]*policy[ \t]*:[ \t]*1[ \t]*$", text, re.M))


def has_cpuacct(text):
    for line in text.splitlines():
        fields = line.split()
        if (len(fields) >= 4 and fields[1] == "/acct"
                and (fields[2] == "cpuacct" or
                     (fields[2] == "cgroup" and "cpuacct" in fields[3].split(",")))):
            return True
    return False


def parse_colour(text):
    calibration = match_value(r"\bcalibration\s*:\s*(true|false)\b", text, re.I)
    lines = text.expandtabs().splitlines()
    available = None
    for index, line in enumerate(lines):
        heading = re.match(r"^(\s*)Reduce bright colors\b\s*:?\s*(.*)$", line, re.I)
        if not heading:
            continue
        section = [heading[2]]
        in_lumia = False
        for entry in lines[index + 1:]:
            # talkman: ColorDisplayService prints the Lumia colour profile block (heading at
            # column 0, then Available/State/Matrix rows) inside this section, before the
            # Reduce bright colors fields.
            if re.match(r"^\s*Lumia color profile:", entry, re.I):
                in_lumia = True
                continue
            if in_lumia and re.match(r"^\s+(?:Available|State|Matrix rows):", entry):
                continue
            in_lumia = False
            if entry.strip() and len(entry) - len(entry.lstrip()) <= len(heading[1]):
                break
            section.append(entry)
        section = "\n".join(section)
        if re.search(r"\bNot available\b", section, re.I):
            available = False
        elif re.search(r"\b(?:Is)?Activated:[ \t]*(?:true|false)\b", section, re.I):
            available = True
        break
    return (None if calibration is None else calibration.lower() == "true"), available


def parse_matrix(text):
    numbers = re.sub(r"^[ \t]*[rgb]:", "", text, flags=re.M).split()
    if len(numbers) != 9 or any(
        not re.fullmatch(r"[-+]?(?:0[xX][0-9a-fA-F]{1,8}|[0-9]{1,10}(?:\.[0-9]{1,12})?)", n)
        for n in numbers
    ):
        return None
    return [
        int(number, 16) if "x" in number.lower()
        else float(number) if "." in number else int(number)
        for number in numbers
    ]


FRAME_KEYS = ("totalFrames", "missedFrames", "clientCompositionFrames")


def parse_timestats(text):
    global_stats = re.split(r"^[ \t]*layerName[ \t]*=", text, maxsplit=1, flags=re.M)[0]
    counts = {}
    for key in ("statsStart", *FRAME_KEYS):
        values = re.findall(rf"^[ \t]*{key}[ \t]*=[ \t]*([0-9]{{1,19}})[ \t]*$",
                            global_stats, re.M)
        if len(values) != 1:
            return None
        counts[key] = int(values[0])
    return counts


def frame_delta(first, last):
    if not first["statsStart"] or first["statsStart"] != last["statsStart"]:
        return None
    counts = {key: last[key] - first[key] for key in FRAME_KEYS}
    total = counts["totalFrames"]
    # Misses are counted during invalidate, even when no composition follows.
    if not 0 <= counts["clientCompositionFrames"] <= total or counts["missedFrames"] < 0:
        return None
    return {
        **counts,
        "missed_pct": round(counts["missedFrames"] * 100 / total, 2) if total else None,
        "client_pct": round(counts["clientCompositionFrames"] * 100 / total, 2) if total else None,
    }


def bluetooth_state(text):
    state = match_value(r"^[ \t]*(?:state|mState)[ \t]*[:=][ \t]*((?:BLE_)?(?:ON|TURNING_ON|TURNING_OFF)|OFF)[ \t]*$",
                        text, re.M | re.I)
    if state:
        return {"ON": "ENABLED", "OFF": "DISABLED"}.get(state.upper(), state.upper())
    enabled = match_value(r"^\s*(?:enabled|mEnable)\s*[:=]\s*(true|false)\s*$", text, re.M | re.I)
    return {"true": "ENABLED", "false": "DISABLED"}.get(enabled.lower()) if enabled else None


BLUETOOTH_PACKAGE = re.compile(r"(?<![\w.])com\.android\.bluetooth(?=[:\s,>)]|$)")


def bluetooth_crashes(entries):
    """Attribute Check failed lines to the same crash logger and report block."""
    target = {}
    crashes = []
    for entry in entries:
        epoch, pid, _, tag, message = entry
        logger = (pid, tag)
        identity = re.search(r"(?:^|\s)(?:Cmdline:|Process:|>>>)[ \t]*(\S+)", message)
        if tag in {"DEBUG", "AndroidRuntime", "libc"}:
            if identity or re.search(r"^\*\*\* \*\*\*|^FATAL EXCEPTION", message):
                target.pop(logger, None)
            if identity and BLUETOOTH_PACKAGE.match(identity[1]):
                target[logger] = epoch
        if entry[2] in {"E", "F", "A"} and re.search(r"\bCheck failed\b", message, re.I):
            direct = BLUETOOTH_PACKAGE.match(message) and tag in {"DEBUG", "AndroidRuntime", "libc"}
            if direct or (logger in target and 0 <= epoch - target[logger] <= 10):
                crashes.append(entry)
    return crashes


def nfc_states(text):
    matches = re.findall(r"^[ \t]*mState[ \t]*[:=][ \t]*"
                         r"([1-4]|ON|OFF|TURNING[ _]+(?:ON|OFF))[ \t]*$", text, re.I | re.M)
    return sorted({re.sub(r"[ _]+", "_", state.upper()) for state in matches})


def wifi_metrics(text):
    info = match_value(r"^[ \t]*mWifiInfo\b([^\r\n]*)", text, re.M) or ""
    # WifiInfo prints SSIDs with unescaped quotes. Find the delimiter after the SSID.
    _, _, text = info.rpartition(", BSSID:")
    fields = {
        "rssi_dbm": r"\bRSSI\s*[:=]\s*(-?[0-9]{1,3})(?=\s*(?:,|$))",
        "link_mbps": r"(?<!Tx )(?<!Rx )(?<!supported )\bLink speed\s*[:=]\s*(-?[0-9]{1,5})\s*Mbps\b",
        "frequency_mhz": r"\bFrequency\s*[:=]\s*([0-9]{1,5})\s*MHz\b",
    }
    return {
        key: int(value) for key, pattern in fields.items()
        if (value := match_value(pattern, text, re.I)) is not None
    }


def ra_filter(text):
    values = re.findall(r"^[ \t]*gRAFilterEnable[ \t]*=([^\r\n]*)", text, re.M)
    return int(values[0].strip()) if len(values) == 1 and values[0].strip() in {"0", "1"} else None


DRM_EXPECTED = {
    "android.hardware.drm@1.4::IDrmFactory/clearkey",
    "android.hardware.drm@1.0::IDrmFactory/default",
}


def drm_factories(text):
    pattern = r"\bandroid\.hardware\.drm@\d+\.\d+::IDrmFactory/[\w.-]+"
    return sorted(set(re.findall(pattern, text)))


def thermal_lockups(entries):
    return [
        entry for entry in entries
        if re.search(r"\bthermal[-_ ]?engine\b", " ".join(entry[3:]), re.I)
        and re.search(r"\blockup\b", entry[4], re.I)
    ]


def thermal_zones(text):
    return {
        name: int(temp)
        for name, temp in re.findall(r"^(msm_therm|tsens[\w-]*)[ \t]+(-?[0-9]{1,7})[ \t]*$", text, re.M)
    }


def battery_metrics(text):
    fields = {"level": "level", "temperature": "temperature_tenths_c"}
    return {
        fields[key]: int(value)
        for key, value in re.findall(r"^\s*(level|temperature):[ \t]*(-?[0-9]{1,4})[ \t]*$", text, re.M)
    }


STORAGE_PATHS = ("/data", "/system", "/vendor")
STORAGE = """
for path in /data /system /vendor; do
    printf '%s\\n' "$path"
    df -h "$path" || exit 1
done
"""


def storage_rows(text):
    rows = []
    mount = None
    for line in text.splitlines():
        if line in STORAGE_PATHS:
            mount = line
            continue
        fields = line.split()
        if mount is None or len(fields) != 6:
            continue
        _, size, used, available, pct, _ = fields
        if (all(re.fullmatch(r"[0-9]{1,7}(?:\.[0-9]{1,2})?[KMGTPE]?", n)
                for n in (size, used, available)) and re.fullmatch(r"[0-9]{1,3}%", pct)):
            rows.append({"mount": mount, "size": size, "used": used,
                         "available": available, "used_pct": int(pct[:-1])})
            mount = None
    return rows


INIT_STATES = {"running", "stopped", "restarting", "stopping"}
SIM_STATES = {"ABSENT", "UNKNOWN", "READY", "PIN_REQUIRED", "PUK_REQUIRED", "NETWORK_LOCKED",
              "NOT_READY", "PERM_DISABLED", "CARD_IO_ERROR", "CARD_RESTRICTED", "LOADED", "PRESENT"}


def init_state(value):
    return value if value in INIT_STATES else None


def camera_setting(value):
    return value if re.fullmatch(r"[+-]?[0-9]{1,6}|true|false|on|off|yes|no|y|n|", value, re.I) else None


STATUSES = {"PASS", "WARN", "FAIL", "SKIP"}


def index_baseline(document, serial=""):
    if not isinstance(document, dict) or not isinstance(document.get("checks"), list):
        raise ValueError("Nieprawidłowy format pliku bazowego.")
    indexed = {}
    seen = set()
    for row in document["checks"]:
        if (not isinstance(row, dict) or not isinstance(row.get("name"), str)
                or not isinstance(row.get("status"), str) or row["status"] not in STATUSES
                or row["name"] in seen):
            raise ValueError("Nieprawidłowy wiersz raportu bazowego.")
        name = row["name"]
        seen.add(name)
        if name not in CHECKS:
            continue
        old = {"status": row["status"]}
        value = row.get("value")
        if name == "selinux" and isinstance(value, dict) and isinstance(value.get("groups"), dict):
            groups = safe_avc_groups(value["groups"], serial)
            # If sanitization removed entries we cannot treat their absence as evidence.
            if len(groups) == len(value["groups"]):
                old["value"] = {"groups": groups}
                sources = value.get("by_source")
                if isinstance(sources, dict):
                    old["value"]["by_source"] = {
                        source: safe_avc_groups(sources[source], serial)
                        if isinstance(sources.get(source), dict) else None
                        for source in ("dmesg", "logcat")
                    }
        indexed[name] = old
    if not indexed:
        raise ValueError("Raport bazowy nie zawiera rozpoznanych kontroli.")
    return indexed


def compare_baseline(rows, previous):
    compared = []
    for row in rows:
        old = previous.get(row["name"])
        regression = bool(old and (old["status"], row["status"]) in
                          {("PASS", "WARN"), ("PASS", "FAIL"), ("WARN", "FAIL")})
        compared.append({**row, "baseline": {"status": old["status"]} if old else None, "regression": regression})
    return compared


def render_markdown(rows, has_baseline):
    def cell(value):
        if value is None:
            return "—"
        if not isinstance(value, str):
            value = json.dumps(value, ensure_ascii=False, sort_keys=True)
        return value.replace("|", r"\|").replace("<", "&lt;").replace("\n", "<br>")

    headings = ["Kontrola", "Status", "Wartość", "Oczekiwane", "Dane"]
    if has_baseline:
        headings.append("Wynik bazowy i zmiana")
    table = ["# Kontrola Lumia 950 po flashowaniu", "",
             "| " + " | ".join(headings) + " |",
             "| " + " | ".join("---" for _ in headings) + " |"]
    for row in rows:
        fields = [cell(row[key]) for key in ("name", "status", "value", "expected", "evidence")]
        if has_baseline:
            old = row["baseline"]
            comparison = f'{old["status"]} → {row["status"]}' if old else "—"
            fields.append(comparison + (" **REGRESJA**" if row["regression"] else ""))
        table.append("| " + " | ".join(fields) + " |")
    return "\n".join(table) + "\n"


CAMERA_PACKAGE = "org.lineageos.lumiacamera"
CAMERA_VERSION = 9652
CAMERA_SERVICES = (
    "talkman-icarosd", "talkman-stock-awb-rear", "talkman-stock-awb-front",
    "talkman-stock-af", "talkman-stock-lsc", "talkman-stock-front-lsc",
)
CAMERA_PROP_PREFIX = "persist.camera.talkman."
# PersistentProperties protobuf from rom-current-20261124/phone-20261120.
# Empty stored values and an absent live property both read as empty via getprop.
CAMERA_18_1 = {
    "persist.camera.talkman.ackdiag": "",
    "persist.camera.talkman.aecdiag": "0",
    "persist.camera.talkman.aecprobe": "0",
    "persist.camera.talkman.afdiag": "0",
    "persist.camera.talkman.afrgbcap": "",
    "persist.camera.talkman.arcawb": "0",
    "persist.camera.talkman.arcdump": "0",
    "persist.camera.talkman.bracketing": "1",
    "persist.camera.talkman.flash": "",
    "persist.camera.talkman.framediag": "0",
    "persist.camera.talkman.fullraw": "1",
    "persist.camera.talkman.fullwbcap": "",
    "persist.camera.talkman.gammacap": "0",
    "persist.camera.talkman.gammadiag": "0",
    "persist.camera.talkman.ispackdiag": "0",
    "persist.camera.talkman.ispgaincap": "0",
    "persist.camera.talkman.longexp": "1",
    "persist.camera.talkman.lscdiag": "0",
    "persist.camera.talkman.nativehal1": "1",
    "persist.camera.talkman.ownercolor": "1",
    "persist.camera.talkman.wincolor": "1",
    "persist.camera.talkman.windiag": "0",
    "persist.camera.talkman.windowsae": "2",
    "persist.camera.talkman.windowsaf": "1",
    "persist.camera.talkman.windowsarc": "1",
    "persist.camera.talkman.windowsawb": "1",
    "persist.camera.talkman.windowscaf": "",
    "persist.camera.talkman.windowsdng": "1",
    "persist.camera.talkman.windowsgeometry": "1",
    "persist.camera.talkman.winfrontlsc": "1",
    "persist.camera.talkman.wingamma": "1",
    "persist.camera.talkman.winlinear": "1",
    "persist.camera.talkman.winlsc": "1",
}

CAMERA_AB = (
    *(CAMERA_PROP_PREFIX + name for name in ("afhpf", "afframe", "detail", "wingammabase", "winltm")),
    *("persist.debug.lumia." + name for name in ("af_wait", "flash_guard", "arc_window", "arc_zoom")),
    "debug.stagefright.talkmanavc",
)


def parse_properties(text):
    return dict(re.findall(r"^\[([\w.-]+)\]:[ \t]*\[(.*)\]$", text, re.M))


def camera_count(text):
    count = match_value(r"^[ \t]*Number of camera devices:[ \t]*([0-9]{1,3})[ \t]*$", text, re.M)
    return int(count) if count is not None else None


def camera_package(dump, paths):
    active = re.split(r"^[ \t]*(?:Hidden|Disabled) system packages:", dump,
                      maxsplit=1, flags=re.M)[0]
    version = match_value(r"^[ \t]*versionCode=([0-9]{1,10})(?=[ \t]|$)", active, re.M)
    apk = match_value(
        r"^package:(/(?:data/app|system(?:_ext)?/(?:priv-)?app|product/(?:priv-)?app"
        r"|vendor/(?:priv-)?app))/[^\r\n]+\.apk$", paths, re.M)
    return {"versionCode": int(version) if version is not None else None, "apk": apk}


CHECKS = {
    "build": "informacja",
    "boot_time": "sys.boot_completed=1 oraz czas telefonu i uptime",
    "tombstones": "0 nowych plików",
    "crash_loops": "brak restarting i nieoczekiwanych usług vendor.* w stopped",
    "selinux": "brak nowych grup AVC względem wyniku bazowego",
    "modem": "modem, adsp i AR6320 (Wi-Fi) ONLINE",
    "ril": "baseband ustawiony i vendor.ril-daemon running",
    "surfaceflinger_fifo": "co najmniej 1 wątek SCHED_FIFO",
    "acct": "cpuacct na /acct i co najmniej jeden katalog uid_<numer>",
    "colour": "calibration: true, niezerowa macierz PCC, format twos jeśli dostępny",
    "composition": "client composition ≤ 50%",
    "bluetooth": "brak awarii Check failed w com.android.bluetooth",
    "nfc": "informacja",
    "wifi": "gRAFilterEnable=1",
    "drm": "ClearKey 1.4 i default 1.0 obecne, usługa ClearKey running",
    "thermal": "thermal-engine running i mniej niż 2 wpisy lockup",
    "cpuidle_power": "sleep_disabled=N",
    "reduce_bright_colors": "funkcja dostępna",
    "storage": "informacja",
    "camera_count": "2 urządzenia w CameraService",
    "camera_package": f"Aparat Lumia {CAMERA_VERSION} lub nowszy i katalog instalacji APK",
    "camera_services": "usługi ARC, AWB, AF i LSC w stanie running",
    "camera_props": "wartości właściwości aparatu zgodne z migawką 18.1",
    "camera_ab": "przełączniki v16 wyłączone lub dozwolone przez --expect-ab",
}


class AdbError(Exception):
    pass


class DeviceUnavailable(AdbError):
    pass


def adb(serial, command, timeout=30):
    """The sole boundary for issuing device commands."""
    try:
        result = subprocess.run(
            ["adb", "-s", serial, "shell", command], capture_output=True,
            text=True, encoding="utf-8", errors="replace", timeout=timeout,
        )
    except OSError:
        raise DeviceUnavailable("Nie można uruchomić adb.") from None
    if result.returncode:
        if re.search(
            r"(?im)^\s*(?:adb(?:\.exe)?:\s*(?:error:\s*)?|error:\s*)"
            r"(?:device (?:['\x22][^\r\n]*?['\x22] )?(?:not found|offline|unauthorized)"
            r"|no devices/emulators found|more than one device|no permissions"
            r"|(?:connection )?closed|protocol fault|failed to (?:get feature set|connect)"
            r"|cannot connect to daemon|cannot connect to adb server|could not install \*smartsocket\*)"
            r"(?:\b|$)",
            result.stderr,
        ):
            raise DeviceUnavailable("ADB nie ma dostępu do wybranego telefonu.")
        raise AdbError("Polecenie adb shell zakończyło się błędem.")
    if command.startswith("dumpsys ") and re.search(
        r"(?m)^[ \t]*(?:\*{3} SERVICE .*? DUMP TIMEOUT|Error dumping service"
        r"|Can't find service:|Permission Denial:)", result.stdout + "\n" + result.stderr
    ):
        raise AdbError("Nie udało się odczytać danych usługi przez dumpsys.")
    return result.stdout


def check_row(name, status, value, evidence):
    return {"name": name, "status": status, "value": value,
            "expected": CHECKS[name], "evidence": evidence}


TOMBSTONES = """
[ -d /data/tombstones ] && [ -r /data/tombstones ] && [ -x /data/tombstones ] || exit 1
for f in /data/tombstones/tombstone_*; do
    [ -f "$f" ] || continue
    case "$f" in *.pb) continue ;; esac
    mtime=$(stat -c %Y "$f") || exit 1
    printf '%s\\t' "$mtime"
    grep -m 1 '^Cmdline:' "$f" || {
        [ "$?" -eq 1 ] || exit 1
        printf '\\n'
    }
done
"""
SUBSYSTEMS = """
for d in /sys/bus/msm_subsys/devices/*; do
    [ -r "$d/name" ] || continue
    name=$(cat "$d/name") || exit 1
    printf '%s\\t' "$name"
    cat "$d/state" || exit 1
done
"""
SCHEDULERS = """
for pid in $(pidof surfaceflinger); do
    for file in /proc/"$pid"/task/*/sched; do
        [ -r "$file" ] || continue
        grep -E '^[[:space:]]*policy[[:space:]]*:' "$file"
    done
done
"""
ACCT_DIRS = """
[ -d /acct ] && [ -r /acct ] && [ -x /acct ] || exit 1
count=0
for path in /acct/uid_*; do
    case "${path#/acct/uid_}" in
        ''|*[!0-9]*) continue ;;
    esac
    [ -d "$path" ] && count=$((count + 1))
done
printf '%s\\n' "$count"
"""


THERMAL_ZONES = """
for d in /sys/class/thermal/thermal_zone*; do
    [ -r "$d/type" ] || continue
    name=$(cat "$d/type") || continue
    case "$name" in
        msm_therm|tsens*)
            temp=$(cat "$d/temp") || continue
            printf '%s\\t%s\\n' "$name" "$temp"
            ;;
    esac
done
"""


class Host:
    def __init__(self, serial, previous=None, expect_ab=False):
        self.serial = serial
        self.previous = previous or {}
        self.expect_ab = expect_ab
        self.root = False
        self.boot_epoch = None
        self.wait_seconds = None
        self.boot_probe_timeout = False

    def read(self, command, timeout=30):
        return adb(self.serial, command, timeout)

    def prop(self, key, timeout=30):
        return self.read("getprop " + key, timeout).strip()

    def wait_for_boot(self, seconds):
        start = time.monotonic()
        deadline = start + seconds
        while (remaining := deadline - time.monotonic()) > 0:
            try:
                if (self.prop("sys.boot_completed", min(30, remaining)) == "1"
                        and time.monotonic() <= deadline):
                    self.wait_seconds = round(time.monotonic() - start, 2)
                    return True
            except subprocess.TimeoutExpired:
                self.boot_probe_timeout = True
            time.sleep(max(0, min(1, deadline - time.monotonic())))
        return False

    def run(self, name):
        try:
            status, value, evidence = getattr(self, name)()
        except subprocess.TimeoutExpired:
            status, value, evidence = "FAIL", None, "timeout"
        except DeviceUnavailable:
            raise
        except AdbError as exc:
            status, value, evidence = "FAIL", None, str(exc)
        return check_row(name, status, scrub_value(value, self.serial), evidence)

    @cached_property
    def current_logs(self):
        output = self.read("logcat -d -b all -v threadtime -v epoch")
        entries = log_entries(output, -math.inf)
        if not entries:
            raise AdbError("Brak rozpoznanych wpisów logcat.")
        return [entry for entry in entries if entry[0] >= self.boot_epoch]

    @cached_property
    def colour_display(self):
        return parse_colour(self.read("dumpsys color_display"))

    def build(self):
        value = {key: self.prop(key) for key in (
            "ro.build.fingerprint", "ro.build.date", "ro.lineage.version")}
        formats = {
            "ro.build.fingerprint": r"[\w.-]+/[\w.-]+/[\w.-]+:[\w.]+/[\w.-]+/[\w.-]+:[\w.-]+/[\w.-]+",
            "ro.build.date": r"[A-Z][a-z]{2} [A-Z][a-z]{2} +[0-9]{1,2} [0-9]{2}:[0-9]{2}:[0-9]{2} [A-Z]{2,5} [0-9]{4}",
            "ro.lineage.version": r"[0-9]+\.[0-9]+-[\w.-]+",
        }
        value = {key: item if re.fullmatch(formats[key], item, re.ASCII) else None
                 for key, item in value.items()}
        return ("PASS" if all(value.values()) else "WARN"), value, "Właściwości kompilacji"

    def boot_time(self):
        identity_timeout = False
        try:
            self.root = is_root(self.read("id"))
        except subprocess.TimeoutExpired:
            identity_timeout = True
        except DeviceUnavailable:
            raise
        except AdbError:
            pass
        clock, _, uptime_line = self.read("date +%s.%N && cat /proc/uptime").partition("\n")
        uptime = parse_uptime(uptime_line)
        if uptime is not None and re.fullmatch(r"[0-9]{9,11}\.[0-9]{1,9}", clock):
            self.boot_epoch = float(clock) - uptime
        init = init_seconds(self.prop("ro.boottime.init"))
        value = {"uptime_s": uptime, "init_s_since_boot": init,
                 "wait_for_boot_completed_s": self.wait_seconds, "root": self.root}
        if identity_timeout:
            return "FAIL", value, "timeout"
        if self.boot_epoch is None:
            return "FAIL", value, "Brak prawidłowego czasu telefonu lub uptime"
        return "PASS", value, "Czas od startu i czas oczekiwania hosta"

    def tombstones(self):
        if not self.root:
            return "SKIP", None, "Wymaga uid 0"
        if self.boot_epoch is None:
            return "SKIP", None, "Brak czasu startu"
        groups, unknown = parse_tombstones(self.read(TOMBSTONES), self.boot_epoch)
        total = sum(groups.values()) + unknown
        status = "FAIL" if max(groups.values(), default=0) >= 3 else "WARN" if total else "PASS"
        groups = {cmd: count for cmd, count in groups.items()
                  if not private_text(cmd, self.serial) and re.fullmatch(r"(?:/(?:system|vendor)/bin/(?:hw/)?[\w.-]+|"
                                  r"(?:com\.android|org\.lineageos)\.[\w.:]+)", cmd)}
        unknown = total - sum(groups.values())
        return status, {"total": total, "by_process": groups, "unattributed": unknown}, "Pliki od startu"

    def crash_loops(self):
        services = {key[len("init.svc."):]: value for key, value in self.properties.items()
                    if key.startswith("init.svc.") and value in INIT_STATES}
        if not services:
            return "FAIL", None, "Brak stanów usług init"
        restarting, stopped, unexpected = parse_services(services)
        status = "FAIL" if restarting else "WARN" if unexpected else "PASS"
        value = {"restarting": restarting, "stopped_vendor": stopped, "unexpected_stopped": unexpected}
        return status, value, "Stany usług init"

    def selinux(self):
        name = "selinux"
        mode = self.read("getenforce").strip()
        kernel = self.read("dmesg").splitlines() if self.root else None
        logs = [entry[4] for entry in self.current_logs] if self.boot_epoch is not None else None
        by_source = {
            source: safe_avc_groups(avc_groups(lines), self.serial) if lines is not None else None
            for source, lines in (("dmesg", kernel), ("logcat", logs))
        }
        groups = Counter(by_source["dmesg"] or {})
        groups.update(by_source["logcat"] or {})
        previous = self.previous.get(name)
        new = new_avc_groups(by_source, previous)
        value = {"mode": mode if mode in {"Enforcing", "Permissive", "Disabled"} else None,
                 "groups": dict(groups), "total": sum(groups.values()),
                 "by_source": by_source, "new_groups": new}
        if value["mode"] is None:
            return "FAIL", value, "Brak poprawnego trybu SELinux"
        if self.boot_epoch is None:
            return "SKIP", value, "Bez czasu startu pominięto logcat"
        if previous is not None and new is None:
            return "SKIP", value, "Brak porównywalnych danych AVC w bazie"
        if new:
            return "WARN", value, "Nowe grupy AVC we wspólnych źródłach"
        old_sources = previous.get("value", {}).get("by_source", {}) if previous else {}
        if any(groups is not None and by_source[source] is None for source, groups in old_sources.items()):
            return "SKIP", value, "Część źródeł AVC z bazy jest niedostępna"
        return "PASS", value, "Grupy AVC" if new is not None else "Grupy AVC bez wyniku bazowego"

    def modem(self):
        states = parse_subsystems(self.read(SUBSYSTEMS))
        ok = all(states.get(key) == "ONLINE" for key in ("modem", "adsp", "AR6320"))
        return "PASS" if ok else "FAIL", states, "Stany podsystemów w sysfs"

    def ril(self):
        baseband = self.prop("gsm.version.baseband")
        service = self.prop("init.svc.vendor.ril-daemon")
        sim = self.prop("gsm.sim.state")
        available = bool(baseband) and baseband.lower() not in {"unknown", "none", "n/a", "null"}
        value = {"baseband": available, "service": init_state(service),
                 "sim_state": [state for state in sim.split(",") if state in SIM_STATES]}
        return "PASS" if available and service == "running" else "FAIL", value, "Status RIL i SIM"

    def surfaceflinger_fifo(self):
        if not self.root:
            return "SKIP", None, "Odczyt harmonogramu SurfaceFlingera wymaga uid 0"
        count = fifo_count(self.read(SCHEDULERS))
        return "PASS" if count else "FAIL", count, "Wątki z policy=1"

    def acct(self):
        mounts = self.read("cat /proc/mounts")
        count = self.read(ACCT_DIRS).strip()
        value = {"cpuacct": has_cpuacct(mounts), "uid_dirs": int(count) if re.fullmatch(r"[0-9]{1,7}", count) else 0}
        return "PASS" if value["cpuacct"] and value["uid_dirs"] else "FAIL", value, "Montowanie i liczba wpisów"

    def colour(self):
        calibration, _ = self.colour_display
        matrix = parse_matrix(self.read("cat /sys/class/graphics/fb0/pcc_matrix"))
        fmt = self.read(
            "if [ -e /sys/class/graphics/fb0/pcc_format ]; then "
            "cat /sys/class/graphics/fb0/pcc_format; else printf 'ABSENT\\n'; fi",
        ).strip()
        value = {"calibration": calibration, "pcc_matrix": matrix,
                 "pcc_format": fmt if fmt == "twos" else None}
        ok = calibration is True and matrix is not None and any(matrix) and fmt in {"twos", "ABSENT"}
        return "PASS" if ok else "FAIL", value, "Kalibracja i odczyt PCC"

    def composition(self):
        command = "dumpsys SurfaceFlinger --timestats -dump -maxlayers 0"
        first_dump = self.read(command, 40)
        if not first_dump.strip():
            return "SKIP", None, "TimeStats nie udostępnia liczników"
        first = parse_timestats(first_dump)
        if first is None:
            return "FAIL", None, "Brak globalnych liczników TimeStats"
        time.sleep(10)
        last = parse_timestats(self.read(command, 40))
        value = frame_delta(first, last) if last is not None else None
        if value is None:
            return "FAIL", None, "Niespójne liczniki TimeStats w próbie 10 s"
        if not value["totalFrames"]:
            return "WARN", value, "Brak klatek w próbie 10 s"
        warn = value["clientCompositionFrames"] * 2 > value["totalFrames"]
        return "WARN" if warn else "PASS", value, "Próba 10 s"

    def bluetooth(self):
        state = bluetooth_state(self.read("dumpsys bluetooth_manager"))
        if self.boot_epoch is None:
            return "SKIP", {"state": state, "crashes": None}, "Brak czasu startu do sprawdzenia logcat"
        crashes = bluetooth_crashes(self.current_logs)
        value = {"state": state, "crashes": len(crashes)}
        return "FAIL" if crashes else "WARN" if state is None else "PASS", value, "Stan Bluetooth i sygnatury awarii"

    def nfc(self):
        states = nfc_states(self.read("dumpsys nfc"))
        return ("PASS" if states else "WARN"), states, "Stan NFC"

    def wifi(self):
        metrics = wifi_metrics(self.read("dumpsys wifi"))
        ini = self.read("cat /vendor/firmware/wlan/qca_cld/WCNSS_qcom_cfg.ini")
        flag = ra_filter(ini)
        return ("PASS" if flag == 1 else "FAIL",
                {**metrics, "gRAFilterEnable": flag}, "Parametry łącza i filtr RA")

    def drm(self):
        output = self.read("lshal")
        factories = drm_factories(output)
        service = self.prop("init.svc.vendor.drm-clearkey-hal-1-4")
        wvcheck = self.read("if [ -f /data/local/tmp/wvcheck.dex ]; then printf '1\\n'; fi").strip() == "1"
        value = {"factories": factories, "clearkey_service": init_state(service), "wvcheck_manual": wvcheck}
        evidence = "Uruchom WvCheck ręcznie jako użytkownik shell" if wvcheck else "Fabryki DRM i stan usługi"
        ok = DRM_EXPECTED.issubset(factories) and service == "running"
        return "PASS" if ok else "FAIL", value, evidence

    def thermal(self):
        service = self.prop("init.svc.thermal-engine")
        enabled = self.read(
            "if [ -e /sys/module/msm_thermal/parameters/enabled ]; then "
            "cat /sys/module/msm_thermal/parameters/enabled; fi",
        ).strip() or None
        zones = thermal_zones(self.read(THERMAL_ZONES))
        lockups = thermal_lockups(self.current_logs) if self.boot_epoch is not None else None
        count = len(lockups) if lockups is not None else None
        value = {"service": init_state(service), "lockup_lines": count,
                 "msm_thermal_enabled": enabled if enabled in {"Y", "N"} else None,
                 "zone_temperatures": zones}
        if service != "running" or (count is not None and count >= 2):
            return "FAIL", value, "Stan thermal-engine lub powtarzający się lockup"
        if count is None:
            return "SKIP", value, "Brak czasu startu do sprawdzenia logcat"
        return "PASS", value, "Status usługi i temperatury w jednostkach sysfs"

    def cpuidle_power(self):
        disabled = self.read("cat /sys/module/lpm_levels/parameters/sleep_disabled").strip()
        battery = battery_metrics(self.read("dumpsys battery"))
        value = {"sleep_disabled": disabled if disabled in {"Y", "N"} else None, **battery}
        return "PASS" if disabled == "N" else "FAIL", value, "Tryb uśpienia i bateria"

    def reduce_bright_colors(self):
        _, available = self.colour_display
        note = {True: "Reduce bright colors: dostępne", False: "Reduce bright colors: Not available",
                None: "Brak sekcji Reduce bright colors"}[available]
        return "PASS" if available else "FAIL", available, note

    def storage(self):
        rows = storage_rows(self.read(STORAGE))
        complete = sorted(row["mount"] for row in rows) == sorted(STORAGE_PATHS)
        return "PASS" if complete else "FAIL", rows, "Wykorzystanie miejsca według df -h"

    @cached_property
    def properties(self):
        props = parse_properties(self.read("getprop"))
        if not props:
            raise AdbError("Brak właściwości w getprop.")
        return props

    def camera_count(self):
        count = camera_count(self.read("dumpsys media.camera"))
        return "PASS" if count == 2 else "FAIL", count, "Liczba urządzeń według CameraService"

    def camera_package(self):
        dump = self.read("dumpsys package " + CAMERA_PACKAGE)
        paths = self.read("pm path " + CAMERA_PACKAGE)
        package = camera_package(dump, paths)
        ok = (package["versionCode"] is not None and package["versionCode"] >= CAMERA_VERSION
              and package["apk"] is not None)
        return "PASS" if ok else "FAIL", package, "Aktywny pakiet Aparatu Lumia"

    def camera_services(self):
        states = {name: init_state(self.properties.get("init.svc." + name)) for name in CAMERA_SERVICES}
        ok = all(state == "running" for state in states.values())
        return "PASS" if ok else "FAIL", states, "Stany usług init aparatu"

    def camera_props(self):
        actual = {key: self.properties.get(key, "") for key in CAMERA_18_1}
        differences = {key: {"oczekiwano": expected, "odczytano": camera_setting(actual[key])}
                       for key, expected in CAMERA_18_1.items() if actual[key] != expected}
        actual = {key: camera_setting(value) for key, value in actual.items()}
        return ("FAIL" if differences else "PASS",
                {"wartości": actual, "różnice": differences}, "Porównanie z trwałymi właściwościami 18.1")

    def camera_ab(self):
        switches = {key: self.properties.get(key, "") for key in CAMERA_AB}
        active = {key: value for key, value in switches.items()
                  if value.strip().lower() not in ("", "0", "false", "off", "no", "n")}
        return ("FAIL" if active and not self.expect_ab else "PASS",
                {"wartości": {key: camera_setting(value) for key, value in switches.items()},
                 "aktywne": {key: camera_setting(value) for key, value in active.items()},
                 "expect_ab": self.expect_ab},
                "Stan przełączników A/B v16")


def collect(host, wait_boot, soak):
    rows = {}
    code = 0
    message = ""
    pending = "Kontrola nie została rozpoczęta"
    try:
        if host.wait_for_boot(wait_boot):
            if soak:
                time.sleep(soak)
            rows["boot_time"] = host.run("boot_time")
            for name in CHECKS:
                if name != "boot_time":
                    rows[name] = host.run(name)
        else:
            message = "System nie potwierdził zakończenia rozruchu w podanym czasie."
            rows["boot_time"] = check_row("boot_time", "FAIL", None,
                                          "timeout" if host.boot_probe_timeout else message)
            pending = "Przekroczono czas oczekiwania na rozruch"
    except DeviceUnavailable as exc:
        code, message = 2, str(exc)
        pending = "Brak połączenia z telefonem"
    except AdbError as exc:
        message = str(exc)
        rows["boot_time"] = check_row("boot_time", "FAIL", None, message)
        pending = "Błąd odczytu stanu rozruchu"
    ordered = [rows.get(name) or check_row(name, "SKIP", None, pending) for name in CHECKS]
    code = code or int(any(row["status"] == "FAIL" for row in ordered))
    return ordered, code, message


def write_reports(out, rows, has_baseline):
    raw = out / "raw"
    raw.mkdir(parents=True, exist_ok=True)
    for row in rows:
        name = row["name"]
        value = json.dumps(row["value"], ensure_ascii=False, indent=2, allow_nan=False)
        (raw / (name + ".txt")).write_text(row["evidence"] + "\n" + value + "\n", encoding="utf-8")
    (out / "result.json").write_text(
        json.dumps({"checks": rows}, ensure_ascii=False, indent=2, allow_nan=False) + "\n", encoding="utf-8"
    )
    (out / "result.md").write_text(render_markdown(rows, has_baseline), encoding="utf-8")


class ArgumentParser(argparse.ArgumentParser):
    def error(self, message):
        super().error("niepoprawne argumenty, zobacz --help")


def main(argv=None):
    parser = ArgumentParser(description="Sprawdza port LineageOS 19.1 na Lumia 950 po flashowaniu.")
    parser.add_argument("--serial", required=True, help="numer seryjny ADB telefonu")
    parser.add_argument("--out", required=True, type=Path, help="katalog raportu")
    parser.add_argument("--wait-boot", type=int, default=180, help="limit czekania na start w sekundach (180)")
    parser.add_argument("--soak", type=int, default=0, help="dodatkowe czekanie po starcie w sekundach (0)")
    parser.add_argument("--baseline", type=Path, help="wcześniejszy plik result.json")
    parser.add_argument("--expect-ab", action="store_true", help="dopuść aktywne przełączniki aparatu A/B v16")
    args = parser.parse_args(argv)
    if (not args.serial.strip() or not 0 < args.wait_boot <= sys.maxsize // 10**9
            or not 0 <= args.soak <= sys.maxsize // 10**9):
        parser.error("invalid arguments")
    try:
        previous = (index_baseline(json.loads(args.baseline.read_text(encoding="utf-8")), args.serial)
                    if args.baseline else None)
    except (OSError, ValueError, RecursionError):
        print("Nie można odczytać poprawnego raportu bazowego.", file=sys.stderr)
        return 2
    host = Host(args.serial, previous, expect_ab=args.expect_ab)
    rows, code, message = collect(host, args.wait_boot, args.soak)
    if message:
        print(message, file=sys.stderr)
    if previous is not None:
        rows = compare_baseline(rows, previous)
    try:
        write_reports(args.out, rows, previous is not None)
    except (OSError, ValueError):
        print("Nie można zapisać raportów w katalogu wyjściowym.", file=sys.stderr)
        return 2
    return code


if __name__ == "__main__":
    sys.exit(main())
