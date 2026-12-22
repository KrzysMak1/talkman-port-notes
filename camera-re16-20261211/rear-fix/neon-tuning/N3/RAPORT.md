# N3 (Neon) — JPEG q95 jak Windows: zbudowanie i podpisanie APK aparatu (pozycja 7 rankingu)

Projekt: Lumia 950 „talkman”, LineageOS 19.1, MSM8992.  
Katalog etapu: `camera-re16-20261211/rear-fix/neon-tuning/N3/`.  
Praca wyłącznie offline: bez ADB, bez telefonu, bez instalacji, bez flashowania, bez commitów, bez modyfikacji `android-19/**` ani `F10-architektura-plan/**`.

## 1. Przyczyna, dowód i baza źródłowa

- **Dowód Windows 10 Mobile (z N1 Zadanie 9 i E8):**
  - Rejestr Windows 10 Mobile: `SOFTWARE\Qualcomm\Camera\WIC\JpegQuality = 95`.
  - Referencyjne zdjęcia Windows 10 Mobile (`ours/jpeg-comparison-both.json` oraz `E8-hw-jpeg/tools/jpeginfo.py` na `WP_*.jpg`): **6/6** plików (4 tylne `5344×3008` + 2 przednie `2592×1456`) ma tablice kwantyzacji DQT Luma i Chroma równe standardowym tablicom IJG **q95** (`l1_err = 0` na wszystkich 128 współczynnikach).
  - W silniku JPEG HAL (`libmmqjpeg_codec.so:0x9cb8`, `QIQuantTable::setTable`) wzór kwantyzacji odpowiada dokładnie IJG (`50.0 / (100 - q)` dla `q >= 51`), więc ustawienie `CaptureRequest.JPEG_QUALITY = 95` z aplikacji daje dokładnie tablice IJG q95 w natywnym torze JPEG HAL (natomiast tor ARC w `LumiaWindowsArc.java` już wcześniej używał `95` zarówno programowo, jak i w helperze E8).
- **Luka w obecnej aplikacji `Aparat-Lumia-9662-e8.apk`:**
  - Katalog funkcji `app/src/main/assets/lumia_features.json:1033` deklarował już `"default": "95"` (`"Wysoka"`), ale rzeczywiste wartości domyślne w XML preferencji oraz w kodzie Java nadal wynosiły **`90`**:
    1. `app/src/main/res/xml/preferences_sub_photo.xml:36` — `android:defaultValue="90"` (używane przez `ArraySeekBarPreference`),
    2. `app/src/main/java/net/sourceforge/opencamera/MyApplicationInterface.java:660,668` — `sharedPreferences.getString(PreferenceKeys.QualityPreferenceKey, "90")` oraz fallback `image_quality = 90;`,
    3. `app/src/main/java/net/sourceforge/opencamera/cameracontroller/Camera2Settings.java:33` — `byte jpeg_quality = 90;`.
- **Ustalona dokładna baza aplikacji `9662-e8`:**
  - Drzewo `lumia-camera-app/build-re16-e8/opencamera` = bazowe `lumia-camera-app/opencamera` (`versionCode 9659`, `1.56.2-lumia.43`) + skumulowana łatka `E8-hw-jpeg/talkman_camera_app-re16-e1-e5-e8.patch` (zawierająca E1 EXIF, E4 `stillfast`/`videostart`, E5 i E8b HW JPEG + skalowanie; `versionCode 9662`, `1.56.2-lumia.46-re16-e8b`).
  - Referencyjne SHA-256 `Aparat-Lumia-9662-e8.apk`: `7dcd1cb681117e2f12aeeed1f83209e9b0cf5cb2d07680ea6f9c1b8462bfe2b8` (certyfikat SHA-256: `25b90711c47a4da53101b253406d3757e59f204064d3059db9df0fbb8d3d03c4`).
  - Łatka wejściowa `N1/pending/opencamera-jpeg-q95.patch` (`sha256=5a326e883f30b09e...`).
- **Blokada w `LOCKS.md`:** dodano wpis `lumia-camera-app/** | Neon | N3 | 14:46`; kopia `sign-apk-re16.py` zapisana w `N3/orig/sign-apk-re16.py`.

---

## 2. Zastosowanie łatki q95 i build Gradle (offline)

- Utworzono izolowaną kopię źródła `lumia-camera-app/build-re16-n3/opencamera` z `lumia-camera-app/build-re16-e8/opencamera` (bez katalogów `build`/`.gradle`).
- Zastosowano `N1/pending/opencamera-jpeg-q95.patch` (`logs/apply-q95-patch.log` — czysto na wszystkich 3 plikach; 1 linia przesunięcia w `MyApplicationInterface.java` wynikająca z wcześniejszej łatki E1–E5):
  - `app/src/main/res/xml/preferences_sub_photo.xml:36`: `android:defaultValue="90"` → `"95"`
  - `app/src/main/java/net/sourceforge/opencamera/MyApplicationInterface.java:660,668`: `"90"` → `"95"` i `90` → `95`
  - `app/src/main/java/net/sourceforge/opencamera/cameracontroller/Camera2Settings.java:33`: `byte jpeg_quality = 90;` → `95;`
