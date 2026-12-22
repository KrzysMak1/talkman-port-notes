#!/usr/bin/env python3
"""Assemble W1/deploy/{files.txt, new/, new.sha256} and W1/MANIFEST.md from all stages since 12.12."""
import hashlib
import os
import re
import shutil
from pathlib import Path

WORK = Path("$WORK")
OUT = WORK / "android-19/out/target/product/talkman"
RE16 = WORK / "camera-re16-20261211"
RF = RE16 / "rear-fix"
E7_NEW = RF / "codex-stages/E7-full-flash/deploy/new"
W1 = RF / "codex-stages/W1-paczka-wdrozenia"
DEPLOY = W1 / "deploy"
NEW_DIR = DEPLOY / "new"


def sha256(p: Path) -> str:
    h = hashlib.sha256()
    with p.open("rb") as f:
        for ch in iter(lambda: f.read(65536), b""):
            h.update(ch)
    return h.hexdigest()


def load_manifest_shas(path: Path) -> dict[str, str]:
    res: dict[str, str] = {}
    if not path.exists():
        return res
    for line in path.read_text(errors="replace").splitlines():
        s = line.strip()
        if not s or s.startswith("#"):
            continue
        parts = s.split()
        if len(parts) >= 2 and re.fullmatch(r"[0-9a-f]{16,64}", parts[0]):
            p = parts[1].lstrip("./")
            p = re.sub(r"^android-19/out/target/product/talkman/", "", p)
            p = re.sub(r"^out/target/product/talkman/", "", p)
            p = re.sub(r"^modules/", "", p)
            if p.startswith(("vendor/", "system/", "system_ext/", "product/")):
                res[p] = parts[0]
        else:
            mm = re.search(r"((?:vendor|system|system_ext|product)/[^\s]+)$", s)
            if mm:
                res[mm.group(1)] = ""
    return res


STAGE_ORDER = [
    ("deploy-1212", RF / "deploy-1212/new.sha256"),
    ("deploy-p2", RF / "deploy-p2/files.txt"),
    ("deploy-1212b", RF / "deploy-1212b/new.sha256"),
    ("deploy-1212c", RF / "deploy-1212c/new.sha256"),
    ("deploy-1212d", RF / "deploy-1212d/new.sha256"),
    ("deploy-1212e", RF / "deploy-1212e/new.sha256"),
    ("deploy-1213a", RF / "deploy-1213a/new.sha256"),
    ("deploy-1213b", RF / "deploy-1213b/new.sha256"),
    ("deploy-1213c", RF / "deploy-1213c/new.sha256"),
    ("deploy-E1", RF / "deploy-E1/new.sha256"),
    ("deploy-1214", RF / "deploy-1214/new.sha256"),
    ("E6-hill-flash", RF / "codex-stages/E6-hill-flash/SHA256SUMS"),
    ("E7-full-flash", RF / "codex-stages/E7-full-flash/deploy/new.sha256"),
    ("E8-hw-jpeg", RF / "codex-stages/E8-hw-jpeg/deploy/new.sha256"),
    ("F2-poziom1", RF / "codex-stages/F2-poziom1/modules.sha256"),
    ("F3-dng-pomiar", RF / "codex-stages/F3-dng-pomiar/modules.sha256"),
    ("F4-isp-bpc-clarity", RF / "codex-stages/F4-isp-bpc-clarity/modules.sha256"),
    ("F5-cpp-role", RF / "codex-stages/F5-cpp-role/modules.sha256"),
    ("deploy-F5", RE16 / "phone/deploy-F5/new.sha256"),
    ("F6-lampa-awb", RF / "codex-stages/F6-lampa-awb/modules.sha256"),
    ("N1-neon", RF / "neon-tuning/N1/modules.sha256"),
    ("F9-ois-redeye", RF / "codex-stages/F9-ois-redeye/modules.sha256"),
    ("F7-kolor-heurystyki", RF / "codex-stages/F7-kolor-heurystyki/modules.sha256"),
    ("N2-neon", RF / "neon-tuning/N2/modules.sha256"),
    ("F8-arc-wejscia", RF / "codex-stages/F8-arc-wejscia/modules.sha256"),
    ("N5-worker-zsl", RF / "neon-tuning/N5-worker-zsl/modules.sha256"),
    ("F11-n5-poprawki", RF / "codex-stages/F11-n5-poprawki/modules.sha256"),
    ("N6-wejscia-arc (N6b)", RF / "neon-tuning/N6-wejscia-arc/modules.sha256"),
]

