#!/usr/bin/env python3
"""Post-flash checks for LineageOS 19.1 on Lumia 950 (talkman)."""

import argparse
from collections import Counter, defaultdict
from functools import cached_property
import ipaddress
import json
import math
from pathlib import Path
import re
import subprocess
import sys
import time


SENSITIVE_FIELDS = (
    r"imei[0-9]*|meid[0-9]*|imsi|iccid|msisdn|serial(?:[ _-]?(?:number|no))?"
    r"|(?:ro(?:\.boot)?\.)serialno|e[ _-]?mail|(?:m)?ssid|(?:m)?bssid"
    r"|mac(?:[ _-]?address)?|(?:wifi|bluetooth)[ _-]?address"
    r"|ip(?:v[46])?(?:[ _-]?address)?|(?:m)?accounts?(?:[ _-]?name)?|user[ _-]?name"
    r"|gps(?:[ _-]?(?:location|coordinates))?|latitude|longitude|lat|lon|lng"
    r"|phone[ _-]?number|tel(?:ephone)?"
)
SENSITIVE_KEY = re.compile(rf"(?:{SENSITIVE_FIELDS})", re.I)
SENSITIVE_LINE = re.compile(
    rf"(?i)(?<![\w.])(?:{SENSITIVE_FIELDS})[\"'\]]?\s*[:=]"
    r"|\bAccount\s*\{|\b(?:GPS|coordinates)\s+[-+]?\d"
)
PRIVATE_PATTERN = re.compile(
    r"(?i)[\w.+%'-]+@[\w.-]+\.[a-z]{2,}"
    r"|(?<![0-9a-f])(?:[0-9a-f]{2}[:-]){5}[0-9a-f]{2}(?![0-9a-f])"
    r"|(?<![0-9a-f])(?:[0-9a-f]{4}\.){2}[0-9a-f]{4}(?![0-9a-f])"
    r"|(?<![\d.])(?:\d{1,3}\.){3}\d{1,3}(?![\d.])"
    r"|(?<![\w.])[-+]?\d{1,3}\.\d{3,}\s*,\s*[-+]?\d{1,3}\.\d{3,}(?![\d.])"
    r"|(?<!\d)\d{14,15}(?!\d)"
    r"|(?<![\w.])\d{9,13}(?![\w.])"
    r"|(?<!\w)\+(?:\d[ .()-]*){7,15}(?!\d)"
    r"|(?<!\w)\(?\d{3}\)?[- .]\d{3}[- .]\d{3,4}(?!\d)"
)
IPV6_CANDIDATE = re.compile(
    r"(?i)(?<![\w:])(?=[0-9a-f:]*:)[0-9a-f:]+(?:%[\w.-]+)?(?![\w:])"
)


def contains_ipv6(line):
    for match in IPV6_CANDIDATE.finditer(line):
        address = match.group().split("%", 1)[0]
        if address.count(":") < 2:
            continue
        try:
            ipaddress.IPv6Address(address)
        except ValueError:
            continue
        return True
    return False


def scrub_lines(text, serial=""):
    """Drop whole lines containing known identifiers or personal data."""
    return "\n".join(
        line for line in text.splitlines()
        if not (serial and serial.casefold() in line.casefold())
        and not SENSITIVE_LINE.search(line)
        and not PRIVATE_PATTERN.search(line)
        and not contains_ipv6(line)
    )


def scrub_value(value, serial):
    if isinstance(value, dict):
        return {
            key: scrub_value(item, serial)
            for key, item in value.items()
            if not SENSITIVE_KEY.fullmatch(key) and scrub_lines(key, serial) == key
        }
    if isinstance(value, list):
        return [scrub_value(item, serial) for item in value]
    if isinstance(value, str):
        return scrub_lines(value, serial)
    if type(value) is int and 10**8 <= abs(value) < 10**15:
        return None
    return value


def match_value(pattern, text, flags=0):
    match = re.search(pattern, text, flags)
    return match.group(1) if match else None


