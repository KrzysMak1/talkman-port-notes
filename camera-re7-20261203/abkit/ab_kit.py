#!/usr/bin/env python3
"""Interaktywny zestaw prób A/B aparatu Lumii 950."""
import argparse
from collections import Counter
from dataclasses import asdict, dataclass
from datetime import datetime
import fcntl
import json
import math
from pathlib import Path
import re
import shlex
import shutil
import signal
from statistics import median
import subprocess
import sys
import time
from uuid import uuid4
import xml.etree.ElementTree as ET

KIT = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
sys.path.insert(0, str(KIT.parents[1] / "windows-ref-tools"))
import android_ab_series as series
from af_timing import parse_scans

SERIAL = "<SERIAL>"
PHONE = series.PHONE_DIR
PREFS = series.PREFS
TEMP = "/sys/module/msm_sensor/parameters/talkman_sensor_temp"
MEDIA = {"jpg", "dng", "mp4"}
OFF_PDAF = "pdaf=0 pdafprobe=0 pdafcap=0 pdafmotor=0 native.pdaf.enable=0 pdafbottom=0"
AF = "windowsaf=1 windowscaf=1 afdiag=1 afhpf=0 afframe=0 app.af_wait=0"
EDGE = "Ustaw ukośną krawędź 3–7°, drobny druk i płaską szarą kartę."
WINDOW = "Ustaw jasne okno, ciemne wnętrze z fakturą i klin szarości."
COLOR = "Ustaw ColorChecker, szarą kartę i pole skóry."
MOTION = "Ustaw kratkę do krawędzi kadru. Wykonaj odcinek statyczny, panoramę ±3°/1 Hz i marsz."
DARK = "Przyciemniaj scenę z szarą kartą i fakturą. Powtórz z ruchem obiektu."
RELEASE_KEYS = ("afregions afhpf afframe afvideocaf pdaf pdafmotor windowscaf "
                "native.pdaf.enable").split()


@dataclass(frozen=True)
class Case:
    id: str
    scene: str
    count: int = 3
    camera: int = 0
    aspect: str = "16:9"
    mode: str = "jpg"
    flash: str = "off"
    rich: str = "off"
    fnf: bool = False
    arc: bool = True
    iso: int = 0
    zoom: str = "1"
    ev: int = 0
    seconds: int = 10
    manual: bool = False


@dataclass(frozen=True)
class Plan:
    source: str
    base: dict
    variants: dict
    cases: tuple
    restart: bool = False
    gate: str = ""


def props(spec):
    namespaces = {"app": "persist.debug.lumia.", "native": "persist.camera.",
                  "codec": "debug.stagefright.", "type": "camera."}
    result = {}
    for pair in spec.split():
        name, value = pair.split("=", 1)
        prefix, dot, key = name.partition(".")
        result[namespaces[prefix] + key if dot else "persist.camera.talkman." + name] = value
    return result


def plan(source, baseline, variants, cases, restart=False, gate=""):
    base = props(baseline)
    changes = {name: props(spec) for name, spec in variants.items()}
    for changed in changes.values():
        if changed.keys() - base.keys():
            raise ValueError(f"Wariant bez ustawienia bazowego w {source}")
    return Plan(source, base, {"A": base, **{k: base | v for k, v in changes.items()}},
                tuple(cases), restart, gate)


