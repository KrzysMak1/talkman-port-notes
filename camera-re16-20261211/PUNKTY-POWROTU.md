# Punkty powrotu – stan 13.12.2026, 19:45

Od najnowszego do najstarszego. Ścieżki względem `$WORK/`.

## A. Ustawienia na telefonie (bez wgrywania plików)
| Punkt | Plik | Jak wrócić |
|---|---|---|
| Propy przed aktywacją wszystkich poprawek (13.12 19:35) | camera-re16-20261211/phone/props-przed-aktywacja-20261213.txt | ustawić z pliku `setprop` + restart usług aparatu (lub telefonu) |
| Propy 13.12 rano | camera-re16-20261211/phone/props-before.txt | jw. |
| Propy 12.12 | camera-re16-20261211/phone/props-before.20261212.txt | jw. |
| Ustawienia aplikacji przed wyłączeniem Living Images | telefon: /data/local/tmp/lumiacamera_prefs.bak | force-stop aplikacji, skopiować do /data/data/org.lineageos.lumiacamera/shared_prefs/, chown 10095, restorecon |

Szybkie wyłączenie wszystkich poprawek RE16: ustawić każdy `persist.vendor.camera.talkman.re16.*` na 0 (frontstart też) i zrestartować usługi aparatu.

## B. Pliki vendor/boot wgrywane 12–13.12 (kopie z telefonu sprzed każdego wgrania)
Każdy katalog `camera-re16-20261211/rear-fix/deploy-*/phone-backup/` zawiera pliki z telefonu sprzed danego wgrania; `deploy.sh` wgrywa `new/`. Powrót do stanu sprzed pakietu = wgrać pliki z jego `phone-backup/` (te same ścieżki) i restart.
| Pakiet | Wgrany | Kopia sprzed | Zawartość |
|---|---|---|---|
| [phone/deploy-F5](phone/deploy-F5/) | 18.12 15:51 | 30 plików | F1–F5 offline (icarosd/analyzer/dng, HAL3, gamma, af/awb/lsc, awbd, sensor_ack, 16 chromatix CPP, init rc, sepolicy, property_contexts). Powrót: `phone/deploy-F5/rollback.sh`. Boot i aplikacja (9662) bez zmian. |
| deploy-1213c | 13.12 11:18 | 9 plików | poprawki po scenie (HAL3, af/awb/color/gamma, afd/awbd, icarosd) |
| deploy-1213b | 13.12 10:35 | 2 | HAL3 z DNG (luka 28) |
| deploy-1213a | 13.12 09:34 | 3 | start aparatów runda 4 |
| deploy-1212e | 13.12 09:02 | 18 | start runda 3 + Neon/Sonnet P4 |
| deploy-1212d | 12.12 21:23 | 5 | start runda 2 |
| deploy-1212c | 12.12 21:02 | 7 | zoom + start runda 1 |
| deploy-1212b | 12.12 20:36 | 28 | P2 + Neon P3 + orientacja przodu |
| deploy-1212 | 12.12 15:07 | 19 + **boot.img** | 17 plików + jądro (camif pad, VAF) – stan przed RE16 deploy |
Najwcześniejszy „czysty” stan przed tymi rundami = phone-backup z deploy-1212 (+ jego boot.img), a dla plików nieobecnych tam – phone-backup najwcześniejszego pakietu, który je zawiera.

## C. Źródła i binaria (komputer)
- camera-re16-20261211/snapshot-20261212/ – tarball źródeł device/camera, vendor+kernel, łatek i wgranych binariów z 12.12 (tylko do odczytu, SHA256SUMS).
- Kopie plików źródłowych sprzed edycji każdej rundy: rear-fix/*/orig*/ (front-colour-start/orig, orig2, orig3, orig4; neon-p3/orig, neon-p4/orig, luka28/orig, scene-fixes/orig, codex-p1/p2…; jądro: rear-fix/front/msm_isp44.c.orig).
- Repo publiczne: publish-prep/repos/android_device_msft_talkman i android_kernel_mmo_msm8994 – gałęzie lineage-19.1 (= re16-camera z 12.12), backup/pre-history-clean (lokalnie, nie wypychać).