def is_root(text):
    return bool(re.match(r"\s*uid=0(?:\(|\s|$)", text))


def parse_uptime(text):
    value = match_value(r"^\s*([0-9]+(?:\.[0-9]+)?)(?:\s|$)", text)
    if value is None:
        return None
    uptime = float(value)
    return uptime if math.isfinite(uptime) else None


def init_seconds(text):
    text = text.strip()
    return int(text) / 1e9 if re.fullmatch(r"\d{1,19}", text) else None


def parse_tombstones(text, boot_epoch):
    groups = Counter()
    unattributed = 0
    for line in text.splitlines():
        epoch, sep, content = line.partition("\t")
        if not sep or not epoch.isdigit() or int(epoch) < math.floor(boot_epoch):
            continue
        cmd = match_value(r"^Cmdline:\s*([a-zA-Z0-9_./:@+-]+)(?:\s|$)", content)
        if cmd:
            groups[cmd] += 1
        else:
            unattributed += 1
    return dict(groups), unattributed


def parse_services(text):
    services = dict(re.findall(r"^\[init\.svc\.([-\w.]+)\]:\s*\[([-\w]+)\]", text, re.M))
    expected_stopped = {"vendor.configstore-hal", "vendor.cnd", "cnd"}
    restarting = sorted(name for name in services if services[name] == "restarting")
    stopped = sorted(name for name in services
                     if (name.startswith("vendor.") or name == "cnd") and services[name] == "stopped")
    return restarting, stopped, [name for name in stopped if name not in expected_stopped]


def log_entries(text, boot_epoch):
    """Return (epoch, logger PID, priority, tag, message) for this boot."""
    pattern = re.compile(r"^\s*(\d{9,11}(?:\.\d+)?)\s+(\d+)\s+\d+\s+([VDIWEFAS])\s+([^:]+):\s*(.*)")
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
        fields = dict(re.findall(r"\b(scontext|tcontext|tclass)=([\w:.,-]+)", line))
        yield " ".join(fields.get(field, "?") for field in ("scontext", "tcontext", "tclass"))


def avc_groups(lines):
    return dict(Counter(avc_keys(lines)))


def new_avc_groups(groups, previous):
    old_value = previous.get("value") if previous else None
    old_groups = old_value.get("groups") if isinstance(old_value, dict) else None
    return sorted(groups.keys() - old_groups.keys()) if isinstance(old_groups, dict) else []


def parse_subsystems(text):
    return dict(re.findall(r"^(modem|adsp|AR6320)[ \t]+([A-Za-z0-9_-]+)[ \t]*$", text, re.M))


def fifo_count(text):
    return len(re.findall(r"^[ \t]*policy[ \t]*:[ \t]*1[ \t]*$", text, re.M))


def has_cpuacct(text):
    for line in text.splitlines():
        fields = line.split()
        if (len(fields) >= 4 and fields[1] == "/acct"
                and (fields[2] == "cpuacct" or "cpuacct" in fields[3].split(","))):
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
        for entry in lines[index + 1:]:
            if entry.strip() and len(entry) - len(entry.lstrip()) <= len(heading[1]):
                break
            section.append(entry)
        available = not bool(re.search(r"\bNot available\b", "\n".join(section), re.I))
        break
    return (None if calibration is None else calibration.lower() == "true"), available


def parse_matrix(text):
    numbers = re.findall(
        r"(?<![\w.])[-+]?(?:0[xX][0-9a-fA-F]+|\d+(?:\.\d+)?)(?![\w.])", text
    )
    if len(numbers) != 9:
        return None
    return [
        int(number, 16) if "x" in number.lower()
        else float(number) if "." in number else int(number)
        for number in numbers
    ]


FRAME_KEYS = ("totalFrames", "missedFrames", "clientCompositionFrames")