def matrix():
    re2 = "camera-re2-20261129/driver/telefon-AB.md"
    re3 = "camera-re3-20261130/telefon-AB.md"
    re4 = "camera-re4-20261130/"
    re5 = "camera-re5-20261130/README.md"
    re6 = "camera-re6-20261203/"
    lab = "Potwierdź zgodny obraz laboratoryjny i wskazaną w planie wersję Aparatu."
    pdaf_lab = lab + " Zacznij od wizjera. Przy braku obrazu lub błędach CSID/IOMMU przerwij."
    af_cases = [
        Case(f"{light}-{distance}m", f"{EDGE} {light} światło, cel {distance} m. "
             "Rozostrz od przeciwnego końca zakresu.", 10)
        for light in ("jasne", "słabe") for distance in ("0.3", "2")
    ]
    pdaf_cases = [
        Case(f"{distance}m-{angle}-{zoom}x",
             f"{EDGE} Cel {distance} m, obrót {angle}°, zoom {zoom}×. Przeostrz z drugiego celu.",
             5, zoom=zoom)
        for distance in ("0.3", "5") for angle in (0, 90) for zoom in ("1", "2")
    ]
    video = [
        Case(f"film-{res}", f"{MOTION} Ustaw {res}.", 3, mode="mp4", seconds=40)
        for res in ("720p30", "1080p30", "4K30")
    ] + [Case("film-przod", f"{MOTION} Przód 1080p30.", camera=1, mode="mp4", seconds=40)]
    iso_cases = [
        Case(f"iso{iso}-{aspect.replace(':', 'x')}", f"{EDGE} ISO {iso}, stały czas i ręczne WB/ostrość.",
             5, aspect=aspect, arc=False, iso=iso)
        for iso in (50, 100, 200, 400, 800, 1600, 3200) for aspect in ("4:3", "16:9")
    ]
    colours = [
        Case(f"{light}-{camera}-{mode}", f"{COLOR} Światło {light}. Zachowaj kadr i ekspozycję.",
             3, camera=camera, mode=mode)
        for light in ("dzien", "2850K", "mieszane") for camera in (0, 1)
        for mode in ("jpg", "mp4")
    ]
    flashes = [
        Case(f"{light}-{flash}", f"Ustaw matowy obiekt i szarą kartę na 0,5–0,7 m, tło na 2 m. Światło {light}.",
             5, flash=flash)
        for light in ("slabe", "jasne") for flash in ("off", "auto", "on")
    ]
    rich = [
        Case(f"{scene}-{setting}", prompt, rich=setting)
        for scene, prompt in (("okno", WINDOW + " Zmieniaj udział okna w kadrze."),
                              ("ciemno", DARK), ("jasno", "Ustaw równomiernie oświetloną tablicę."))
        for setting in ("off", "auto", "on")
    ]
    tone_base = "wingammaauto=0 wingammabase=-1 wingamma=1 winltm=0 winltmalgo=0 winsat=0 wincolor=1 ownercolor=1 gammadiag=1 windiag=1 ispackdiag=0"
    tone_cases = [Case(f"rampa-{camera}-{mode}-ev{ev}", WINDOW + " Zmień światło w pięciu krokach, potem wróć.",
                       camera=camera, mode=mode, ev=ev, seconds=35)
                  for camera in (0, 1) for mode in ("jpg", "mp4") for ev in (0, -1, 1)]
    gain_cases = [Case(c.id, c.scene + " Ustaw 1/120 s.", c.count, aspect=c.aspect,
                       mode="raw", arc=False, iso=c.iso) for c in iso_cases]
    return {
        "af": plan(re2, AF, {"HPF": "afhpf=1", "FRAME": "afframe=1", "WAIT": "app.af_wait=1",
                             "RAZEM": "afhpf=1 afframe=1 app.af_wait=1", "CAF_NATIVE": "windowscaf=0"},
                   af_cases + [Case("dotyk", EDGE + " Dotknij celu w centrum lub przy brzegu."),
                               Case("caf-1080", "Przełóż cel blisko/daleko, potem utrzymaj statycznie 30 s.",
                                    mode="mp4", seconds=45)]),
        "detail-v17": plan(re2, "detail=0 app.arc_window=0 app.arc_zoom=0 arc_inputs=0",
                           {"ASF_OFF": "detail=1", "SCALER": "app.arc_window=1 app.arc_zoom=1",
                            "INPUTS": "arc_inputs=1"},
                           iso_cases + [Case("arc-zoom", EDGE + " Ustaw ręczną ostrość.", zoom="1.908", mode="raw")]),
        "flash-v17": plan(re2, "app.flash_guard=0", {"GUARD": "app.flash_guard=1"},
                         flashes + [Case("fnf", "Ciemna scena, wymuszony błysk, nieruchomy cel lub ruch dłoni.",
                                         5, flash="on", fnf=True)] + rich),
        "gamma-v17": plan(re2, "wingamma=0 wingammabase=-1 winltm=0 gammadiag=1",
                          {**{f"G{i}": f"wingammabase={i}" for i in (118, 137, 200, 374, 394)},
                           "TEMPORAL": "wingamma=1 wingammabase=200", "LTM": "winltm=1"},
                          tone_cases, True),
        "avc": plan(re2, "codec.talkmanavc=0", {"MAIN": "codec.talkmanavc=1"},
                    video + [Case("hfr", "Ustaw 720p120→30 i nagraj ruchomy cel.", mode="mp4")]),
        "pdaf": plan(re3, AF + " " + OFF_PDAF,
                     {"B0": "pdaf=1 pdafcap=token", "B1": "pdaf=1 pdafprobe=1 pdafcap=token",
                      "B2": "pdaf=1 pdafprobe=1 native.pdaf.enable=1 pdafcap=token",
                      "B3": "pdaf=1 pdafprobe=1 pdafmotor=1 afframe=1 pdafcap=token",
                      "B3_NATIVE": "pdaf=1 pdafprobe=1 pdafmotor=1 native.pdaf.enable=1 afframe=1 pdafcap=token"},
                     pdaf_cases, True, pdaf_lab),
        "roi": plan(re3, AF + " " + OFF_PDAF + " afregions=0", {"NIPS": "afregions=1"},
                    [Case(f"{i}-{z}x", f"Włącz wykrywanie twarzy. {scene} Powtórz po obrocie telefonu.",
                          5, zoom=z) for i, scene in enumerate(("Tablica centralna.", "Dotknij bocznego celu.",
                          "Powoli przesuń twarz.", "Dwie twarze na różnych odległościach."))
                     for z in ("1", "1.5", "2")]),
        "caf": plan(re3, AF + " " + OFF_PDAF + " afvideocaf=0", {"NIPS": "afvideocaf=1"},
                    [Case("1080p", "Nagraj 1080p30. Przestaw cel blisko/daleko, pauza, wznowienie i stop.",
                          3, mode="mp4", manual=True)]),
        "sharpeniso": plan(re3, "sharpeniso=0 detail=0 windowsarc=0", {"ISO_ASF": "sharpeniso=1"}, iso_cases),
        "tone": plan(re4 + "tone/telefon-AB.md", tone_base,
                     {"G0": "wingamma=0", "G1": "wingamma=0 wingammabase=137",
                      "G2": "wingamma=0 wingammaauto=1", "G3": "wingammaauto=1",
                      "L1": "winltm=1", "L2": "winltm=1 winltmalgo=1", "L3": "winltmalgo=1",
                      "C1": "winsat=1", "C2": "wincolor=0",
                      "G2_ACK": "wingamma=0 wingammaauto=1 ispackdiag=1",
                      "L2_ACK": "winltm=1 winltmalgo=1 ispackdiag=1"},
                     tone_cases + colours, True, lab),
        "cpp": plan(re4 + "detail/README.md", "winasf=0 winwnr=0 detail=0 sharpeniso=0 windowsarc=0",
                    {"ASF": "winasf=1", "WNR": "winwnr=1", "BOTH": "winasf=1 winwnr=1",
                     "ARC": "windowsarc=1", "ARC_CPP": "windowsarc=1 winasf=1 winwnr=1", "A1": ""},
                    iso_cases + video + [Case("auto", EDGE + " Ustabilizuj każdy stopień światła przez 3 s.", arc=False),
                                         Case("zoom2", EDGE, arc=False, zoom="2")], True, lab),
        "flashhdr": plan(re4 + "flashhdr/README.md",
                         "winflash=0 app.fnf_order=0 app.hdrsel=0 app.llf=0 app.flash_guard=0 windowsae=2 windowsarc=1",
                         {"FLASH": "winflash=1", "FNF": "app.fnf_order=1", "FNF_FLASH": "app.fnf_order=1 winflash=1",
                          "HDR": "app.hdrsel=1", "LLF": "app.llf=1",
                          "HDR_LLF": "app.hdrsel=1 app.llf=1", "A1": ""},
                         flashes + rich + [Case("fnf", "Ciemność, najpierw cel nieruchomy, potem ruch.",
                                                flash="on", fnf=True),
                                           Case("przod", COLOR, camera=1, rich="auto")], False,
                         "Potwierdź ROM v19 z łatami flashhdr i Aparat 9655 lub zgodny nowszy."),
        "ois": plan(re5, "winois=0 native.eis.enable=0 ois=1 windowsaf=1",
                    {"OB": "winois=1", "OE0": "winois=1", "OE1": "winois=1 native.eis.enable=1",
                     "STANDBY": "winois=1 ois=0"},
                    video + [Case(f"1-{denom}s", f"{EDGE} Ustaw czas 1/{denom} s i powtórz po filmie.")
                             for denom in (15, 30)], True, lab),
        "lsc": plan(re5, "winois=0 native.eis.enable=0 winlsc=1 winlinear=1 lscdiag=1 ackdiag=1 winlscgain=0",
                    {"LSCB": "winlscgain=1"},
                    [Case(f"{kelvin}K-{iso}-{i}", f"Płaskie pole {kelvin} K. Ustaw ręczne WB i stały czas.",
                          5, aspect=aspect, mode="raw", iso=iso)
                     for kelvin in (2856, 4500, 6500) for iso in (50, 400, 800)
                     for i, aspect in enumerate(("4:3", "16:9"))]
                    + [Case(f"czern-{iso}-{denom}-{temp}", f"Załóż zaślepkę, {temp}, ustaw 1/{denom} s.",
                            5, mode="raw", iso=iso) for iso in (50, 200, 400, 800)
                       for denom in (30, 4) for temp in ("zimny", "po-2-min")], True, lab),
        "temp": plan(re5, "winlscgain=0 arc_inputs=1 arcpipe=analyzer",
                     {"TB": ""}, [Case("wizjer", "Szara karta. Zmieniaj powoli jasność przez 3 minuty.",
                                       1, mode="raw")], True, "Potwierdź osobny kernel z węzłami temperatury."),
        "pdaf-bottom": plan(re5, AF + " " + OFF_PDAF,
                            {"B0": "pdaf=1 pdafcap=token", "B1": "pdaf=1 pdafprobe=1 pdafcap=token",
                             "B2b": "pdaf=1 pdafprobe=1 pdafbottom=1 pdafcap=token",
                             "B2b_NATIVE": "pdaf=1 pdafprobe=1 pdafbottom=1 native.pdaf.enable=1 pdafcap=token"},
                            pdaf_cases + [Case("powrot-4x3", EDGE + " Sprawdź przejścia 16:9 → 4:3 → 16:9.", aspect="4:3")],
                            True, pdaf_lab),
        "front": plan(re5, "winfrontgain=0 ackdiag=1", {"SMIA": "winfrontgain=1"},
                      [Case(f"iso{iso}", f"{COLOR} Ustaw około 8 ms.", 5, camera=1, iso=iso)
                       for iso in (50, 100, 200, 400, 800)]
                      + [Case("front-film", "Twarz i faktura, 1080p lub 720p, obróć tablicę o 90°.",
                              camera=1, mode="mp4")], True, lab),
        "posture": plan(re6 + "posture/README.md",
                        "windowsaf=1 afdiag=1 afposture=0 " + " ".join(f"{key}=0" for key in RELEASE_KEYS),
                        {"SHADOW": "afposture=shadow", "NIPS": "afposture=1", "A1": ""},
                        [Case(f"{distance}m-{pose}-od-{side}", f"{EDGE} Cel {distance} m, {pose}. "
                              f"Zablokuj na celu pomocniczym {side}, usuń go i dotknij centrum tablicy.",
                              5) for distance in ("2", "0.3")
                         for pose in ("gora", "dol", "portret", "krajobraz") for side in ("blisko", "daleko")],
                        False, lab),
        "colour2": plan(re6 + "colour2/telefon-AB.md", "wincolourdiag=0 ispackdiag=0 gammadiag=0 windiag=0",
                        {"B1": "wincolourdiag=1 ispackdiag=1 gammadiag=1 windiag=1", "A1": ""},
                        tone_cases + colours, True, lab),
        "gain": plan(re6 + "gain-eis/README.md",
                     "wingainsplit=0 windowsae=2 longexp=1 windowsarc=0 ackdiag=1 ispgaincap=1",
                     {"GB": "wingainsplit=1", "GC": "wingainsplit=1 windowsae=0"},
                     gain_cases + [Case("auto", EDGE + " Zmieniaj światło co 5 s, użyj AE lock i EV ±1.", arc=False),
                                   Case("gain-film", "Rampa gain 8→32→64→8× przy stałym czasie.",
                                        mode="mp4", arc=False, seconds=30),
                                   Case("longexp", EDGE + " Przy ISO 400 wykonaj 1/120 s → 2 s → 1/120 s.",
                                        3, mode="raw", arc=False, iso=400)], True, lab),
        "eis": plan(re6 + "gain-eis/README.md",
                    "wingainsplit=0 ois=0 native.eis.enable=0 native.gyro.android=0 type.is_type=0 native.stats.debug=1 native.hal.debug=2",
                    {"EB": "ois=1", "EC": "native.eis.enable=1 native.gyro.android=1"}, video, True),
    }