- Podniesiono wersję w `app/src/main/AndroidManifest.xml:4-5`: `versionCode="9662"` → `"9663"`, `versionName="1.56.2-lumia.46-re16-e8b"` → `"1.56.2-lumia.47-re16-n3"`.
- Audyt źródeł (`diff -ruN build-re16-e8/opencamera/app/src build-re16-n3/opencamera/app/src`) potwierdził, że różnica względem `9662-e8` obejmuje wyłącznie powyższe 4 pliki (0 innych zmian).
- Build offline tym samym narzędziem co E8 (`JDK 17`, `Gradle 8.13`, `Android SDK 36`, `./gradlew --offline --no-daemon :app:assembleRelease`): **`BUILD SUCCESSFUL in 13s`**, `exit=0` ([gradle-9663-assemble.log](logs/gradle-9663-assemble.log)).

---

## 3. Podpisanie APK i sumy kontrolne

- Podpisano wyłącznie skryptem `lumia-camera-app/sign-apk-re16.py` (rozszerzonym o opcjonalne argumenty ścieżek przy zachowaniu pełnej zgodności wstecz; kopia oryginału w `N3/orig/sign-apk-re16.py`) obecnym kluczem `signing/lumia-camera.jks` z hasłem przekazywanym wyłącznie przez `--ks-pass file:…/signing/password` (bez odczytu, wypisywania ani logowania hasła).
- Wyniki (`logs/sign-9663.log`, `logs/apk-signature-9663.txt`, `logs/apk-validation-9663.json`):
  - `lumia-camera-app/Aparat-Lumia-9663-n3.apk`: `8 141 356` B, SHA-256: `4d5ff5283f0bb0d7beb4fc1a2a5ce9f0c749f45431fc705573bc6a3b3cb043da`
  - `lumia-camera-app/Aparat-Lumia-9663-n3.apk.idsig`: `71 617` B, SHA-256: `eb26b8778bb37d22614338437daeb53e23ba5a259111f392d6b8a65df86c7e96`
  - Weryfikacja `apksigner verify --verbose --print-certs`: **PASS** (`v2 scheme: true`, `v3 scheme: true`, certyfikat `CN=Lumia Camera local build, O=Local development`, SHA-256 `25b90711c47a4da53101b253406d3757e59f204064d3059db9df0fbb8d3d03c4` — identyczny co `Aparat-Lumia-9662-e8.apk` i `9660-re16`).
- Żaden z istniejących APK (`Aparat-Lumia-9662-e8.apk`, `9660-re16`, `Aparat-Lumia.apk`) ani prebuilt `AparatLumia.apk` w `android-19/**` nie został nadpisany.

---

## 4. Testy offline i pełny diff APK vs `9662-e8`

- **`aapt2 dump badging` (`logs/aapt2-badging-9663.txt`):**
  `package: name='org.lineageos.lumiacamera' versionCode='9663' versionName='1.56.2-lumia.47-re16-n3' compileSdkVersion='36'`.
- **Pełny diff ZIP / zasobów / DEX względem `Aparat-Lumia-9662-e8.apk` (`tests/verify_apk_diff.py`, `logs/apk-diff-9662-vs-9663.txt`):**
  - Liczba wpisów ZIP: `861` w `9662-e8` vs `861` w `9663-n3` (0 dodanych, 0 usuniętych).
  - Zmienione wpisy ZIP (dokładnie 7): `AndroidManifest.xml`, `res/pZ.xml` (`preferences_sub_photo.xml`), `classes.dex`, `assets/dexopt/baseline.prof` (profil ART powiązany z CRC `classes.dex`) oraz 3 wpisy podpisu `META-INF/{MANIFEST.MF,LUMIA-CA.SF,LUMIA-CA.RSA}`. Pozostałe 854 pliki (w tym `resources.arsc`, `classes2.dex`, `assets/lumia_features.json`) są identyczne co do bajtu.
  - `AndroidManifest.xml` (`aapt2 dump xmltree`): zmienione wyłącznie 2 atrybuty (`versionCode: 9662 → 9663`, `versionName: 1.56.2-lumia.46-re16-e8b → 1.56.2-lumia.47-re16-n3`).
  - `res/pZ.xml` (`preferences_sub_photo.xml`): zmieniony wyłącznie 1 atrybut pod `preference_quality`: `android:defaultValue(0x010101ed)=90 → 95`.
  - `classes.dex` (`dexdump -d`): przeskanowano **37 829 metod**; zmienione są **dokładnie 2 metody**:
    1. `net.sourceforge.opencamera.MyApplicationInterface.getSaveImageQualityPref:()I` (`const-string v2, "90" → "95"` oraz `const/16 v0, #int 90 // #5a → #int 95 // #5f`),
    2. `net.sourceforge.opencamera.cameracontroller.Camera2Settings.<init>` (`const/16 v0, #int 90 // #5a → #int 95 // #5f`).