def parse_timestats(text):
    counts = {}
    for key in FRAME_KEYS:
        value = match_value(rf"^[ \t]*{key}\s*[:=]\s*(\d+)\s*$", text, re.M)
        if value is None:
            return None
        counts[key] = int(value)
    total = counts["totalFrames"]
    return {
        **counts,
        "missed_pct": round(counts["missedFrames"] * 100 / total, 2) if total else None,
        "client_pct": round(counts["clientCompositionFrames"] * 100 / total, 2) if total else None,
    }


def bluetooth_state(text):
    state = match_value(r"^\s*(?:state|mState)\s*[:=]\s*(ON|OFF|TURNING_ON|TURNING_OFF)\s*$",
                        text, re.M | re.I)
    if state:
        return {"ON": "ENABLED", "OFF": "DISABLED"}.get(state.upper(), state.upper())
    enabled = match_value(r"^\s*(?:enabled|mEnable)\s*[:=]\s*(true|false)\s*$", text, re.M | re.I)
    return {"true": "ENABLED", "false": "DISABLED"}.get(enabled.lower()) if enabled else None


BLUETOOTH_PACKAGE = re.compile(r"(?<![\w.])com\.android\.bluetooth(?=[:\s,>/)]|$)")


def bluetooth_crashes(entries):
    """Attribute Check failed lines to the same crash logger and report block."""
    target = {}
    crashes = []
    for entry in entries:
        epoch, pid, _, tag, message = entry
        logger = (pid, tag)
        package_here = bool(BLUETOOTH_PACKAGE.search(message))
        crash_logger = tag in {"DEBUG", "AndroidRuntime", "libc"}
        if crash_logger and re.search(r"\*\*\* \*\*\*|FATAL EXCEPTION|Cmdline:|Process:|>>>\s", message):
            target.pop(logger, None)
        if crash_logger and package_here:
            target[logger] = epoch
        if re.search(r"\bCheck failed\b", message, re.I):
            if package_here or (logger in target and 0 <= epoch - target[logger] <= 10):
                crashes.append(entry)
    return crashes


def nfc_states(text):
    return sorted(set(re.findall(
        r"\bmState\s*[:=]\s*(\d+|ON|OFF|TURNING_ON|TURNING_OFF)\b", text, re.I)))


def wifi_metrics(text):
    text = re.sub(r'"(?:\\.|[^"\\])*"', '""', text)
    fields = {
        "rssi_dbm": r"\bRSSI\s*[:=]\s*(-?\d+)",
        "link_mbps": r"(?<!Tx )(?<!Rx )(?<!supported )\bLink speed\s*[:=]\s*(-?\d+)\s*Mbps\b",
        "frequency_mhz": r"\bFrequency\s*[:=]\s*(\d+)\s*MHz\b",
    }
    return {
        key: int(value) for key, pattern in fields.items()
        if (value := match_value(pattern, text, re.I)) is not None
    }


def ra_filter(text):
    value = match_value(r"^gRAFilterEnable[ \t]*=[ \t]*(\d+)\b", text, re.M)
    return int(value) if value is not None else None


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
        for name, temp in re.findall(r"^(msm_therm|tsens[\w-]*)[ \t]+(-?\d+)[ \t]*$", text, re.M)
    }


def battery_metrics(text):
    fields = {"level": "level", "temperature": "temperature_tenths_c"}
    return {
        fields[key]: int(value)
        for key, value in re.findall(r"^\s*(level|temperature):\s*(-?\d+)\s*$", text, re.M)
    }


def storage_rows(text):
    rows = []
    for line in text.splitlines():
        fields = line.split()
        if len(fields) != 6:
            continue
        _, size, used, available, pct, mount = fields
        if mount in {"/", "/data", "/system", "/system_root", "/vendor"} and re.fullmatch(r"\d+%", pct):
            rows.append({"mount": mount, "size": size, "used": used,
                         "available": available, "used_pct": int(pct[:-1])})
    return rows


STATUSES = {"PASS", "WARN", "FAIL", "SKIP"}