PLANS = matrix()


def write_json(path, value):
    tmp = path.with_suffix(".tmp")
    tmp.write_text(json.dumps(value, ensure_ascii=False, indent=2, allow_nan=False) + "\n", encoding="utf-8")
    tmp.replace(path)


class Phone:
    def adb(self, *args, data=None, timeout=30):
        result = subprocess.run(["adb", "-s", SERIAL, *args], input=data, capture_output=True,
                                timeout=timeout)
        if result.returncode:
            raise RuntimeError(f"ADB {args[0]}: {result.stderr.decode(errors='replace').strip()}")
        return result.stdout

    def sh(self, command, **kwargs):
        return self.adb("shell", "-T", command, **kwargs).decode("utf-8", errors="replace")

    def get(self, key):
        return self.sh(f"getprop {shlex.quote(key)}").rstrip("\r\n")

    def set(self, key, value):
        self.sh(f"setprop {shlex.quote(key)} {shlex.quote(value)}")
        if self.get(key) != value:
            raise RuntimeError(f"Odczyt {key} po setprop różni się od żądania")

    def verify(self):
        if self.adb("get-state").strip() != b"device":
            raise RuntimeError("Telefon jest niedostępny")
        if self.get("ro.product.device") != "talkman" or self.sh("id -u").strip() != "0":
            raise RuntimeError("Wymagany talkman z już aktywnym adb root")

    def stop(self):
        self.sh(f"am force-stop {series.PKG}")

    def restart(self):
        old = self.pid()
        self.sh("setprop ctl.restart qcamerasvr")
        for _ in range(20):
            now = self.pid()
            if now and now != old and self.get("init.svc.qcamerasvr") == "running":
                return
            time.sleep(0.5)
        raise RuntimeError("Brak nowego PID mm-qcamera-daemon po restarcie qcamerasvr")

    def pid(self):
        return self.sh("pidof mm-qcamera-daemon || true").strip()

    def prefs(self):
        return self.adb("exec-out", f"cat {PREFS}")

    def install(self, xml, owner_mode):
        owner, mode = owner_mode.split()
        setup = (f"umask 077; t=$(mktemp {PREFS}.abkit.XXXXXX) || exit 1; "
                 """trap 'rm -f "$t"' EXIT; """
                 f'cat > "$t" && chown {owner} "$t" && chmod {mode} "$t" && '
                 f'mv -f "$t" {PREFS} && restorecon {PREFS}')
        self.sh(setup, data=xml)
        if self.prefs() != xml:
            raise RuntimeError("Preferencje po zapisie mają inną treść")

    def directory(self):
        self.sh(f"test ! -L /sdcard/DCIM && test ! -L {PHONE} && test -d {PHONE}")

    def files(self):
        self.directory()
        return set(self.sh(f"ls -1 {PHONE}").splitlines())

    def storage(self):
        self.directory()
        root = ET.fromstring(self.prefs())
        values = {n.get("name"): n.get("value", n.text) for n in root}
        if (values.get("preference_save_location") != series.TEST_DIR
                or values.get("preference_using_saf") != "false"):
            raise RuntimeError("Ścieżka w preferencjach jest inna niż DCIM/LumiaCameraTest lub aktywne jest SAF")

    def start(self, camera):
        out = self.sh(f"input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; "
                      f"am start -W --ei android.intent.extras.CAMERA_FACING {camera} "
                      f"-n {series.PKG}/net.sourceforge.opencamera.MainActivity")
        if "Status: ok" not in out or "Error:" in out:
            raise RuntimeError(f"Nie uruchomiono Aparatu: {out.strip()}")

    def shutter(self):
        self.storage()
        focus = self.sh("dumpsys window | grep -m 1 'mCurrentFocus='")
        if f"{series.PKG}/net.sourceforge.opencamera.MainActivity" not in focus:
            raise RuntimeError("Migawka zablokowana. Wizjer Aparatu musi być na pierwszym planie.")
        self.sh("input keyevent KEYCODE_CAMERA")

    def mark(self, label):
        self.sh(f"log -t LumiaABKit {shlex.quote(label)}")

    def timestamp(self):
        stamp = self.sh("date '+%s.%N'").strip()
        if not re.fullmatch(r"\d+\.\d{9}", stamp):
            raise RuntimeError(f"Zegar telefonu zwrócił {stamp!r}")
        return stamp

    def log(self, stamp):
        return self.adb("logcat", "-d", "-b", "main", "-b", "system", "-b", "crash",
                        "-v", "threadtime", "-T", stamp, timeout=45)

    def collect(self, before, expected, target, timeout):
        deadline = time.monotonic() + timeout
        previous = {}
        stable_since = time.monotonic()
        sizes = {}
        while time.monotonic() < deadline:
            sizes = {}
            for name in sorted(self.files() - before):
                if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_.+-]*", name) or series.media_kind(name) not in MEDIA:
                    continue
                path = f"{PHONE}/{name}"
                size = self.sh(f"if [ ! -L {path} ] && [ -f {path} ]; then stat -c %s {path}; fi").strip()
                if size.isdecimal() and int(size) > 0:
                    sizes[name] = int(size)
            if sizes != previous:
                previous = sizes
                stable_since = time.monotonic()
            elif time.monotonic() - stable_since >= 4 and expected <= {series.media_kind(name) for name in sizes}:
                break
            time.sleep(1)
        else:
            missing = expected - {series.media_kind(name) for name in sizes}
            return [], sorted(missing or expected)
        pulled = []
        for name, size in sizes.items():
            remote = f"{PHONE}/{name}"
            self.directory()
            self.sh(f"test ! -L {remote} && test -f {remote}")
            path = target / name
            self.adb("pull", remote, str(path), timeout=120)
            if path.stat().st_size != size:
                raise RuntimeError(f"Zmiana rozmiaru {name} podczas pobierania")
            pulled.append(path)
        missing = expected - {series.media_kind(p.name) for p in pulled}
        return pulled, sorted(missing)


