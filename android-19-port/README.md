# Przejście ROM-u Lumii 950 na LineageOS 19.1 / Android 12L (25.11.2026)

Decyzja właściciela: zastąpić 18.1 wersją 19.1 i przenieść wszystkie poprawki. **eBPF nie jest przenoszony do jądra 3.10.** Zamiast tego Android dostaje łatki działania bez eBPF. Kod pisze Codex, a ja go przeglądam, buduję i sprawdzam.

- **Raport sprzętu względem Windows:** [`RAPORT-SPRZETU-12L-20261125.md`](RAPORT-SPRZETU-12L-20261125.md).

## Stan

- **Źródła:**
  - `work/android-19`: LineageOS 19.1, płytkie klony, 25.11.2026.
  - Nasze repozytoria (device, vendor, jądro, firmware, timekeep) skopiowane z 18.1 ze wszystkimi lokalnymi zmianami.
  - `out/` z 18.1 usunięty za zgodą; gotowe ROM-y 18.1 zostały w `rom-current-20261124/`.
- **Spis zmian 18.1:** `dirty-projects.txt` (13 projektów) i `patches-18.1/`.
- **Przeniesienie:**
  - `no-ebpf/`: `system/bpf`, `system/netd` (8 plików). Przy braku `bpf(2)` (ENOSYS) bpfloader kończy się czysto, a netd używa xt_qtaguid i iptables jak w 11.
    - `firewall.patch`: zapora per aplikacja (`fw_restricted`) i filtr wejściowy VPN według UID (`fw_vpn_ingress`) przez iptables owner, tylko gdy eBPF nie ma.
  - `device/`: drzewo urządzenia, vendor, SELinux, nakładki XPhone, budowanie jądra (GCC 4.9, DTB R15 + Cityman), plus sekcja „Build 2 fixes”.
  - `frameworks-hal/`: frameworks/base (R25 ekran blokady, profil DNG, SystemUI glass, kreski zasięgu), audio/display/gps/media/bt Qualcomma, lineage-sdk (klawisz aparatu), vendor/lineage (ładowarka).
  - `hal1/`: natywny HAL1 przywrócony w 12L (`connectLegacy`, `CameraClient`, `device1`), włączany przez `persist.camera.talkman.nativehal1=1`. `cameraserver` jest 32-bitowy jak w 18.1. **Aparat 9646** próbuje `openLegacy(id, 0x100)`, a przy błędzie wraca do `Camera.open` (HAL3).
  - `vendor-space/`: bez `recovery.img` i `install-recovery.sh` w vendor (`BOARD_SKIP_RECOVERY_PATCH`), bo TWRP zostaje w `/recovery`.
  - `audit/`: kontrole przed startem:
    - VINTF z `target-level="3"` i `host_init_verifier` przechodzą;
    - zależności ELF: 0 nowych brakujących bibliotek;
    - jądro: vndbinder, cpuset, blkio, cgroups v1 przez `cgroups.json`, oczekiwanie na QSEE z limitem 20 s;
    - shim `libsensor` dla `slim_daemon`.
  - `tools/`: `check_12l.py` (kontrola po pierwszym starcie) i `usb_insert_logger.py` (restart po wpięciu kabla).
  - **Konfiguracja jądra 12L celowo różni się od telefonu** (`e1d67e40`). Dochodzą `CONFIG_CPUSETS`, `CONFIG_BLK_CGROUP`, `CONFIG_CFQ_GROUP_IOSCHED` i `CONFIG_ANDROID_BINDER_DEVICES="binder,hwbinder,vndbinder"`.
- **Budowania:**
  1. Pierwsze: błąd w `libc2dcolorconvert`.
  2. Z `-k`: 17 błędów z 8 przyczyn, poprawione przez Codexa.
  3. Trzecie: tylko składanie `system.img`, za mały limit i-węzłów (4352 z 11; 12L ma ok. 4630 wpisów). Ustawiłem 8192.
  4. Czwarte: **udane**, `logs/android-19-build4.log`.
  5. Piąte: HAL1, `cameraserver` 32-bitowy, zapora, poprawki audytu, VINTF 3. **Udane**, 0 błędów.
  6. Szóste: bez `recovery.img` w vendor. **Udane**, `logs/android-19-build6.log`.

## Aktualny ROM 12L v6 (`rom-current-20261124/ROM-12L-v6`)