def index_baseline(document, serial=""):
    if not isinstance(document, dict) or not isinstance(document.get("checks"), list):
        raise ValueError("Nieprawidłowy format pliku bazowego.")
    return {
        row["name"]: {"status": row["status"], "value": scrub_value(row.get("value"), serial)}
        for row in document["checks"]
        if isinstance(row, dict) and isinstance(row.get("name"), str)
        and isinstance(row.get("status"), str) and row["status"] in STATUSES
    }


def compare_baseline(rows, previous):
    compared = []
    for row in rows:
        old = previous.get(row["name"])
        regression = bool(old and old["status"] == "PASS" and row["status"] in {"WARN", "FAIL"})
        compared.append({**row, "baseline": old, "regression": regression})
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
            comparison = f'{old["status"]} {cell(old["value"])} → {row["status"]}' if old else "—"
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
    count = match_value(r"^[ \t]*Number of camera devices:[ \t]*(\d+)[ \t]*$", text, re.M)
    return int(count) if count is not None else None


def camera_package(dump, paths):
    version = match_value(r"^[ \t]*versionCode=(\d+)\b", dump, re.M)
    apk = match_value(r"^package:(/[^\r\n]+\.apk)$", paths, re.M)
    return {"versionCode": int(version) if version is not None else None, "apk": apk}