- **Testy jednostkowe aplikacji (`build-re16-n3/run_unit_tests-n3.py`, `logs/test-9663.log`):**
  - JUnit 4.13.2: **`OK (167 tests)`** (obejmujące wszystkie testy OpenCamera + testy Lumia + 4 testy E8 `LumiaHwJpegTest`).
  - `LumiaFocusMetricTest`: **`PASS: blur, flat/dark/clipped/noisy/invalid frames, all 101 refinement centres, peak confidence`**.

---

## 5. Kontrole `N3/run-checks.sh` i regresje (E8 + COMMON + N1)

- **`N3/run-checks.sh` (`logs/run-checks.log`):** **`ALL N3 CHECKS PASSED` (`rc=0`, 12/12 PASS)**:
  - `Aparat-Lumia-9663-n3.apk` + `.idsig` zgodne z `N3/apk.sha256`,
  - `Aparat-Lumia-9662-e8.apk` nietknięty (`7dcd1cb6…`),
  - `apksigner verify` PASS (v2+v3 true, certyfikat SHA-256 `25b90711…03c4`),
  - `sign-apk-re16.py` przekazuje hasło wyłącznie przez `file:signing/password`,
  - `aapt2 dump badging`: `org.lineageos.lumiacamera`, `versionCode='9663'`, `versionName='1.56.2-lumia.47-re16-n3'`,
  - `verify_apk_diff.py`: 861/861 wpisów, 37 829 metod DEX, zmiany wyłącznie w manifeście (`9662→9663`), `res/pZ.xml` (`defaultValue=90→95`) i dokładnie 2 metodach (`MyApplicationInterface.getSaveImageQualityPref`, `Camera2Settings.<init>`),
  - `assets/lumia_features.json` w APK deklaruje `jpeg_quality.default = "95"`,
  - referencyjny `WP_20261030_17_03_38_Pro.jpg` Windows ma `dqt0 est_q=95 dist=0`,
  - odtwarzalność źródeł: łatki `talkman_camera_app-re16-e8-to-n3.patch` (z `build-re16-e8`) i `talkman_camera_app-re16-e1-e5-e8-n3.patch` (z bazowego `opencamera` 9659) odtwarzają `build-re16-n3/opencamera/app/src` bajt po bajcie,
  - testy jednostkowe: JUnit `167/167` + `LumiaFocusMetricTest` PASS.
- **Regresje (`logs/reg-*.log`):**
  - `codex-p2/run-checks.sh`: **PASS (`rc=0`, 79 PASS, 0 FAIL)**
  - `neon-p3/run-checks.sh`: **PASS (`rc=0`, 96 PASS, 0 FAIL)**
  - `front-colour-start/run-checks.sh`: **PASS (`rc=0`, 10 PASS, 0 FAIL)**
  - `E8-hw-jpeg/run-checks.sh` (`REG=0`): **sekcja `== 4. app` 8/8 PASS** (APK `9662-e8`, drzewo E8, łatki E1–E5–E8 i JUnit 167/167 nienaruszone) oraz testy hosta/core/lock/e2e/deploy PASS; 4 `FAIL` dotyczą wyłącznie archiwalnych SHA w `android-19/**` (`talkman-icarosd`, `precompiled_sepolicy`, `vendor_sepolicy.cil`) zmienionych w późniejszych etapach F3/F4/F8 (N3 nie modyfikowało `android-19/**`).
  - `N1/run-checks.sh`: wszystkie testy funkcjonalne **PASS** (Unicorn Path A, Host C, 9 ISP ELF ARM32, IOCTL, LTMHOOK, CPP generator, Task 6 bridge + 9 ISP ELF, Tasks 7+8 16 CPP ELF); `rc=1` wyłącznie na przedistniejącym `patch --dry-run` łatki `QCamera3HWI-tnrwin.patch` w `android-19`, która została już wcześniej scalona w F8.

## 6. Zgodność z Windows i procedura testu na telefonie (odłożona)