- **Paczka:** `2255cf424eed67ca96d2b0ec3dce6090e02f52b7f13ba1ee0b884070cefb5305`.
- **TWRP:** `23543ad6f7a0b4b0ff3c7bd2a8c9cde1c7cd5d97f53066ae475959185f9daa1b`, audyt PASS. Budowanie 15, VINTF i init OK. Zestaw `flash-day` wskazuje na v6.
- **Nowe względem v4:**
  - rozmowy wideo (VT) i przez Wi-Fi (WFC) po stronie ROM-u;
  - microG v0.3.18;
  - Updater;
  - stuknij dwukrotnie, aby wybudzić;
  - Glance (AOD);
  - Światło nocne, dodatkowe przyciemnienie, kolory Naturalne/Wzmocnione (`usability/README.md`);
  - **Profil kolorów jak w Windows** (`colour/README.md`): presety, suwaki, teksty i podgląd z Windows; macierz z fabrycznej kalibracji tego egzemplarza (DPP), zgodna z wartościami z Windows (różnica 4,8·10⁻⁹).

## ROM 12L v4 (`rom-current-20261124/ROM-12L-v4`)

- Jak v3 plus stos VoLTE i poprawki po recenzji Codexa. Budowania 8–10: `logs/android-19-build10.log`, 0 błędów; `netd_unit_test` się kompiluje.
- **Paczka:** `3e48092b3279db60b3756aa91299580e2603b55461ff2277cdf80da02b9fa0cd`.
- **Paczka TWRP:** `ddd7b03f62bf64c6b9f74a5ad4b20be7c8f08b9b94fb00ccf3424b2a4524031b`, audyt PASS.
- **VoLTE** (`volte/README.md`, `device/msft/talkman/ims/`):
  - `ims.apk` z Nexusa 5X przerobiony pod 12L, w `vendor/app/ims`;
  - most compat `TalkmanImsBridge` w `system_ext/priv-app`;
  - oba podpisane kluczem platformy jak TeleService (`C8:A2…`);
  - `config_device_volte_available=true`, VoLTE dozwolone dla wszystkich operatorów;
  - VT i WFC wyłączone.
  - **Do rejestracji brakuje ustawień IMS w modemie** (`volte/modem-ims-plan.md`).
- **Recenzja Codexa** (`review/`): 17 uwag, 16 poprawionych, 1 obejście (sprawdzenie zapisu boot przez odczyt).
- **Sprawdzone:** `checkvintf` COMPATIBLE, `host_init_verifier` bez uwag, `cameraserver` 32-bitowy, nakładki w obrazie.

## ROM 12L v3 (`rom-current-20261124/ROM-12L-v3`)

- Jak v2 plus czarna skrzynka startu. Budowanie 7: `logs/android-19-build7.log`, 0 błędów.
- **Paczka:** `946bd1f112b081941482d5e5841b37eef4ba2feb8c05167fe2d81f9098b59724`.
- **Paczka TWRP:** `644b1915b6fdea55717f5539a3cfd1e09e31a85e3fd0855b40d4d885dee9ab10`, audyt PASS.
- **Czarna skrzynka** (`tools/README.md`): `init.talkman.bootlog.sh`, usługa `talkman-bootlog`, domena SELinux `init-talkman-bootlog-sh`. Logi w `/cache/talkman-bootlog`, czytelne z TWRP.
- **Shim IMS niepotrzebny:** `lib-imsvt`, `libimsmedia_jni` i `libimscamera_jni` nikt nie ładuje, a `ims.apk` nie ma. Brakujący symbol `Surface` nigdy nie jest rozwiązywany.
- **Zestaw na dzień wgrania:** `flash-day/` (kopia, wgranie, porównanie, wycofanie, analiza ryzyk 11 → 12).
- **VoLTE:** `volte/README.md`. Modem dla karty Orange nie ma konfiguracji IMS.

## ROM 12L v2 (`rom-current-20261124/ROM-12L-v2`)

- **Paczka:** `bd3030a9a9a0c98ce9e6f5a1044a5955f619d828390eb650f2676b7391a9a658`.
- **Paczka TWRP:** `twrp-final/lineage-19.1-20261125-UNOFFICIAL-talkman-lumia-twrp.zip`, SHA-256 `09dbaaff6cc2289fe122ba0c9ddf3c1c77eebec0e5f64d7e533e89f2d6c1cc33`.
  - Audyt PASS, 15 plików, zapisuje tylko system, vendor i boot.
- **Sprawdzone:**
  - `checkvintf` COMPATIBLE (`audit/checkvintf-build6.txt`), `host_init_verifier` bez uwag (`audit/init-verifier-build6.txt`);
  - `cameraserver` 32-bitowy;
  - `libcameraservice` ma `connectLegacy`, HAL1 i zależność `camera.device@1.0`;
  - jądro z vndbinder, cpuset i blkio;
  - vendor bez `recovery.img`, wolne 5461 bloków (było 786).
  - Pliki system i vendor względem budowania 4: biblioteki aparatu przeniesione z lib64 do lib, nowe `cgroups.json` i shim `libtalkman_sensor_compat` (w system, bo linkuje systemowy `libsensor`; urządzenie bez VNDK).

