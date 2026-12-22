# W1 — Paczka wdrożenia na telefon: jądro + vendor + sepolicy + APK 9664 — RAPORT

Wykonawca: **Neon** (`gemini-4-neon-high`).  
Praca w całości **offline** (bez ADB, bez telefonu, bez fastboot/dd na urządzeniu, bez commitów; wgranie wykonuje Opus po zgodzie właściciela).  
Warunek startu zweryfikowany przed rozpoczęciem: `STAN ETAPU N6b: zakończony offline` (`rear-fix/neon-tuning/N6-wejscia-arc/RAPORT.md`).  
Graf `graphify query --graph graphify-out-src/graph.json` użyty przed inspekcją jądra; wszystkie buildy uruchomione pod `flock $WORK/.android-build.lock`.

---

## 1. Zawartość paczki `W1/deploy/` (skrót i sumy SHA-256)

Pełna tabela wszystkich 55 plików `/vendor` z etapem źródłowym, rozmiarem, SHA-256 i statusem względem telefonu znajduje się w [`W1/MANIFEST.md`](MANIFEST.md) oraz [`W1/deploy/new.sha256`](deploy/new.sha256).

### Główne artefakty

| Artefakt | Ścieżka w paczce | Rozmiar (B) | SHA-256 | Stan vs telefon |
|---|---|---:|---|---|
| **Nowe jądro `boot.img`** | `deploy/new/boot.img` | 10 375 168 | `<SHA>` | **ZMIENIONY** (vs E7 `072a831e4ecfc7e0…`) |
| **Punkt powrotu jądra E7** | `../E7-full-flash/boot-hill-full.img` | 10 375 168 | `<SHA>` | Nietknięty punkt powrotu |
| **APK 9664 (`org.lineageos.lumiacamera`)** | `deploy/apk/Aparat-Lumia-9664-w1.apk` | 8 141 356 | `b691dc4ad17085e483bf91bd2a6bf3ca8a57d3e644c5f8bf6829d5d723965a47` | **ZMIENIONY** (vs `9662-e8` `7dcd1cb6…`, cert ten sam `25b90711…03c4`) |
| **Suma plików `/vendor`** | `deploy/files.txt` + `deploy/new/vendor/...` | 55 plików | `deploy/new.sha256` (56 wpisów z `boot.img`) | **42** różniące się/nowe (realnie wgrywane), **13** identycznych (pomijane) |