def save_original(phone, directory, keys, restart, temperature):
    phone.verify()
    phone.directory()
    phone.stop()
    phone.sh(f"test -f {PREFS} && test ! -L {PREFS} && test ! -e {PREFS}.bak && test ! -L {PREFS}.bak")
    xml = phone.prefs()
    if ET.fromstring(xml).tag != "map":
        raise RuntimeError("Brak prawidłowych preferencji wspólnych")
    owner_mode = phone.sh(f"stat -c '%u:%g %a' {PREFS}").strip()
    if not re.fullmatch(r"\d+:\d+ [0-7]{3,4}", owner_mode):
        raise RuntimeError("Nie udało się odczytać właściciela i trybu preferencji")
    if restart and (not phone.pid() or phone.get("init.svc.qcamerasvr") != "running"):
        raise RuntimeError("qcamerasvr musi działać przed próbą wymagającą restartu")
    backup = directory / "prefs-before.xml"
    backup.write_bytes(xml)
    state = {"serial": SERIAL, "mode": owner_mode, "properties": {k: phone.get(k) for k in sorted(keys)},
             "restart": restart, "pending": True, "temp": None,
             "fingerprint": phone.get("ro.build.fingerprint")}
    if temperature:
        phone.sh(f"test -w {TEMP} && test -r {TEMP}erature")
        state["temp"] = phone.sh(f"cat {TEMP}").strip()
        if state["temp"] not in {"Y", "N", "1", "0"}:
            raise RuntimeError("Nieznany stan parametru temperatury")
    write_json(directory / "restore.json", state)
    return xml, state


def restore(phone, directory, state):
    errors = []

    def attempt(label, function, *args):
        try:
            function(*args)
        except (OSError, RuntimeError, subprocess.SubprocessError) as error:
            errors.append(f"{label}: {error}")

    previous = signal.signal(signal.SIGINT, signal.SIG_IGN)
    try:
        # A fresh verification also prevents restoration against a different build target.
        phone.verify()
        if state.get("fingerprint") and phone.get("ro.build.fingerprint") != state["fingerprint"]:
            raise RuntimeError("Fingerprint od czasu zapisu stanu uległ zmianie")
        attempt("zamknięcie Aparatu", phone.stop)
        stopped = not errors
        for key, value in state["properties"].items():
            attempt(key, phone.set, key, value)
        if state["temp"] is not None:
            value = shlex.quote(state["temp"])
            attempt("temperatura", phone.sh, f"echo {value} > {TEMP} && test \"$(cat {TEMP})\" = {value}")
        if stopped:
            previous_errors = len(errors)
            attempt("preferencje", phone.install, (directory / "prefs-before.xml").read_bytes(), state["mode"])
            if len(errors) == previous_errors:
                attempt("kopię roboczą .bak", phone.sh, f"rm -f {PREFS}.bak")
        if state["restart"]:
            attempt("qcamerasvr", phone.restart)
        state.update(pending=bool(errors), errors=errors)
        write_json(directory / "restore.json", state)
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
        state.update(pending=True, errors=errors + [str(error)])
        write_json(directory / "restore.json", state)
        raise
    finally:
        signal.signal(signal.SIGINT, previous)
    if errors:
        raise RuntimeError("Przywracanie niepełne. " + " / ".join(errors))