CHECKS = {
    "build": "informacja",
    "boot_time": "sys.boot_completed=1 oraz odczyt uptime",
    "tombstones": "0 nowych plików",
    "crash_loops": "brak restarting i nieoczekiwanych usług vendor.* w stopped",
    "selinux": "brak nowych grup AVC względem wyniku bazowego",
    "modem": "modem, adsp i AR6320 (Wi-Fi) ONLINE",
    "ril": "baseband ustawiony i vendor.ril-daemon running",
    "surfaceflinger_fifo": "co najmniej 1 wątek SCHED_FIFO",
    "acct": "cpuacct na /acct i co najmniej jeden wpis uid_*",
    "colour": "calibration: true, niezerowa macierz PCC, format twos jeśli dostępny",
    "composition": "client composition ≤ 50%",
    "bluetooth": "brak awarii Check failed w com.android.bluetooth",
    "nfc": "informacja",
    "wifi": "gRAFilterEnable=1",
    "drm": "ClearKey 1.4 i default 1.0 obecne, usługa ClearKey bez restarting",
    "thermal": "thermal-engine running i mniej niż 2 wpisy lockup",
    "cpuidle_power": "sleep_disabled=N",
    "reduce_bright_colors": "funkcja dostępna",
    "storage": "informacja",
    "camera_count": "2 urządzenia w CameraService",
    "camera_package": f"Aparat Lumia {CAMERA_VERSION} i ścieżka APK",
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
        if re.search(r"(?im)^\s*(?:adb:|error:)", result.stderr + "\n" + result.stdout):
            raise DeviceUnavailable("ADB nie ma dostępu do wybranego telefonu.")
        raise AdbError("Polecenie adb shell zakończyło się błędem.")
    return result.stdout


def check_row(name, status, value, evidence):
    return {"name": name, "status": status, "value": value,
            "expected": CHECKS[name], "evidence": evidence}


TOMBSTONES = """
if [ -d /data/tombstones ] && [ ! -r /data/tombstones ]; then exit 1; fi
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
        self.raw = defaultdict(list)
        self.root = False
        self.boot_epoch = None
        self.wait_seconds = None
        self.boot_probe_timeout = False

    def note(self, name, text):
        safe = scrub_lines(text, self.serial)
        if safe:
            self.raw[name].append(safe)

    def record(self, name, value):
        self.note(name, json.dumps(scrub_value(value, self.serial), ensure_ascii=False, indent=2))

    def read(self, name, command, timeout=30, save=True):
        output = adb(self.serial, command, timeout)
        if save:
            self.note(name, output)
        return output

    def prop(self, name, key, timeout=30):
        return self.read(name, "getprop " + key, timeout).strip()

    def wait_for_boot(self, seconds):
        start = time.monotonic()
        deadline = start + seconds
        while (remaining := deadline - time.monotonic()) > 0:
            try:
                if self.prop("boot_time", "sys.boot_completed", min(30, remaining)) == "1":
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
        self.note(name, evidence)
        return check_row(name, status, scrub_value(value, self.serial), evidence)

    @cached_property
    def current_logs(self):
        return log_entries(adb(self.serial, "logcat -d -b all -v epoch"), self.boot_epoch)

    @cached_property
    def colour_display(self):
        return parse_colour(adb(self.serial, "dumpsys color_display"))

    def build(self):
        value = {key: self.prop("build", key) for key in (
            "ro.build.fingerprint", "ro.build.date", "ro.lineage.version")}
        return "PASS", value, "Właściwości kompilacji"

    def boot_time(self):
        name = "boot_time"
        try:
            self.root = is_root(self.read(name, "id", save=False))
        except subprocess.TimeoutExpired:
            self.boot_probe_timeout = True
        except DeviceUnavailable:
            raise
        except AdbError:
            pass
        before = time.time()
        uptime = parse_uptime(self.read(name, "cat /proc/uptime"))
        if uptime is not None:
            self.boot_epoch = (before + time.time()) / 2 - uptime
        init = init_seconds(self.read(name, "getprop ro.boottime.init", save=False))
        value = {"uptime_s": uptime, "init_s_since_boot": init,
                 "wait_for_boot_completed_s": self.wait_seconds, "root": self.root}
        self.record(name, value)
        if self.boot_probe_timeout:
            return "FAIL", value, "timeout"
        if uptime is None:
            return "FAIL", value, "Brak prawidłowego uptime"
        return "PASS", value, "Czas od startu i czas oczekiwania hosta"

    def tombstones(self):
        if not self.root:
            return "SKIP", None, "Wymaga uid 0"
        if self.boot_epoch is None:
            return "SKIP", None, "Brak czasu startu"
        name = "tombstones"
        groups, unknown = parse_tombstones(self.read(name, TOMBSTONES, save=False), self.boot_epoch)
        total = sum(groups.values()) + unknown
        status = "FAIL" if max(groups.values(), default=0) >= 3 else "WARN" if total else "PASS"
        for cmd, count in sorted(groups.items()):
            self.note(name, f"Cmdline: {cmd} ({count})")
        return status, {"total": total, "by_process": groups, "unattributed": unknown}, "Pliki od startu"

    def crash_loops(self):
        name = "crash_loops"
        output = self.read(name, "getprop | grep '^\\[init\\.svc\\.' || [ $? -eq 1 ]")
        restarting, stopped, unexpected = parse_services(output)
        status = "FAIL" if restarting else "WARN" if unexpected else "PASS"
        value = {"restarting": restarting, "stopped_vendor": stopped, "unexpected_stopped": unexpected}
        return status, value, "Stany usług init"

    def selinux(self):
        name = "selinux"
        mode = self.read(name, "getenforce").strip()
        kernel = self.read(name, "dmesg", save=False).splitlines() if self.root else []
        logs = [entry[4] for entry in self.current_logs] if self.boot_epoch is not None else []
        for source, lines in (("dmesg", kernel), ("logcat", logs)):
            for group in avc_keys(lines):
                self.note(name, f"{source}: avc: denied {group}")
        by_source = {"dmesg": avc_groups(kernel) if self.root else None,
                     "logcat": avc_groups(logs) if self.boot_epoch is not None else None}
        groups = Counter(by_source["dmesg"] or {})
        groups.update(by_source["logcat"] or {})
        new = new_avc_groups(groups, self.previous.get(name))
        value = {"mode": mode, "groups": dict(groups), "total": sum(groups.values()),
                 "by_source": by_source, "new_groups": new}
        if self.boot_epoch is None:
            return "SKIP", value, "Bez czasu startu pominięto logcat"
        evidence = "Grupy AVC" if self.root else "Grupy AVC z logcat, dmesg wymaga uid 0"
        return "WARN" if new else "PASS", value, evidence

    def modem(self):
        states = parse_subsystems(self.read("modem", SUBSYSTEMS))
        ok = all(states.get(key) == "ONLINE" for key in ("modem", "adsp", "AR6320"))
        return "PASS" if ok else "FAIL", states, "Stany podsystemów w sysfs"

    def ril(self):
        name = "ril"
        baseband = self.prop(name, "gsm.version.baseband")
        service = self.prop(name, "init.svc.vendor.ril-daemon")
        sim = self.prop(name, "gsm.sim.state")
        value = {"baseband": baseband, "service": service, "sim_state": sim}
        return "PASS" if baseband and service == "running" else "FAIL", value, "Status RIL i SIM"

    def surfaceflinger_fifo(self):
        if not self.root:
            return "SKIP", None, "Odczyt harmonogramu SurfaceFlingera wymaga uid 0"
        count = fifo_count(self.read("surfaceflinger_fifo", SCHEDULERS))
        return "PASS" if count else "FAIL", count, "Wątki z policy=1"

    def acct(self):
        name = "acct"
        mounts = self.read(name, "cat /proc/mounts", save=False)
        for line in mounts.splitlines():
            if re.match(r"^\S+\s+/acct\s", line):
                self.note(name, line)
        count = self.read(name, 'listing=$(ls /acct) || exit 1\n'
                          'printf "%s\\n" "$listing" | grep -c "^uid_" || [ $? -eq 1 ]').strip()
        value = {"cpuacct": has_cpuacct(mounts), "uid_dirs": int(count) if count.isdigit() else 0}
        return "PASS" if value["cpuacct"] and value["uid_dirs"] else "FAIL", value, "Montowanie i liczba wpisów"

    def colour(self):
        name = "colour"
        calibration, _ = self.colour_display
        self.note(name, f"calibration: {calibration}")
        matrix = parse_matrix(self.read(name, "cat /sys/class/graphics/fb0/pcc_matrix"))
        fmt = self.read(
            name, "if [ -e /sys/class/graphics/fb0/pcc_format ]; then "
            "cat /sys/class/graphics/fb0/pcc_format; else printf 'ABSENT\\n'; fi",
        ).strip()
        value = {"calibration": calibration, "pcc_matrix": matrix,
                 "pcc_format": None if fmt == "ABSENT" else fmt}
        ok = calibration is True and matrix is not None and any(matrix) and fmt in {"twos", "ABSENT"}
        return "PASS" if ok else "FAIL", value, "Kalibracja i odczyt PCC"

    def composition(self):
        name = "composition"
        command = "dumpsys SurfaceFlinger --timestats "
        problem = None
        try:
            self.read(name, command + "-clear -enable", 40, save=False)
            time.sleep(10)
            dump = self.read(name, command + "-dump -maxlayers 5", 40, save=False)
        except (AdbError, subprocess.TimeoutExpired) as exc:
            problem = exc
        finally:
            try:
                self.read(name, command + "-disable", 40, save=False)
            except (AdbError, subprocess.TimeoutExpired) as exc:
                if (problem is None or isinstance(exc, DeviceUnavailable)
                        or (isinstance(exc, subprocess.TimeoutExpired)
                            and not isinstance(problem, DeviceUnavailable))):
                    problem = exc
        if problem is not None:
            raise problem
        value = parse_timestats(dump)
        if value is None:
            return "FAIL", None, "Brak globalnych liczników TimeStats"
        for key in FRAME_KEYS:
            self.note(name, f"{key} = {value[key]}")
        if not value["totalFrames"]:
            return "WARN", value, "Brak klatek w próbie 10 s"
        warn = value["clientCompositionFrames"] * 2 > value["totalFrames"]
        return "WARN" if warn else "PASS", value, "Próba 10 s"

    def bluetooth(self):
        name = "bluetooth"
        state = bluetooth_state(self.read(name, "dumpsys bluetooth_manager | head -40", save=False))
        self.note(name, f"state: {state}")
        if self.boot_epoch is None:
            return "SKIP", {"state": state, "crashes": None}, "Brak czasu startu do sprawdzenia logcat"
        crashes = bluetooth_crashes(self.current_logs)
        for epoch, *_ in crashes:
            self.note(name, f"{epoch:.3f} logcat: com.android.bluetooth Check failed")
        value = {"state": state, "crashes": len(crashes)}
        return "FAIL" if crashes else "PASS", value, "Stan Bluetooth i sygnatury awarii"

    def nfc(self):
        output = self.read("nfc", "dumpsys nfc | grep -i mState || [ $? -eq 1 ]", save=False)
        states = nfc_states(output)
        for state in states:
            self.note("nfc", f"mState={state}")
        return "PASS", states, "Stan NFC"

    def wifi(self):
        name = "wifi"
        info = self.read(
            name, "dumpsys wifi | grep -m3 -E 'mWifiInfo|Wi-Fi is' || [ $? -eq 1 ]", save=False
        )
        metrics = wifi_metrics(info)
        self.record(name, metrics)
        ini = self.read(
            name, "cat /vendor/firmware/wlan/qca_cld/WCNSS_qcom_cfg.ini | "
            "grep -E '^gRAFilterEnable' || [ $? -eq 1 ]", save=False
        )
        flag = ra_filter(ini)
        self.note(name, f"gRAFilterEnable={flag}")
        return "PASS" if flag == 1 else "FAIL", {**metrics, "gRAFilterEnable": flag}, "Parametry łącza i filtr RA"

    def drm(self):
        name = "drm"
        output = self.read(name, "lshal | grep -i drm || [ $? -eq 1 ]", save=False)
        factories = drm_factories(output)
        self.note(name, "\n".join(factories))
        service = self.prop(name, "init.svc.vendor.drm-clearkey-hal-1-4")
        wvcheck = self.read(name, "if [ -f /data/local/tmp/wvcheck.dex ]; then printf '1\\n'; fi").strip() == "1"
        value = {"factories": factories, "clearkey_service": service, "wvcheck_manual": wvcheck}
        evidence = "Uruchom WvCheck ręcznie jako użytkownik shell" if wvcheck else "Fabryki DRM i stan usługi"
        ok = DRM_EXPECTED.issubset(factories) and service != "restarting"
        return "PASS" if ok else "FAIL", value, evidence

    def thermal(self):
        name = "thermal"
        service = self.prop(name, "init.svc.thermal-engine")
        enabled = self.read(
            name, "if [ -e /sys/module/msm_thermal/parameters/enabled ]; then "
            "cat /sys/module/msm_thermal/parameters/enabled; fi",
        ).strip() or None
        zones = thermal_zones(self.read(name, THERMAL_ZONES))
        lockups = thermal_lockups(self.current_logs) if self.boot_epoch is not None else None
        for epoch, *_ in lockups or []:
            self.note(name, f"{epoch:.3f} logcat: thermal-engine lockup")
        count = len(lockups) if lockups is not None else None
        value = {"service": service, "lockup_lines": count, "msm_thermal_enabled": enabled,
                 "zone_temperatures": zones}
        if service != "running" or (count is not None and count >= 2):
            return "FAIL", value, "Stan thermal-engine lub powtarzający się lockup"
        if count is None:
            return "SKIP", value, "Brak czasu startu do sprawdzenia logcat"
        return "PASS", value, "Status usługi i temperatury w jednostkach sysfs"

    def cpuidle_power(self):
        name = "cpuidle_power"
        disabled = self.read(name, "cat /sys/module/lpm_levels/parameters/sleep_disabled").strip()
        battery = battery_metrics(self.read(name, "dumpsys battery", save=False))
        self.record(name, battery)
        return "PASS" if disabled == "N" else "FAIL", {"sleep_disabled": disabled, **battery}, "Tryb uśpienia i bateria"

    def reduce_bright_colors(self):
        _, available = self.colour_display
        note = {True: "Reduce bright colors: dostępne", False: "Reduce bright colors: Not available",
                None: "Brak sekcji Reduce bright colors"}[available]
        return "PASS" if available else "FAIL", available, note

    def storage(self):
        name = "storage"
        output = self.read(name, "df -h /data /system /vendor")
        rows = storage_rows(output)
        return "PASS" if rows else "FAIL", rows, "Wykorzystanie miejsca według df -h"


    @cached_property
    def camera_properties(self):
        # Keep only the explicitly selected properties in reports.
        return parse_properties(self.read("camera_props", "getprop", save=False))

    def camera_count(self):
        count = camera_count(self.read("camera_count", "dumpsys media.camera", save=False))
        return "PASS" if count == 2 else "FAIL", count, "Liczba urządzeń według CameraService"

    def camera_package(self):
        name = "camera_package"
        dump = self.read(name, "dumpsys package " + CAMERA_PACKAGE, save=False)
        paths = self.read(name, "pm path " + CAMERA_PACKAGE, save=False)
        package = camera_package(dump, paths)
        ok = package["versionCode"] == CAMERA_VERSION and package["apk"] is not None
        return "PASS" if ok else "FAIL", package, "Aktywny pakiet Aparatu Lumia"

    def camera_services(self):
        states = {name: self.camera_properties.get("init.svc." + name) for name in CAMERA_SERVICES}
        ok = all(state == "running" for state in states.values())
        return "PASS" if ok else "FAIL", states, "Stany usług init aparatu"

    def camera_props(self):
        actual = {key: self.camera_properties.get(key, "") for key in CAMERA_18_1}
        differences = {key: {"oczekiwano": expected, "odczytano": actual[key]}
                       for key, expected in CAMERA_18_1.items() if actual[key] != expected}
        return ("FAIL" if differences else "PASS",
                {"wartości": actual, "różnice": differences}, "Porównanie z trwałymi właściwościami 18.1")

    def camera_ab(self):
        switches = {key: self.camera_properties.get(key, "") for key in CAMERA_AB}
        active = {key: value for key, value in switches.items()
                  if value.strip().lower() not in ("", "0", "false", "off", "no", "n")}
        return ("FAIL" if active and not self.expect_ab else "PASS",
                {"wartości": switches, "aktywne": active, "expect_ab": self.expect_ab},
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
    ordered = [rows.get(name) or check_row(name, "SKIP", None, pending) for name in CHECKS]
    code = code or int(any(row["status"] == "FAIL" for row in ordered))
    return ordered, code, message


def write_reports(out, rows, host, has_baseline):
    raw = out / "raw"
    raw.mkdir(parents=True, exist_ok=True)
    for row in rows:
        name = row["name"]
        text = "\n".join(host.raw.get(name, [])) or row["evidence"]
        (raw / (name + ".txt")).write_text(scrub_lines(text, host.serial) + "\n", encoding="utf-8")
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
    if not args.serial.strip() or args.wait_boot <= 0 or args.soak < 0:
        parser.error("invalid arguments")
    try:
        previous = (index_baseline(json.loads(args.baseline.read_text(encoding="utf-8")), args.serial)
                    if args.baseline else None)
    except (OSError, ValueError):
        print("Nie można odczytać poprawnego raportu bazowego.", file=sys.stderr)
        return 2
    host = Host(args.serial, previous, expect_ab=args.expect_ab)
    rows, code, message = collect(host, args.wait_boot, args.soak)
    if message:
        print(message, file=sys.stderr)
    if previous is not None:
        rows = compare_baseline(rows, previous)
    try:
        write_reports(args.out, rows, host, previous is not None)
    except (OSError, ValueError):
        print("Nie można zapisać raportów w katalogu wyjściowym.", file=sys.stderr)
        return 2
    return code


if __name__ == "__main__":
    sys.exit(main())