### Kluczowe grupy plików `/vendor` (42 wgrywane vs 13 pomijanych)
- **Nowe pliki (3):** `vendor/bin/talkman-icaros-worker` (`ee0a14b75deff70d`, N6b), `vendor/etc/init/talkman-icarosd.rc` (`30a697ea1969648b`, N5b), `vendor/etc/init/talkman-ois.rc` (`64d3f8f3382be392`, F9).
- **SELinux i init (4 zmienione):** `vendor/etc/selinux/precompiled_sepolicy` (`ac99e067b45fb5ec`), `vendor/etc/selinux/vendor_sepolicy.cil` (`27f0a00b68f3153e`), `vendor/etc/selinux/vendor_property_contexts` (`95a0eb4d294ad231`), `vendor/etc/init/hw/init.talkman.camera.rc` (`51ac17f19700c0de`) — wszystkie z N5/N5b. (`vendor_file_contexts` niezmieniony od ROM v27.)
- **HAL3, demony i biblioteki Talkman (10 zmienionych):** `camera.msm8992.so` (`74a4e498ca130aed`, N6b+W1), `talkman-icarosd` (`ee1ef21236d947b8`, N6b+W1), `talkman-stock-awbd` (`2032eb740cab1f5b`, F7), `libmmcamera_mot_imx230_longexp.so` (`66fcde20b60f4be7`, N2 — zachowuje pełny kod Hill `TALKMAN_HILL_VENDOR`), `libtalkman_sensor_ack.so` (`816d272b35d85440`, N6b+W1), `libtalkman_windows_af.so` (`8e1f2e0318ffc601`, N2), `libtalkman_windows_awb.so` (`18077386e11796fd`, F7), `libtalkman_windows_color.so` (`423aba06458754d8`, F7), `libtalkman_windows_gamma.so` (`887473a0b3580cfb`, N6b), `libtalkman_windows_lsc.so` (`043bbf78828060c5`, N6b).
- **Tuning Chromatix ISP + CPP z N1 (25 zmienionych/nowych):** 16 bibliotek CPP (12 IMX230 + 4 OV5693) oraz 9 bibliotek ISP (7 IMX230 + 2 OV5693).
- **Bez zmian na telefonie (13, zachowane w sumie paczki — `deploy.sh` je pomija):** 3 pliki E7 `hill_flash` (`libflash_hill.so`, `talkman-hill-setup.sh`, `talkman-hill-flash.rc` skopiowane z `E7/deploy/new/`), 2 pliki E8 (`talkman-hwjpeg`, `libmmjpeg_interface.so`), 2 pliki F5 (`talkman-icaros-direct-analyzer` `100803b4a73a0792`, `talkman-icaros-dng`), 3 pliki 1214 (`talkman-stock-afd`, `talkman-stock-lscd`, `libmmcamera_ducati.so`), 3 pliki 1212b (`talkman-stock-af.rc`, `libmmcamera_isp_ltm44.so`, `libtalkman_wineis_warp.so`).
- **Sprawdzenie `/system/`, `/data/vendor/` oraz `vendor.prop`/`build.prop`:**
  - Żaden etap od 12.12 nie zmodyfikował źródeł `android-19/system/` ani `frameworks/`.
  - Pliki `/data/vendor/...` (w tym `hill_btable.txt`) wykluczone z paczki.
  - Jedyny wpis w `device/msft/talkman/{vendor,system}.prop` różniący się od `out/.../build.prop` to `persist.camera.talkman.cafrgb=1` (z 12.12), który jest już aktywny jako trwały prop na telefonie (`phone/deploy-F5/phone-backup/props.txt`); nie ma potrzeby nadpisywania `vendor/build.prop`.

---

## 2. Budowa jądra i `W1/deploy/new/boot.img`