def prepare_prefs(original, case, variant, suite):
    overrides = dict(series.SMOKE_BASE)
    if case.camera:
        # Mirror the rear reset for the front camera's own preference catalog.
        overrides = {("lumia_1_" + k[8:] if k.startswith("lumia_0_") else k): v
                     for k, v in overrides.items()}
        overrides.pop("flash_value_0", None)
    if case.mode == "mp4":
        overrides.update({k: v for k, v in dict(series.SMOKE)["smoke_rear_video"].items()
                          if k.startswith("preference_video_") or k == "is_video"})
        overrides[f"preference_capture_rate_{case.camera}"] = 1.0
        overrides[f"lumia_{case.camera}_video_fps"] = "default"
    prefix = f"lumia_{case.camera}_"
    iso = f"ISO{case.iso}" if case.iso else "auto"
    overrides.update(series.TEST_STORAGE)
    arc = case.arc or (suite == "cpp" and variant in {"ARC", "ARC_CPP"})
    overrides.update({"lumia_windows_arc": arc, "preference_hdr_save_expo": False,
                      "preference_iso": str(case.iso) if case.iso else "auto",
                      "preference_exposure": str(case.ev * 6),
                      f"flash_value_{case.camera}": "flash_" + case.flash})
    overrides.update({prefix + key: value for key, value in {
        "aspect": case.aspect, "format": "jpeg-dng" if case.mode == "raw" else "jpeg",
        "rich_capture": case.rich, "dynamic_flash": "on" if case.fnf else "off",
        "living_images": "off",
        "iso": iso, "ev": str(case.ev * 6), "zoom": case.zoom, "flash": "flash_" + case.flash,
    }.items()})
    if case.camera:
        # The catalog helper maps global ISO/EV/WB to rear keys unless already supplied.
        for key in ("iso", "ev", "wb"):
            overrides["lumia_0_" + key] = {"iso": "auto", "ev": "0", "wb": "auto"}[key]
    root = ET.fromstring(series.set_prefs(original.decode("utf-8"), overrides))
    # JPEG-only without ARC still needs Camera2 for the ISP/HAL tests.
    root.find("./*[@name='preference_camera_api']").text = "preference_camera_api_camera2"
    return ET.tostring(root, encoding="utf-8", xml_declaration=True)


def ask(message):
    answer = input(message + "\n[Enter = dalej, q = zakończ] ").strip().lower()
    if answer == "q":
        raise KeyboardInterrupt
    if answer:
        raise RuntimeError("Oczekiwano Enter lub q")


def apply_phase(phone, suite, variant, values, restart, token):
    phone.stop()
    for key, value in values.items():
        phone.set(key, token if value == "token" else value)
    if suite == "temp":
        phone.sh(f"echo {int(variant == 'TB')} > {TEMP}")
    if restart:
        phone.restart()


MARKER = re.compile(
    r"\b(?:ORIGINAL_(?:AF|LENS|CAF|AEC|GAMMA|AWB)\w*|RESTORE_NATIVE|NATIVE_AF_REQUEST|"
    r"AF_(?:POSTURE|VIEWPORT|DIAG)\w*|PDAF_\w*|ARC_\w*|FNF_\w*|AIS_LED\w*|"
    r"WINFLASH_\w*|LUMIA_FLASH\w*|HDR_\w*|LLF_\w*|RICH_\w*|WINDOWS_\w*|"
    r"ISP_\w*|GAMMA_\w*|TALKMAN_(?:CPP|ISO_ASF|SENSOR_TEMP)\w*|NATIVE_(?:AEC|GAMMA)\w*|"
    r"WIN_(?:FRONT_GAIN|GAIN_SPLIT)|WINOIS_HAL|WINEIS_\w*|KERNEL_WRITE_SUCCESS|"
    r"AVCEncoderParameters|Windows base CCM consumed|CONSUMED_\w+|LSC_GAIN_INPUT|WAIT_ORIGINAL_WINDOW|BRACKETING_MODE)\b")


def log_metrics(lines):
    found = Counter(marker for line in lines for marker in MARKER.findall(line))
    scans = [asdict(scan) for scan in parse_scans(lines)]
    flash_states = [int(match[1]) for line in lines
                    if (match := re.search(r"\bLUMIA_FLASH_STILL .*?\bflash=([0-4])\b", line))]
    rich = [line.partition("RICH_PLAN ")[2] for line in lines if "RICH_PLAN " in line]
    single = [line for line in lines if "RICH_CAPTURE_DECISION" in line]
    decisions = []
    for line in rich:
        match = re.search(r"\baccepted=(none|\d+)", line)
        if match:
            decisions.append({"3": "HDR", "9": "LLF", "none": "plan odrzucony"}.get(
                match[1], f"tryb {match[1]}"))
    if single:
        decisions.append("single")
    for mode in ("HDR", "LLF", "FNF"):
        for event, label in (("REQUEST", "żądanie"), ("APPLIED", "zastosowano"), ("FALLBACK", "fallback")):
            if found[f"{mode}_{event}"]:
                decisions.append(f"{mode}: {label}")
    return {"markery": dict(found), "AF": scans, "flash_camera2": flash_states,
            "flash_camera2_fired": (True if 3 in flash_states else False if flash_states and set(flash_states) <= {0, 2} else None),
            "decyzje": list(dict.fromkeys(decisions)), "rich_plan": rich, "rich_single": single}