PHONE_LAYERS = [
    ("deploy-1212", RF / "deploy-1212/new.sha256"),
    ("deploy-1212b", RF / "deploy-1212b/new.sha256"),
    ("deploy-1212c", RF / "deploy-1212c/new.sha256"),
    ("deploy-1212d", RF / "deploy-1212d/new.sha256"),
    ("deploy-1212e", RF / "deploy-1212e/new.sha256"),
    ("deploy-1213a", RF / "deploy-1213a/new.sha256"),
    ("deploy-1213b", RF / "deploy-1213b/new.sha256"),
    ("deploy-1213c", RF / "deploy-1213c/new.sha256"),
    ("deploy-1214", RF / "deploy-1214/new.sha256"),
    ("E7", RF / "codex-stages/E7-full-flash/deploy/new.sha256"),
    ("E8", RF / "codex-stages/E8-hw-jpeg/deploy/new.sha256"),
    ("F5", RE16 / "phone/deploy-F5/new.sha256"),
]

phone_state: dict[str, tuple[str, str]] = {}
for lname, lpath in PHONE_LAYERS:
    for fp, sh in load_manifest_shas(lpath).items():
        if sh:
            phone_state[fp] = (lname, sh)

all_files: set[str] = set()
stage_hits: dict[str, list[tuple[str, str]]] = {}
for sname, spath in STAGE_ORDER:
    for fp, sh in load_manifest_shas(spath).items():
        all_files.add(fp)
        stage_hits.setdefault(fp, []).append((sname, sh))

# Clean previous vendor/system copies inside NEW_DIR, preserving boot.img
for sub in ("vendor", "system", "system_ext", "product"):
    p = NEW_DIR / sub
    if p.exists():
        shutil.rmtree(p)

rows = []
sha_lines = []
file_list = []

for fp in sorted(all_files):
    src = OUT / fp
    src_origin = "out/"
    if not src.exists():
        alt = E7_NEW / fp
        if alt.exists():
            src = alt
            src_origin = "E7/deploy/new/"
        else:
            raise FileNotFoundError(f"Missing source for {fp}")
    dst = NEW_DIR / fp
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dst)
    cur_sha = sha256(dst)
    size = dst.stat().st_size

    # Match latest stage producing this exact SHA
    matched_stage = None
    for sname, sh in reversed(stage_hits[fp]):
        if sh and (cur_sha.startswith(sh) or sh.startswith(cur_sha[:16])):
            matched_stage = sname
            break
    if not matched_stage:
        matched_stage = stage_hits[fp][-1][0]

    p_layer, p_sha = phone_state.get(fp, ("brak/ROM", ""))
    if p_sha and cur_sha.startswith(p_sha):
        status = f"BEZ ZMIAN (= {p_layer})"
        will_push = False
    elif p_sha:
        status = f"**ZMIENIONY** (vs {p_layer} `{p_sha[:12]}`)"
        will_push = True
    else:
        status = "**NOWY / NIEWGRANY** (vs ROM/F5)"
        will_push = True

    file_list.append(fp)
    sha_lines.append(f"{cur_sha}  {fp}")
    rows.append((fp, matched_stage, src_origin, size, cur_sha, status, will_push))

# Write files.txt
(DEPLOY / "files.txt").write_text("\n".join(file_list) + "\n")

# Include boot.img and APK in new.sha256 (separate checksums section or all artifacts)
boot_p = NEW_DIR / "boot.img"
apk_p = DEPLOY / "apk/Aparat-Lumia-9664-w1.apk"
boot_sha = sha256(boot_p)
apk_sha = sha256(apk_p)
boot_size = boot_p.stat().st_size
apk_size = apk_p.stat().st_size

# new.sha256 covers everything in new/ (relative to deploy/new/)
new_sha_lines = [f"{boot_sha}  boot.img"] + sha_lines
(DEPLOY / "new.sha256").write_text("\n".join(new_sha_lines) + "\n")
(DEPLOY / "apk.sha256").write_text(f"{apk_sha}  apk/Aparat-Lumia-9664-w1.apk\n")

# Build MANIFEST.md
n_push = sum(1 for r in rows if r[6])
n_same = sum(1 for r in rows if not r[6])

md = []
md.append("# W1 — MANIFEST paczki wdrożeniowej (jądro + vendor + sepolicy + APK 9664)\n")
md.append("Data złożenia: 19.12.2026 (offline, bez podłączania telefonu).\n")
md.append("Stan odniesienia na telefonie: jądro **E7** (`boot-hill-full.img`, `072a831e4ecfc7e0…`), "
          "vendor **E8** (`E8-hw-jpeg/deploy/`) + **F1–F5** (`phone/deploy-F5/`, 30 plików z 18.12 15:51), "
          "APK **9662-e8** (`7dcd1cb681117e2f…`).\n")