- **Oznaczenie zgodności:** **1:1 z Windows (DQT IJG q95)**.
  - Rejestr Windows 10 Mobile ustawia `WIC\JpegQuality = 95`, 6/6 zdjęć referencyjnych `WP_*.jpg` (4 tylne + 2 przednie) ma tablice DQT Luma i Chroma dokładnie równe IJG q95 (`l1_err = 0`), silnik HAL `libmmqjpeg_codec.so:0x9cb8` (`QIQuantTable::setTable`) liczy dokładne tablice IJG, a tor ARC (`LumiaWindowsArc.java`) już wcześniej używał `95`.
  - Prop: brak (domyślne ustawienie aplikacji `preference_quality="95"`, zgodne z już istniejącym `"default": "95"` w `lumia_features.json`).
  - Uwaga przy aktualizacji: na urządzeniu z wcześniej zapisanym w `SharedPreferences` kluczem `preference_quality="90"` należy wykonać czystą instalację / reset ustawień aplikacji (albo wybrać „Wysoka (95)” w ustawieniach), aby uaktywnić nową wartość domyślną; istniejący wybór użytkownika nie jest nadpisywany.
  - Różnice niezwiązane z jakością q95 (układ znaczników `DRI`/`DHT` silnika sprzętowego w torze ARC) pozostają opisane w `LUKI.md` w sekcji E8 (`A4 / 26 pkt 5`).
- **Artefakty wynikowe (do wgrania po decyzji właściciela; nie podmieniano prebuilta `AparatLumia.apk` w `android-19/**`):**
  - `lumia-camera-app/Aparat-Lumia-9663-n3.apk` — SHA-256: `4d5ff5283f0bb0d7beb4fc1a2a5ce9f0c749f45431fc705573bc6a3b3cb043da`
  - `lumia-camera-app/Aparat-Lumia-9663-n3.apk.idsig` — SHA-256: `eb26b8778bb37d22614338437daeb53e23ba5a259111f392d6b8a65df86c7e96`
  - Łatki: `N3/talkman_camera_app-re16-e8-to-n3.patch` (delta 9662→9663) oraz `N3/talkman_camera_app-re16-e1-e5-e8-n3.patch` (skumulowana 9659→9663).
- **Test na telefonie (odłożony, wg `SCENA-TESTOWA.md`):**
  1. Zainstalować `lumia-camera-app/Aparat-Lumia-9663-n3.apk` (weryfikując zachowanie podpisu `25b90711…03c4` oraz aktualizację ponad `9662-e8`) i wyczyścić dane aplikacji (lub potwierdzić brak wcześniejszego wpisu `preference_quality` w `SharedPreferences`).
  2. Sprawdzić w UI (Ustawienia → Jakość obrazu / Opcje Lumii → Jakość JPEG), że domyślnie wybrana jest wartość `95` („Wysoka”).
  3. Wykonać w SCENA-TESTOWA A/B zdjęcia tyłem i przodem (zarówno natywny JPEG HAL bez ARC, jak i render ARC — jeśli aktywny) w trybie AUTO bez lampy.
  4. Zweryfikować na PC narzędziem `E8-hw-jpeg/tools/jpeginfo.py` (lub `N1` skryptem DQT), że oba zdjęcia (tył i przód) mają tablice DQT Luma i Chroma = IJG q95 (`est_q=95`, `dist=0` / `l1_err=0`) oraz brak regresji względem `9662-e8` (EXIF z E1, `stillfast`/`videostart` z E4, `RE16_HWJPEG` z E8).

## STAN ETAPU

**ETAP N3: ZAKOŃCZONY OFFLINE.**
- Zrobione: zablokowano `lumia-camera-app/**` w `LOCKS.md`, zbudowano izolowane źródło `lumia-camera-app/build-re16-n3/` (`9662-e8` + wyłącznie łatka `opencamera-jpeg-q95.patch` + wersja `9663` / `1.56.2-lumia.47-re16-n3`), podpisano `lumia-camera-app/Aparat-Lumia-9663-n3.apk` (+ `.idsig`) skryptem `sign-apk-re16.py` obecnym kluczem `signing/lumia-camera.jks` (`file:signing/password`), zweryfikowano `apksigner` (`25b90711…03c4`), `aapt2`, pełny diff 861 wpisów i 37 829 metod DEX (tylko 2 metody + manifest + `res/pZ.xml`), testy jednostkowe (167/167 + `LumiaFocusMetricTest`), `N3/run-checks.sh` (12/12 PASS) oraz regresje `E8`, `COMMON` i `N1`. Zaktualizowano `LUKI.md`, `KOLEJKA-1do1.md` i zwolniono blokadę w `LOCKS.md`.
- Nie zrobiono (zgodnie z ograniczeniami offline / decyzją właściciela): brak podmiany prebuilta `AparatLumia.apk` w `android-19/**`, brak użycia ADB/telefonu, brak instalacji/flashowania/commitów. Testy na telefonie wpisano do sekcji „Testy odłożone” w `KOLEJKA-1do1.md`.
