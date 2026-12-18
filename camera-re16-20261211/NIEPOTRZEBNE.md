# Co na dysku jest już niepotrzebne – przegląd 13.12.2026 (nic nie usunięto)

Dysk /home: 959 GB, zajęte 746 GB, wolne 205 GB. Lumia950 łącznie ok. 300 GB, z czego drzewo Androida 189 GB.

## 1. Duplikaty – bezpieczne do usunięcia (jest druga, sprawdzona kopia)
| Co | Rozmiar | Dlaczego zbędne |
|---|---|---|
| checkpoints/before-windows-20261030/phone-restore-session/original-Windows-RM1104-full.img (rozpakowany) | 31,3 GB | ta sama zawartość jest obok jako .img.gz (3,1 GB) i drugi raz w work/windows-restore-20261030/ – najpierw porównać sumę po rozpakowaniu |
| work/windows-restore-20261030/original-Windows-RM1104-full.img.gz | 3,1 GB | drugi egzemplarz tego samego .gz z checkpoints (zostawić jeden) |
| work/rom-current-20261124/ROM-12L-v*/twrp-work/*-unsigned.zip | ~0,9 GB × 7 | robocze, niepodpisane wersje; gotowe paczki są w twrp-final/ |
| work/flash-route/*-unsigned.zip, outputs/flash/ | ~1,4 GB | robocze paczki LineageOS 18.1, gotowa jest w outputs/rom/ i archiwum |
| dokumenty/ninja-przed-reorganizacja | 4,6 GB | pliki ninja budowania sprzed porządków 25.11 – odtwarzalne, nikt z nich nie korzysta |

## 2. Do odtworzenia jednym poleceniem – można usunąć, gdy brakuje miejsca
| Co | Rozmiar | Uwagi |
|---|---|---|
| work/android-19/out/target/product/talkman/symbols | 7,2 GB | symbole debugowania; potrzebne tylko do analizy crashy natywnych |
| work/android-19/out/…/lineage-19.1-20261207/20261210-*.zip, lineage_talkman-ota-eng.builder.zip | ~2,6 GB | kopie są w rom-current-20261124/ROM-12L-v25…v27 |
| work/rom-current-20261124/ROM-12L-v*/reference/ (system.raw.img itd.) | ~1,9 GB × 8 | rozpakowane obrazy do porównań, odtwarzalne z zip |
| work/rom-current-20261124/fourth-build, phone-20261120 | 0,7 + 5,0 GB | pośrednie budowania/rozpakowania z 24.11 (raport w REPORT.md tego katalogu) |
| work/final-firmware-validation, work/local-resources/extracted | 1,7 + 2,7 GB | rozpakowane system/vendor z walidacji ROM 18.1 |
| work/flash-12l-20261126/readback-v12…v26 | ~1 GB × 12 | odczyty partycji po każdym wgraniu (weryfikacja zakończona); zostawić readback-v27 |
| camera-re16-20261211: nagrania ekranu *.mp4 i klatki *.fr/ | 1,2 + 0,3 GB | dane pomiarowe; wnioski są w raportach (RGB w *.rgb); zostawić te, do których odwołują się raporty (ab*/, rear-start*/, scene-1213/) albo spakować |
| camera-re16-20261211/ghidra, rear-fix/*/ghidra | ~0,4 GB+ | projekty Ghidry – odtwarzalne z decomp/ skryptami |

## 3. Stare wersje – prawdopodobnie niepotrzebne (decyzja właściciela)
| Co | Rozmiar | Uwagi |
|---|---|---|
| ROM-12L-v13, v14, v21, v22, v23 (twrp-final, boot, zip) | ~1,7 GB każdy | zastąpione przez v25–v27; zostawić np. v23 i v27 jako punkty powrotu |
| checkpoints/before-windows-20261030/phone-backup (pełny Android 30.10, 7,3 GB gz) | 7,3 GB | nowsza pełna kopia z 20.11 (10,5 GB) – zostawić obie, jeśli miejsce pozwala; 30.10 to jeszcze LineageOS 18.1 |
| work/camera-parity-20261113/full-plan (r05-ois, r15-fnf, rear-video-iommu, raw-captures, before) | 17 GB | surowe dane prób z listopada; wnioski są w raportach i LUKI.md. Uwaga: makernote/zdjęcia Windows są w tym drzewie wykorzystywane przez Codex (r01-capture-tone) – nie ruszać do końca etapów E1–E6 |
| starsze katalogi rund aparatu camera-re10…re15, camera-12l-20261129, camera-feature-restore | ~3,3 GB | zastąpione przez RE16; graf graphify-out-full je indeksuje |
| work/lumia-camera-app: Aparat-Lumia-9647…9656.apk, backup-before-9648…9654 | <1,5 GB | stare APK; zostawić 9658/9659 i bieżący |
| 00-skroty/ROM-12L-v15, v16, v19, v20 | 0 | martwe dowiązania (katalogi nie istnieją) |

## 4. NIE usuwać
modem-efs-20261206/07/10 i efs-backup-20261127 (IMEI/kalibracja radia!), flash-12l-20261126/backup11 (stan sprzed 12L), checkpoints/before-windows-20261120 (pełny Android), jeden obraz Windows (.gz), DPP (kalibracja ekranu), ROM v27 + jedna starsza wersja, snapshot-20261212, rear-fix/deploy-*/phone-backup, decomp/ (binaria Windows), android-19/out/obj (przyspiesza budowanie – usunięcie = kilka godzin pełnego budowania).

Szacunek: kategoria 1 ≈ 46 GB, kategoria 2 ≈ 50 GB, kategoria 3 ≈ 30 GB.

## Wykonane 13.12.2026 (porządki-20261213.log)
Przeniesione do kosza (~57 GB, do przywrócenia z kosza, miejsce zwolni się po opróżnieniu kosza): kategoria 1 w całości oraz ROM-12L-v13, v14, v21, v22. Martwe skróty usunięte. Kategorie 2 i reszta 3 – nie ruszane (wolnego miejsca 205 GB, decyzja właściciela).