1. **Weryfikacja bazy E7:** drzewo `android-19/kernel/mmo/msm8994` było w dokładnym stanie E7 (`patch -R --dry-run -F0` dla `E7/patches/01-kernel-hill-win-flash.patch` PASS, brak zmian po 17.12 13:49). Kopie sprzed edycji zapisano w `W1/orig/{talkman_eaca_actuator.inc,msm_sensor.c}`.
2. **Nałożone łatki pending (zapisane łącznie jako `W1/patches/01-kernel-w1-ois-cci-ack.patch`):**
   - `F9-ois-redeye/pending/kernel-ois-powerdown-standby.patch` (`--dry-run -F0` PASS) → `talkman_eaca_actuator.inc`: opt-in `talkman_eaca_ois_powerdown_standby` (domyślnie `0`).
   - `N6-wejscia-arc/pending/kernel-cci-sof-ack.patch` (`--dry-run -F0` PASS) → `msm_sensor.c`: opt-in `talkman_cci_ack_stamp` (domyślnie `0`) + read-only `talkman_cci_ack_last`.
   - **Dostosowanie do Linuksa 3.10.108 (1 linia w `msm_sensor.c:153` oraz w `N6/pending/kernel-cci-sof-ack.patch` — uwaga #1 z przeglądu N6b Opusa):** funkcja `ktime_get_ns()` pojawiła się dopiero w Linuksie 3.17 (błąd kompilacji `-Werror=implicit-function-declaration`); zastąpiona równoważnym `(u64)ktime_to_ns(ktime_get())` (ten sam zegar monotoniczny `CLOCK_MONOTONIC` w ns), a sam plik `N6/pending/kernel-cci-sof-ack.patch` zaktualizowano synchronicznie (`patch -R --dry-run -F0` PASS).
3. **Kompilacja i pakowanie (`scripts/build-kernel-w1.sh`, `scripts/pack-boot-w1.sh`):**
   - Kompilator: `aarch64-linux-android-4.9` (gcc 4.9) w `build-host/run-ubuntu` pod `flock`, `mmo_defconfig`, `TALKMAN_COMPAT_DTBS=1 TALKMAN_HILL_FLASH=1`, wyjście izolowane w `W1/build/kernel-hill` (`out/target/product/talkman` i katalog E7 nietknięte). Zero ostrzeżeń w zmienionych plikach (`logs/kernel-w1.build2.log`).
   - Pakowanie: ramdysk, cmdline i offsety (`base=0x0`, `pagesize=4096`, `kernel_offset=0x8000`, `ramdisk_offset=0x2000000`, `tags_offset=0x1e00000`, `os_version=12.0.0`, `os_patch_level=2025-03`, `header_version=0`) identyczne z `E7/boot-hill-full.img` i głównym `boot.img` (kontrola: przepakowanie jądra E7 daje plik bajt w bajt identyczny z `E7/boot-hill-full.img`).
   - DTB: `talkman-camera-hill.dtb` (DTB E6) identyczny co do bajtu z E7 (`talkman-camera-duke.dtb: OK`, `cityman-preserved.dtb: OK`).
4. **Dowód zerowego wpływu i zgodności ABI modułów `.ko`:**
   - **50/50** niezmienionych obiektów `drivers/media/platform/msm/camera_v2/**/*.o` ma **identyczny kod maszynowy `objdump -d -r`** z E7 (0 różnic).
   - Oba nowe parametry (`talkman_eaca_ois_powerdown_standby`, `talkman_cci_ack_stamp`) znajdują się w sekcji `.bss` (`b` w `nm vmlinux`) → gwarantowana wartość początkowa `0` (`false`); disassembler `talkman_eaca_power_down` potwierdza pojedynczą instrukcję obejścia `cbz w0` przy wartości `0`.
   - `.config`, `UTS_RELEASE = "3.10.108-perf"` oraz cały `Module.symvers` są w 100% identyczne z E7 — wszystkie 17 istniejących modułów `/vendor/lib/modules/*.ko` (`vermagic=3.10.108-perf SMP preempt mod_unload modversions aarch64`) zachowuje pełną zgodność ABI.

---

## 3. Budowa i podpisanie APK 9664 (`Aparat-Lumia-9664-w1.apk`)

1. **Źródło izolowane:** `lumia-camera-app/build-re16-w1/opencamera` = `build-re16-n3` (baza `9662-e8` + JPEG q95 z N3) + zaktualizowana (uwaga #2 Opusa) łatka `N6-wejscia-arc/pending/opencamera-arcwin1to1.patch` (bit 6 v6 → `features & 128`, oddzielenie `strictRawMatch` od `arcstill=1`, osobne `queryFrontStrictMatchAsync()` dla kamery `"1"` ustawiające `if ((features & 128) != 0) strictRawMatch = true;` — bez czyszczenia `strictRawMatch` ustawionego przez `re16.arcstill=1`, gdy `arcwin1to1=0`) + podbicie `AndroidManifest.xml` do `versionCode="9664"`, `versionName="1.56.2-lumia.48-re16-w1"`. Łatki zapisano w `W1/patches/talkman_camera_app-re16-{n3-to-w1,e1-e5-e8-n3-w1}.patch`.
2. **Build offline:** JDK 17 + Gradle 8.13 + Android SDK 36 (`./gradlew --offline --no-daemon :app:assembleRelease`) → `BUILD SUCCESSFUL in 11s` (`logs/gradle-9664-assemble.log`).
3. **Podpis i weryfikacja:**
   - Podpisano wyłącznie skryptem `lumia-camera-app/sign-apk-re16.py` (`--ks-pass file:signing/password`, hasło nigdy nieodczytane/niewypisane/nielogowane).
   - `apksigner verify --verbose --print-certs`: **PASS** (`v2=true`, `v3=true`, certyfikat SHA-256 `25b90711c47a4da53101b253406d3757e59f204064d3059db9df0fbb8d3d03c4` — identyczny z `9662-e8` i `9663-n3`).
   - `aapt2 dump badging`: `org.lineageos.lumiacamera`, `versionCode='9664'`, `versionName='1.56.2-lumia.48-re16-w1'`.
   - Diff ZIP i DEX (`37 829 → 37 833` metod, `logs/apk-diff-9663-vs-9664.txt`): zmieniono wyłącznie `AndroidManifest.xml` (`9663→9664`), `LumiaWindowsArc` i `CameraController2` (+ profil ART i podpisy `META-INF`).
   - Testy jednostkowe (`logs/test-9664.log`): **JUnit 167/167 OK** + **`LumiaFocusMetricTest` PASS**.
   - Dotychczasowe APK (`9662-e8`, `9663-n3`) i prebuilt w `android-19/**` pozostały nietknięte.

---

## 4. Skrypty `deploy.sh` / `rollback.sh`, testy na sucho i regresje

- **`W1/deploy/deploy.sh`:** `wait-for-device` → `root` → kontrola partycji `/dev/block/mmcblk0p37` → kopia `props.txt` i `boot.img` (`exec-out dd`) → weryfikacja SHA bieżącego `boot` == E7 `072a831e…` (inaczej stop, chyba że `FORCE=1`) → porównanie SHA wszystkich 55 plików z `files.txt`, kopia nadpisywanych do `phone-backup/` (fail-closed) oraz spis nowo dodawanych do `phone-backup/new-files.txt` → `mount -o rw,remount /vendor` → `push` wyłącznie różniących się plików → `chown` (`0:2000`/`0:0`) + `chmod` (`0755`/`0644`) per plik + `restorecon -R` + `sync` → pełna weryfikacja SHA-256 → `dd` nowego `boot.img` + weryfikacja odczytu zwrotnego → kopia `app-before.apk` + `install -r` APK 9664 + weryfikacja `versionCode=9664` → `reboot`. Żaden nowy prop `re16.*` nie jest włączany (wszystkie domyślnie `0`).
- **`W1/deploy/rollback.sh`:** wyłącza opt-in propy i parametry jądra → przywraca nadpisane pliki z `phone-backup/` (z weryfikacją SHA) → usuwa **wyłącznie** pliki z `phone-backup/new-files.txt` (nie narusza plików pominiętych przy wgraniu!) → `restorecon -R` → przywraca partycję `boot` z `phone-backup/boot.img` (z weryfikacją odczytu) → przywraca APK z `phone-backup/app-before.apk` z flagą **`-r -d`** (niezbędną do downgrade `9664→9662`) → `reboot`.
- **Wynik `W1/run-checks.sh` (`logs/run-checks.log`):** **14/14 PASS (`ALL W1 CHECKS PASSED`)**, w tym pełny test na sucho `W1/tests/dry-run-deploy.sh` (atrapa `adb` w `PATH`):
  - `bash -n` obu skryptów: PASS.
  - Strażnik A (błędna partycja `mmcblk0p99`): odrzucony przed jakimkolwiek zapisem (exit 2).
  - Strażnik B (boot != E7 bez `FORCE=1`): odrzucony przed jakimkolwiek zapisem (exit 2).
  - Pełne wgranie na symulowanym telefonie: 13 kamieni milowych w ścisłej kolejności, dokładnie 42 wypchnięte pliki `/vendor` (0 z 13 niezmienionych), 55/55 zgodnych z `new.sha256`, odczyt zwrotny `boot` = `06efe136da1c3cf8…`, `new-files.txt` = 3 nowe pliki, `versionCode=9664`, zero `setprop re16.*`.
  - Ponowne uruchomienie (idempotentność): 0 plików `/vendor` wypchniętych.
  - Pełny rollback: 39 nadpisanych plików odtworzonych bajt w bajt, 13 pominiętych nienaruszonych, 3 nowe usunięte, `boot` odtworzony do E7 `072a831e…`, APK 9662 odtworzone z `-r -d`.
- **Uwagi z ponownego przeglądu N6b (Opus 20:25) — wszystkie 3 wdrożone i zweryfikowane:**
  1. `ktime_to_ns(ktime_get())` w jądrze `msm_sensor.c` i w `N6/pending/kernel-cci-sof-ack.patch`.
  2. `if ((features & 128) != 0) strictRawMatch = true;` w `N6/pending/opencamera-arcwin1to1.patch` + przebudowa i ponowny podpis `Aparat-Lumia-9664-w1.apk` (`b691dc4ad17085e4…`).
  3. Priorytet źródeł w `arc_frame_v2_store()` (`talkman_arc_win1to1.h`: `if (f->source < frames[i].source) return;` — `sof-ack > f3-pix4 > iso-split`), nowe testy w `N6/tests/test_win1to1_core.c`, przebudowa modułów N6 pod `flock`, aktualizacja `N6/modules.sha256` oraz pełne `N6/run-checks.sh` **7/7 PASS (`rc=0`, `logs/n6-run-checks-w1.log`)**.
- **Regresje (`logs/reg-*.log`):** `codex-p2` (`rc=0`), `neon-p3` (`rc=0`), `front-colour-start` (`rc=0`), `N3` (`rc=0`), `N6` (`rc=0`, 7/7 PASS) — zero regresji.

---

## 5. Ryzyka i granice „NIE 1:1 z Windows”

1. **Rozmiar obrazu `boot.img`:** `10 375 168` B (~9,89 MiB) — identyczny z E7, mieści się z dużym zapasem w partycji `mmcblk0p37` (`35 651 584` B = 34 MiB, zajęte 29,1%).
2. **Moduły jądra `.ko`:** brak niezgodności — `UTS_RELEASE="3.10.108-perf"` i cały `Module.symvers` są bitowo identyczne z E7 (wszystkie 17 modułów z `/vendor/lib/modules/` zachowuje zgodność ABI).
3. **Para ABI N6b (`talkman-icarosd` + `talkman-icaros-worker`):** oba pliki trafiają do paczki i są wgrywane razem (przy `arcwin1to1=0` daemon nadal używa 168 B v1, ale dla `=1` wymagany jest nowy worker 184 B v2).
4. **SELinux na pierwszym boocie po wgraniu:** nowa polityka N5/N5b dodaje etykiety `sysfs_cpu_scaling_min_freq` i `sysfs_kgsl_min_pwrlevel` (relabeling przy każdym starcie); krok 0 `PROCEDURA-TESTU.md` weryfikuje 0 nowych AVC przy wszystkich propach = 0.
5. **Nowe ścieżki sprzętowe jądra (`talkman_eaca_ois_powerdown_standby`, `talkman_cci_ack_stamp`, lampa Hill E7):** domyślnie **wyłączone (= 0)**; pierwsze testy na sprzęcie opisano po kolei w [`W1/PROCEDURA-TESTU.md`](PROCEDURA-TESTU.md) (lampa Hill nadal wymaga procedury E7 kroki 1–6 od 150 mA bez ACK).
6. **APK 9664 domyślne JPEG q95 (N3):** przy aktualizacji `install -r` istniejące `SharedPreferences` z zapisanym wcześniej `preference_quality="90"` nie są nadpisywane (wymagane wyczyszczenie danych aplikacji lub ręczny wybór „Wysoka (95)” w teście Kroku 1).
7. **„NIE 1:1 z Windows”:** sam etap W1 jest paczką wdrożeniową i nie wprowadza nowych heurystyk (obowiązują granice udokumentowane w `LUKI.md` dla E7, F6–F9, N1–N6b). Odczyt nowego znacznika jądra `talkman_cci_ack_last` po stronie przestrzeni użytkownika (`sensor_ack.c`) pozostaje odłożony do osobnej integracji — w W1 dostępny jest interfejs sysfs do ręcznej weryfikacji z Kroku 9 `PROCEDURA-TESTU.md`.

---

## Blokady i porządki
Wszystkie blokady `Neon | W1` w `rear-fix/LOCKS.md` zostały zwolnione; wiersz `W1-paczka-wdrozenia` w `KOLEJKA-1do1.md` zaktualizowany.

STAN ETAPU W1: zakończony offline