Sekcja poniżej opisuje pierwszy ROM 12L (budowanie 4) i zostaje jako historia.

## Sprawdzone w zbudowanym ROM-ie 12L (`rom-current-20261124/ROM-12L`, rozpakowane `built12/`)

- **Jądro:**
  - konfiguracja `e1d67e40` (jak na telefonie);
  - DTB R15 `bb6122e1` + Cityman `42303af1`;
  - wybór trybu ładowania (`androidboot.mode=charger`).
- **Vendor:**
  - ARC (6 wpisów `talkman-icaros*`), 9 plików danych Windows;
  - HAL aparatu i przypięte biblioteki aktuatora i długiego naświetlania;
  - usługa radia `zz-talkman-rild.rc` (nadpisuje domyślną przez `override`), GNSS `zz-talkman-gnss.rc` (identyczny z 18.1);
  - wolne 786 bloków (ok. 3 MiB; w 18.1: 1409).
- **System:**
  - Aparat 9646 (`2e3723ab`), bez Snapa i Camera2;
  - grafiki ładowarki z Windows;
  - właściwości aparatu (`windowsarc`, `bracketing`, `arc_evshift`, `pdaf.enable`);
  - CarrierConfig LTE+ (`false` / `-1`);
  - netd w trybie xt_qtaguid;
  - SystemUI z kreskami bez wycięcia (`cutOut` = 0 w skompilowanej klasie).
- **Paczka zapisuje tylko system, vendor i boot.** `recovery.img` jest w paczce, ale nie jest wgrywany, więc TWRP zostaje.
- **Paczka TWRP:** `rom-current-20261124/ROM-12L/twrp-final/lineage-19.1-20261125-UNOFFICIAL-talkman-lumia-twrp.zip`, SHA-256 `9906c985d7cd85bbd5c08643288918242c5bdf575166b732d49f0f16abec1649`.
  - Osłona urządzenia i rozmiarów partycji jak w 18.1; audyt podpisu PASS.
  - Skrypt `flash-route/prepare_twrp_zip_v2.py` (Codex). Na paczce 18.1 daje plik identyczny bajt w bajt z dotychczasową paczką TWRP.
  - Paczka z budowania: `5fa824c0…`; sumy w `ROM-12L/SHA256SUMS`.

## Różnice vendor 18.1 → 12L (`diff-vendor-18-vs-12.txt`)

- Tylko w 18.1:
  - `start-ssh` (dodatek deweloperski);
  - `libwebrtc_audio_preprocessing` (brak odwołań w konfiguracji dźwięku 12L);
  - pliki generowane i przeniesione: GPS rc → `zz-talkman-gnss.rc`, rild → `zz-talkman-rild.rc`, manifest VINTF.
- Tylko w 12L: pliki nowej wersji Androida (configstore, vndservicemanager, manifest supplicant i inne).

## Nie sprawdzone (wymaga telefonu)

Start systemu na jądrze 3.10, a w nim:
- SELinux;
- sieć bez eBPF: Wi-Fi, LTE, DNS, hotspot, VPN, liczniki;
- aparat (HAL3 i ARC);
- radio i SMS;
- dźwięk, GPS, NFC;
- ładowanie przy wyłączonym telefonie;
- wygląd nakładek XPhone.

Przejście 11 → 12 przez wgranie na dane jest możliwe (te same klucze testowe), ale **przed wgraniem trzeba zrobić pełną kopię partycji**, a ROM 18.1 trzymać jako wycofanie.

## Łatki bezpieczeństwa (sprawdzone 25.11.2026)

- LineageOS nadal przenosi poprawki bezpieczeństwa do gałęzi `lineage-19.1`, np. `frameworks/base` ma commity z 01, 04, 06, 09, 10 i 11.2026 (ostatni 18.11.2026: obejście ekranu blokady przez USB w MTP). Napis `PLATFORM_SECURITY_PATCH` zostaje jednak na `2025-03-05` (`build/make` = upstream `ec4184bc`), więc Ustawienia pokażą marzec 2025 mimo nowszych poprawek.
- Wszystkie 273 repozytoria kodu Lineage w `work/android-19` są na tym samym commicie co upstream `lineage-19.1` (`git ls-remote`, manifest przypięty). Różne są tylko `lineage/hudson`, `lineage/wiki`, `lineage/mirror` (infrastruktura, nie trafiają do ROM-u).
- Repozytoria AOSP bez forka Lineage zostają na `android-12.1.0_r22`; Lineage forkuje repozytorium, gdy musi do niego dołożyć poprawkę.
- Jądro 3.10 nie dostaje poprawek od nikogo; to jedyna realna luka w aktualności.
- Przy każdym kolejnym budowaniu: `repo sync` tylko tego drzewa 19.1 i to samo porównanie.