md.append("## 1. Partycja boot i aplikacja APK\n")
md.append("| Artefakt w `W1/deploy/` | Etap źródłowy | Rozmiar (B) | SHA-256 | Stan vs telefon |")
md.append("|---|---|---:|---|---|")
md.append(f"| `new/boot.img` (→ `/dev/block/mmcblk0p37`) | W1 (E7 hill + F9 OIS standby + N6b CCI SOF ACK) | {boot_size} | `{boot_sha}` | **ZMIENIONY** (vs E7 `072a831e4ecf…`) |")
md.append(f"| `apk/Aparat-Lumia-9664-w1.apk` (`org.lineageos.lumiacamera`) | W1 (9662-e8 + N3 q95 + N6b `arcwin1to1`) | {apk_size} | `{apk_sha}` | **ZMIENIONY** (vs `9662-e8` `7dcd1cb68111…`, cert ten sam `25b90711…03c4`) |")
md.append("")
md.append("## 2. Pliki partycji `/vendor` (`deploy/files.txt`, suma wszystkich etapów od 12.12)\n")
md.append(f"Łącznie w `files.txt`: **{len(rows)}** plików — w tym **{n_push}** różniących się od stanu wgranego (realnie wgrywane przez `deploy.sh`) oraz **{n_same}** identycznych z telefonem (pomijane przez `deploy.sh` po porównaniu SHA-256).\n")
md.append("Brak plików `/system/` (żaden etap od 12.12 nie zmodyfikował źródeł `system/` ani `frameworks/`). "
          "Brak plików `/data/vendor/...` (celowo wykluczone z paczki). "
          "`vendor_file_contexts` nie zmienił się od ROM v27 (12-07). "
          "Pliki `device/msft/talkman/{vendor,system}.prop` mają od 12.12 wyłącznie jeden wpis nieobecny w `out/.../build.prop` "
          "(`persist.camera.talkman.cafrgb=1`), który jest już ustawiony jako trwały prop na telefonie (`phone/deploy-F5/phone-backup/props.txt`) — "
          "nie ma potrzeby nadpisywania `/vendor/build.prop` (gdyby po factory reset brakowało propa: `setprop persist.camera.talkman.cafrgb 1`).\n")
md.append("> **Uwaga (N6b ABI):** `vendor/bin/talkman-icarosd` (`0e08d903…`) i `vendor/bin/talkman-icaros-worker` (`ee0a14b7…`) muszą zostać wgrane razem "
          "(przy `re16.arcwin1to1=0` daemon wysyła 168 B v1, przy `=1` wysyła 184 B v2). "
          "Pliki `libflash_hill.so`, `talkman-hill-setup.sh` i `talkman-hill-flash.rc` pochodzą z wariantu E7 (`TALKMAN_HILL_FLASH=true`, celowo usunięte z `out/` w E7) i są już na telefonie; `libmmcamera_mot_imx230_longexp.so` z N2 zawiera zarówno pełny kod Hill (`TALKMAN_HILL_VENDOR`), jak i tryby N2.\n")
md.append("| # | Ścieżka na urządzeniu | Etap źródłowy | Źródło kopii | Rozmiar (B) | SHA-256 | Stan vs telefon |")
md.append("|---:|---|---|---|---:|---|---|")
for idx, (fp, stage, origin, sz, sh, status, will_push) in enumerate(rows, 1):
    md.append(f"| {idx} | `/{fp}` | {stage} | `{origin}` | {sz} | `{sh}` | {status} |")

md.append("\n## 3. Pliki pominięte (celowo poza paczką)\n")
md.append("- `/data/vendor/camera/hill_btable.txt` (dane kalibracyjne egzemplarza — lokalne, wgrane w E7, nigdy w paczce ogólnej).")
md.append("- `/vendor/build.prop` i `/system/build.prop` (jedyną różnicą względem `out/` jest `persist.camera.talkman.cafrgb=1`, już aktywne na telefonie; unika ruszania fingerprintu ROM).")
md.append("- `/vendor/lib/modules/*.ko` (17 modułów z ROM 12.12; `UTS_RELEASE=\"3.10.108-perf\"` i cały `Module.symvers` jądra W1 są w 100% identyczne z E7 — pełna zgodność ABI bez ruszania modułów).")
md.append("- `/vendor/etc/selinux/vendor_file_contexts` (źródło `file_contexts` niezmienione od 29.11 / ROM v27).")
md.append("- `/vendor/ueventd.rc` (jak w E7: nie było wgrywane; `ueventd.talkman.rc` z E6 ma wpis `flash-torch 0660 system camera` dla przyszłego pełnego buildu ROM, natomiast w E7/W1 uprawnienia lampy Hill obsługuje `talkman-hill-setup.sh` / root lub `chmod`).")
md.append("")

(W1 / "MANIFEST.md").write_text("\n".join(md))
print(f"Assembled {len(rows)} vendor files ({n_push} diff/new, {n_same} same) + boot.img + APK 9664.")
print(f"boot.img: {boot_sha} ({boot_size} B)")
print(f"APK 9664: {apk_sha} ({apk_size} B)")