## D. Pełne ROM-y (LineageOS 19.1, do wgrania przez TWRP/fastboot)
rom-current-20261124/ROM-12L-v23, v25, v26, **v27 (10.12.2026, baza obecnego telefonu)** – każdy: lineage-…-talkman.zip, twrp-final/…-lumia-twrp.zip, boot.img, recovery.img, SHA256SUMS.
Starsze: outputs/rom/ (LineageOS 18.1 z 25.10: zip, boot/system/vendor/recovery.img).

## E. Aplikacja aparatu
lumia-camera-app/: Aparat-Lumia-9647…9659.apk, AparatLumia-prebuilt-9658-backup.apk, backup-before-9648…9654(-src), sign-apk.py (podpis kluczem właściciela).

## F. Całe urządzenie / Windows
- Pełny obraz eMMC: Lumia950-RM1104-full.img (31,3 GB, suma zgodna) na dysku zewnętrznym BED03A96D03A54BD/Lumia950/BACKUP (obecnie niepodłączony) – local-resources/full-backup-sha256.json, backup-gpt.json.
- Windows: android-return-20261030/original-Windows-EFIESP.img, before-Android-current-EFIESP.img, saved-Android-recovery.img; windows-restore-20261030/backup; windows-backup-source/.
- Karta microSD: microsd-restore-20261029/card-backup.

# Cały projekt Lumii na komputerze ($PROJECT)

## G. Pełne obrazy telefonu (najmocniejsze punkty powrotu)
| Data | Co | Ścieżka |
|---|---|---|
| 20.11.2026 | pełny obraz eMMC Androida (31,3 GB surowo, 10,5 GB gz, sumy w PHONE-BACKUP-INFO) | projekt/checkpoints/before-windows-20261120/phone-backup/Android-current-full.img.gz |
| 30.10.2026 | pełny obraz eMMC Androida (7,3 GB gz) + recovery-twrp.img, DPP, GPT | projekt/checkpoints/before-windows-20261030/phone-backup/ |
| 30.10.2026 | pełny obraz oryginalnego Windows 10 Mobile (RM-1104) | projekt/checkpoints/before-windows-20261030/phone-restore-session/original-Windows-RM1104-full.img.gz (rozpakowany .img w koszu od 13.12; w work/windows-restore-20261030/ twarde dowiązanie do tego samego pliku) |
| – | obraz eMMC na dysku zewnętrznym (BED03A96D03A54BD, niepodłączony) | Lumia950/BACKUP/Lumia950-RM1104-full.img |
Instrukcje: 00-skroty/powrot-do-androida, 00-skroty/dzien-wgrania, projekt/work/windows-restore-20261030/CONTINUATION.md.

## H. Kopie partycji / danych
- 26.11.2026 przed wgraniem 12L: projekt/work/flash-12l-20261126/backup11/ (m.in. userdata.img.gz).
- 25.10.2026 pierwsze wgranie: kopie-telefonu-stare/flash-20261025-kopia-partycji/ (GPT, userdata.img.gz, logi), boot-magisk-20261025/ (boot-original.img, magisk-patched.img), old-recovery-boot.img, twrp-BACKUPS/<SERIAL>/ (kopia TWRP z LineageOS 18.1).
- Windows: DPP (kalibracja wyświetlacza) oryginalny i bieżący – projekt/work/windows-restore-20261030/backup/; EFIESP – projekt/work/android-return-20261030/*.img.

## I. ROM-y
- LineageOS 19.1 (12L): projekt/work/rom-current-20261124/ROM-12L-v23, v25–v27 (v13, v14, v21, v22 w koszu od 13.12) (+ ROM/ = pierwszy 12L, phone-20261120 = obraz systemu z telefonu).
- LineageOS 18.1: archiwum/rom-18.1-20260522/ (zip z 22.05), projekt/outputs/rom/ (25.10), 00-skroty/ROM-18.1-do-wycofania.
- 00-skroty: martwe skróty usunięte 13.12, dodane ROM-12L-v27-aktualny i punkty-powrotu.md.

## J. Kod i porządki
- projekt/checkpoints/*/project – migawki projektu 30.10 i 20.11; dokumenty/reorganizacja-20261125-oryginaly.tar.gz + reorganizacja-20261125.json (dziennik przeniesień); dokumenty/ninja-przed-reorganizacja.
- Repozytoria publiczne (publish-prep/repos/*): gałęzie lineage-19.1, re16-camera, backup/pre-history-clean.