def slanted_edge(y):
    import numpy as np

    if min(y.shape) < 24:
        raise ValueError("ROI krawędzi musi mieć co najmniej 24×24 px")
    if np.abs(np.diff(y, axis=0)).mean() > np.abs(np.diff(y, axis=1)).mean():
        y = y.T
    rows, cols = y.shape
    gradient = np.diff(y, axis=1)
    margin = max(3, cols // 8)
    peaks = np.argmax(abs(gradient[:, margin:-margin]), axis=1) + margin
    slope, intercept = np.polyfit(np.arange(rows), peaks + 0.5, 1)
    angle = math.degrees(math.atan(slope))
    if not 2 <= abs(angle) <= 15 or np.std(peaks - (slope * np.arange(rows) + intercept)) > 2:
        raise ValueError("Brak pojedynczej krawędzi o nachyleniu 2–15° w ROI")
    r, c = np.ogrid[:rows, :cols]
    bins = np.rint(4 * (c - intercept - slope * r) / np.hypot(1, slope)).astype(int)
    last = intercept + slope * (rows - 1)
    radius = min(80, int(min(intercept, last, cols - intercept, cols - last)) * 4 - 4)
    if radius < 24:
        raise ValueError("Za mało pola po obu stronach krawędzi")
    keep = abs(bins) <= radius
    indices = bins[keep] + radius
    count = np.bincount(indices, minlength=2 * radius + 1)
    good = count > 0
    esf = np.bincount(indices, weights=y[keep], minlength=len(count))
    esf = np.interp(np.arange(len(count)), np.flatnonzero(good), esf[good] / count[good])
    if esf[-1] < esf[0]:
        esf = esf[::-1]
    low, high = map(float, (np.median(esf[:radius // 3]), np.median(esf[-radius // 3:])))
    step = high - low
    if step < 0.03:
        raise ValueError("Za niski kontrast krawędzi")
    lsf = np.diff(esf) * np.hamming(len(esf) - 1)
    mtf = np.abs(np.fft.rfft(lsf))
    if mtf[0] <= 1e-8:
        raise ValueError("Niestabilna funkcja krawędzi")
    mtf /= mtf[0]
    freq = np.fft.rfftfreq(len(lsf), 0.25)
    below = np.flatnonzero((mtf < 0.5) & (freq <= 0.5))
    mtf50 = None
    if below.size:
        k = below[0]
        mtf50 = float(np.interp(0.5, mtf[k-1:k+1][::-1], freq[k-1:k+1][::-1]))
    return {"MTF50_cykl_px": mtf50, "kat_krawedzi_deg": angle,
            "overshoot_pct": float(100 * max(0, esf.max() - high) / step),
            "undershoot_pct": float(100 * max(0, low - esf.min()) / step)}


def flat_metrics(rgb, linear):
    import numpy as np
    from chart_analyze import de2000, lin_to_lab, luma

    y = luma(rgb)
    cb = (rgb[..., 2] - y) / 1.8556
    cr = (rgb[..., 0] - y) / 1.5748
    mean = float(luma(linear).mean())
    lab = lin_to_lab(linear.mean(axis=(0, 1)))
    rows, cols = np.indices(y.shape)
    plane = np.column_stack((np.ones(y.size), rows.ravel(), cols.ravel()))
    channels = np.stack((y, cb, cr), axis=-1).reshape(-1, 3)
    residual = channels - plane @ np.linalg.lstsq(plane, channels, rcond=None)[0]
    return {"Y_srednia_255": float(y.mean() * 255), "Y_srednia_liniowa": mean,
            "EV_wzgledem_18pct": math.log2(mean / 0.18) if mean > 0 else None,
            **dict(zip(("sigma_Y_255", "sigma_Cb_255", "sigma_Cr_255"),
                       map(float, residual.std(axis=0) * 255))),
            "WB_deltaE00": de2000(lab, (lab[0], 0, 0)),
            "WB_Lab": list(map(float, lab)),
            "klip_czern_pct": float(100 * (y <= 1 / 255).mean()),
            "klip_biel_pct": float(100 * (rgb.max(axis=2) >= 254 / 255).mean())}


def roi_pixels(rgb, box):
    h, w = rgb.shape[:2]
    x, y, width, height = box
    return rgb[round(y*h):round((y+height)*h), round(x*w):round((x+width)*w)]


def image_metrics(path, grey, edge, video_time=1):
    import io
    import numpy as np
    from PIL import Image, ImageOps
    from chart_analyze import luma, to_linear

    kind = series.media_kind(path.name)
    result = {"format": kind, "uwagi": [], "pomiary": {}}
    measurements = result["pomiary"]
    if kind == "dng":
        try:
            import rawpy
        except ImportError:
            result["uwagi"].append("DNG zachowany. Metryki DNG wymagają rawpy.")
            return result
        with rawpy.imread(str(path)) as raw:
            rgb = raw.postprocess(use_camera_wb=True, no_auto_bright=True, gamma=(1, 1),
                                  output_bps=16).astype(np.float32) / 65535
        encoding = "linear"
    else:
        if kind == "mp4":
            probe = subprocess.run(["ffprobe", "-v", "error", "-count_frames", "-show_streams",
                                    "-show_format", "-of", "json", str(path)], check=True,
                                   capture_output=True, timeout=180)
            result["wideo"] = json.loads(probe.stdout)
            frame = subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-ss", str(video_time),
                                    "-i", str(path), "-frames:v", "1", "-f", "image2pipe",
                                    "-c:v", "png", "pipe:1"], check=True, capture_output=True, timeout=45)
            result["czas_klatki_s"] = video_time
            source = io.BytesIO(frame.stdout)
        else:
            source = path
        with Image.open(source) as image:
            exif = image.getexif()
            fields = exif.get_ifd(34665) | dict(exif)
            for tag, name in ((33434, "EXIF_czas_s"), (34855, "EXIF_ISO")):
                if tag in fields and math.isfinite(float(fields[tag])):
                    measurements[name] = float(fields[tag])
            if 37385 in fields:
                result["flash_EXIF"] = int(fields[37385])
                result["flash_EXIF_fired"] = bool(result["flash_EXIF"] & 1)
            rgb = np.asarray(ImageOps.exif_transpose(image).convert("RGB"), dtype=np.float32) / 255
        encoding = "srgb"
    result["rozmiar_px"] = list(rgb.shape[1::-1])
    result["domena"] = encoding
    if grey:
        patch = roi_pixels(rgb, grey)
        if min(patch.shape[:2]) < 8:
            result["uwagi"].append("ROI szarej karty musi mieć co najmniej 8×8 px")
        else:
            measurements.update(flat_metrics(patch, to_linear(patch, encoding)))
    if edge:
        try:
            measurements.update(slanted_edge(luma(to_linear(roi_pixels(rgb, edge), encoding))))
        except ValueError as error:
            result["uwagi"].append(str(error))
    return result


def summarize(shots):
    groups = {}
    counts = Counter()
    for shot in shots:
        log = shot.get("log", {})
        counts.update(scan["status"] for scan in log.get("AF", []))
        for scan in log.get("AF", []):
            if scan["status"] == "completed":
                counts.update(["AF_sukces" if scan["final_state"] == 4 else "AF_niepowodzenie"])
                groups.setdefault("AF_ACK", []).append(scan["moves"])
            if scan["final_state"] == 4:
                groups.setdefault("AF_ms", []).append(scan["duration_ms"])
        counts.update(log.get("decyzje", []))
        fired = log.get("flash_camera2_fired")
        counts["Camera2_blysk" if fired else "Camera2_bez_blysku" if fired is False
               else "Camera2_blysk_nieustalony"] += 1
        counts["brak_pliku"] += bool(shot.get("brak"))
        for image in shot.get("media", {}).values():
            signature = "_".join(map(str, image.get("rozmiar_px", [])))
            group = f'{image["format"]}/{signature}'
            if "flash_EXIF_fired" in image:
                counts[f'{group} EXIF ' + ("błysk" if image["flash_EXIF_fired"] else "bez błysku")] += 1
            for key, value in image.get("pomiary", {}).items():
                if isinstance(value, (int, float)):
                    groups.setdefault(f"{group}/{key}", []).append(value)
    stats = {key: {"n": len(values), "mediana": median(values)} for key, values in groups.items()}
    if "AF_ms" in stats:
        values = sorted(groups["AF_ms"])
        stats["AF_ms"]["P90"] = values[math.ceil(0.9 * len(values)) - 1]
    return stats, counts


def report(directory, result):
    lines = ["# Lumia 950 RM-1104 · próba A/B", "",
             f'Źródło scen {result["plan"]}. Stan sesji **{result["stan"]}**.', "",
             "Różnica oznacza medianę wariantu minus medianę A w tej samej scenie i rozdzielczości.",
             "EV obrazu pochodzi z liniowej luminancji ROI. Stan błysku pochodzi z Camera2 lub EXIF.",
             ""]
    if result.get("blad"):
        lines += [f'Szczegóły przerwania · {result["blad"]}', ""]
    result["porownanie"] = {}
    for case, variants in result["przebiegi"].items():
        baseline, _ = summarize(variants.get("A", []))
        comparison = result["porownanie"][case] = {}
        lines += [f"## {case}", ""]
        for variant, shots in variants.items():
            stats, counts = summarize(shots)
            comparison[variant] = {"statystyki": stats, "liczniki": counts}
            for key, item in stats.items():
                if variant != "A" and key in baseline:
                    item["delta_wobec_A"] = item["mediana"] - baseline[key]["mediana"]
            lines += [f"### {variant}", "", "| Metryka | n | Mediana | P90 | Δ wobec A |",
                      "| --- | ---: | ---: | ---: | ---: |"]
            for key, item in stats.items():
                p90 = f'{item["P90"]:.3f}' if "P90" in item else "—"
                delta = f'{item["delta_wobec_A"]:+.3f}' if "delta_wobec_A" in item else "—"
                lines.append(f'| {key} | {item["n"]} | {item["mediana"]:.3f} | {p90} | {delta} |')
            lines += ["", ", ".join(f"{key} = {n}" for key, n in sorted(counts.items()) if n) or "Brak danych.", ""]
            notes = {note for shot in shots for note in shot.get("uwagi", [])}
            notes.update(note for shot in shots for image in shot.get("media", {}).values()
                         for note in image.get("uwagi", []))
            lines += [f"- {note}" for note in sorted(notes)]
            lines.append("")
    write_json(directory / "wyniki.json", result)
    (directory / "raport.md").write_text("\n".join(lines), encoding="utf-8")


def shot_log(phone, stamp, label, directory, shot):
    phone.mark(f"END {label}")
    log = phone.log(stamp)
    (directory / "logcat.txt").write_bytes(log)
    lines = log.decode(errors="replace").splitlines()
    start = next((i for i, line in enumerate(lines) if line.endswith(f"LumiaABKit: BEGIN {label}")), None)
    if start is None:
        shot["uwagi"].append("Brak markera BEGIN. Bufor mógł się przepełnić.")
        return
    end = next((i for i in range(start + 1, len(lines))
                if lines[i].endswith(f"LumiaABKit: END {label}")), None)
    if end is None:
        shot["uwagi"].append("Brak markera END. Log próby jest niepełny.")
        return
    shot["log"] = log_metrics(lines[start + 1:end])


def capture(phone, case, directory, label, options, shot):
    before = phone.files()
    stamp = phone.timestamp()
    phone.mark(f"BEGIN {label}")
    try:
        extra = "Przeostrz zgodnie ze sceną." if options["suite"] in {
            "af", "pdaf", "pdaf-bottom", "roi", "posture"} else ""
        if case.manual:
            phone.storage()
            ask(f"W aplikacji wykonaj zapis opisany w scenie i wróć po jego zakończeniu. {extra}")
        else:
            ask(f"Przygotuj następne ujęcie. {extra} Enter wyzwala migawkę.")
            phone.shutter()
            if case.mode == "mp4":
                print(f"Nagrywanie przez {case.seconds} s. Wykonaj ruch zgodnie ze sceną.", flush=True)
                time.sleep(case.seconds)
                phone.shutter()
        expected = {"raw": {"jpg", "dng"}, "jpg": {"jpg"}, "mp4": {"mp4"}}[case.mode]
        media, missing = phone.collect(before, expected, directory, options["timeout"])
        shot["brak"] = missing
        shot["pliki"] = [path.name for path in media]
    finally:
        try:
            shot_log(phone, stamp, label, directory, shot)
        except (OSError, RuntimeError, subprocess.SubprocessError) as error:
            shot["uwagi"].append(f"Błąd zapisu logcat · {error}")
    for path in media:
        try:
            shot["media"][path.name] = image_metrics(path, options["grey"], options["edge"],
                                                     options["video_time"])
        except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
            shot["uwagi"].append(f"{path.name} · błąd analizy · {error}")
    if missing:
        raise RuntimeError(f"Brak oczekiwanego zapisu {', '.join(missing)} po {label}")


def diagnostics(phone, directory, suite, token):
    for name, command in (("camera.txt", "dumpsys media.camera"), ("sensors.txt", "dumpsys sensorservice"),
                          ("kernel.txt", "dmesg")):
        try:
            (directory / name).write_text(phone.sh(command), encoding="utf-8")
        except (RuntimeError, subprocess.SubprocessError) as error:
            (directory / name).write_text(f"Błąd odczytu · {error}\n", encoding="utf-8")
    if suite.startswith("pdaf"):
        pattern = f"/data/vendor/camera/pdaf-{token}-*.bin"
        for remote in phone.sh(f"ls -1 {pattern} 2>/dev/null || true").splitlines():
            if re.fullmatch(rf"/data/vendor/camera/pdaf-{re.escape(token)}-[0-9]+\.bin", remote):
                phone.sh(f"test ! -L {remote} && test -f {remote}")
                phone.adb("pull", remote, str(directory / Path(remote).name))


def execute_plan(phone, directory, plan, original, result, options):
    suite = options["suite"]
    phone.directory()
    result["rom"] = {"fingerprint": phone.get("ro.build.fingerprint"),
                     "pakiet": phone.sh(f"dumpsys package {series.PKG} | grep -m 1 versionCode=")}
    for case in options["cases"]:
        variants = result["przebiegi"][case.id] = {}
        for variant in options["variants"]:
            current = directory / case.id / variant
            current.mkdir(parents=True)
            shots = variants[variant] = []
            token = "ab" + uuid4().hex[:12]
            print(f"\n{suite}/{case.id}/{variant} · {case.scene}", flush=True)
            stamp = phone.timestamp()
            values = plan.variants[variant]
            if any(values.get(key) == "1" for key in ("persist.camera.pdaf.enable", "persist.camera.talkman.pdafmotor")):
                ask("Potwierdź wcześniejszy poprawny przebieg PDAF z samą obserwacją i zgodny obraz laboratoryjny.")
            result.setdefault("tokeny", {}).setdefault(case.id, {})[variant] = token
            apply_phase(phone, suite, variant, values, plan.restart, token)
            phone.install(prepare_prefs(original, case, variant, suite), options["state"]["mode"])
            phone.storage()
            phone.start(case.camera)
            ask("Potwierdź w UI folder DCIM/LumiaCameraTest, stronę aparatu i tryb. "
                f"Ustaw scenę oraz parametry wg opisu (ISO {case.iso or 'Auto'}, EV {case.ev:+}, "
                f"{case.aspect}, zoom {case.zoom}×, lampa {case.flash}, Rich {case.rich}). "
                "Odczekaj co najmniej 2 s stabilnego podglądu.")
            phone.storage()
            if suite in {"cpp", "colour2", "tone"}:
                (current / "wizjer.png").write_bytes(phone.adb("exec-out", "screencap", "-p"))
            if suite == "temp":
                samples = []
                for _ in range(36):
                    samples.append({"czas": phone.timestamp(), "odczyt": phone.sh(f"cat {TEMP}erature").strip()})
                    write_json(current / "temperatura.json", samples)
                    time.sleep(5)
            try:
                for index in range(1, (options["count"] or case.count) + 1):
                    target = current / f"{index:02}"
                    target.mkdir()
                    shot = {"nr": index, "media": {}, "uwagi": []}
                    shots.append(shot)
                    capture(phone, case, target, f"{token}-{index:02}", options, shot)
                    report(directory, result)
            finally:
                (current / "faza-logcat.txt").write_bytes(phone.log(stamp))
                if suite in {"pdaf", "pdaf-bottom", "posture", "colour2", "eis", "ois", "temp", "gain"}:
                    diagnostics(phone, current, suite, token)


def run_session(phone, directory, plan, result, options):
    original, state = save_original(phone, directory, plan.base, plan.restart, options.get("suite") == "temp")
    try:
        execute_plan(phone, directory, plan, original, result, options | {"state": state})
    finally:
        restore(phone, directory, state)


def box_arg(value):
    if value == "none":
        return None
    try:
        x, y, w, h = map(float, value.split(","))
    except ValueError as error:
        raise argparse.ArgumentTypeError("Podaj x,y,w,h lub none") from error
    if not (x >= 0 and y >= 0 and w > 0 and h > 0 and x + w <= 1 and y + h <= 1):
        raise argparse.ArgumentTypeError("ROI musi mieścić się w granicach 0–1")
    return x, y, w, h


def positive(value):
    number = int(value)
    if number < 1:
        raise argparse.ArgumentTypeError("Wymagana dodatnia liczba całkowita")
    return number


def load_restore(directory):
    state = json.loads((directory / "restore.json").read_text(encoding="utf-8"))
    supported = {key for plan in PLANS.values() for key in plan.base}
    if (state["serial"] != SERIAL or not re.fullmatch(r"\d+:\d+ [0-7]{3,4}", state["mode"])
            or state["properties"].keys() - supported or state["temp"] not in (None, "Y", "N", "1", "0")):
        raise ValueError("Nieprawidłowy plik przywracania")
    return state


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    listing = commands.add_parser("plan", help="Wypisz macierz offline")
    listing.add_argument("suite", nargs="?", choices=PLANS)
    run = commands.add_parser("run", help="Wykonaj interaktywną sesję na <SERIAL>")
    run.add_argument("suite", choices=PLANS)
    run.add_argument("--case", action="append", help="Identyfikator sceny, można powtarzać")
    run.add_argument("--variant", action="append", help="Wariant, można powtarzać. A jest dodawany automatycznie.")
    run.add_argument("--count", type=positive, help="Nadpisz liczbę powtórzeń")
    run.add_argument("--timeout", type=positive, default=120, help="Limit oczekiwania na pliki w sekundach")
    run.add_argument("--edge", type=box_arg, default=(0.44, 0.30, 0.12, 0.40))
    run.add_argument("--grey", type=box_arg, default=(0.16, 0.43, 0.12, 0.14))
    run.add_argument("--video-time", type=float, default=1.0, help="Czas próbki obrazu MP4 w sekundach")
    recovery = commands.add_parser("restore", help="Dokończ przywracanie z zapisanej sesji")
    recovery.add_argument("session", type=Path)
    args = parser.parse_args()
    if args.command == "plan":
        plans = {args.suite: PLANS[args.suite]} if args.suite else PLANS
        print(json.dumps({key: asdict(value) for key, value in plans.items()}, ensure_ascii=False, indent=2))
        return 0
    if args.command == "run":
        plan = PLANS[args.suite]
        case_ids = {case.id for case in plan.cases}
        variants = list(dict.fromkeys(["A", *(args.variant or plan.variants)]))
        if set(args.case or ()) - case_ids or set(variants) - plan.variants.keys():
            parser.error("Nieznany wariant lub scena. Zobacz polecenie plan.")
        if not math.isfinite(args.video_time) or args.video_time < 0:
            parser.error("--video-time wymaga skończonego czasu ≥ 0")
        cases = [case for case in plan.cases if not args.case or case.id in args.case]
        if any(case.mode == "mp4" for case in cases) and not all(map(shutil.which, ("ffmpeg", "ffprobe"))):
            parser.error("Sceny MP4 wymagają ffmpeg i ffprobe")
        try:
            import chart_analyze  # sprawdź zależności zanim zmienisz telefon
        except ImportError as error:
            parser.error(f"Wymagane NumPy i Pillow · {error}")
    try:
        with (KIT / ".phone.lock").open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            phone = Phone()
            if args.command == "restore":
                directory = args.session.resolve()
                if directory.parent != KIT / "runs":
                    raise ValueError("Podaj katalog sesji z abkit/runs")
                state = load_restore(directory)
                if state["pending"]:
                    restore(phone, directory, state)
                print("Przywrócono zapisany stan telefonu.")
                return 0
            for journal in (KIT / "runs").glob("*/restore.json"):
                if load_restore(journal.parent)["pending"]:
                    raise RuntimeError(f"Najpierw dokończ przywracanie sesji {journal.parent}")
            if plan.gate:
                ask(plan.gate)
            directory = KIT / "runs" / (datetime.now().strftime("%Y%m%d-%H%M%S") +
                                        f"-{args.suite}-{uuid4().hex[:6]}")
            directory.mkdir(parents=True, mode=0o700)
            print(f"Wyniki · {directory}", flush=True)
            print(f"ROI szarej karty {args.grey}, krawędzi {args.edge}.", flush=True)
            result = {"plan": plan.source, "serial": SERIAL, "stan": "w toku", "przebiegi": {},
                      "ustawienia": {v: plan.variants[v] for v in variants}, "czas_klatki_s": args.video_time,
                      "sceny": [asdict(c) for c in cases], "roi": {"szara": args.grey, "krawedz": args.edge}}
            try:
                run_session(phone, directory, plan, result, vars(args) | {"cases": cases, "variants": variants})
                result["stan"] = "zakończono"
            except BaseException as error:
                result["stan"] = "przerwano" if isinstance(error, KeyboardInterrupt) else "błąd"
                result["blad"] = str(error)
                raise
            finally:
                report(directory, result)
    except KeyboardInterrupt:
        print("Przerwano sesję.", file=sys.stderr)
        return 130
    except (OSError, RuntimeError, ValueError, EOFError, subprocess.SubprocessError) as error:
        print(f"Błąd · {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
