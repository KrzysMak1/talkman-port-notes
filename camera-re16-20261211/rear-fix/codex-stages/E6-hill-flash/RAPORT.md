# E6-hill-flash · LUKA 29 · lampa 3-LED „Hill” (qccamflash8992.sys) · Lumia 950 talkman

Wykonawca: Sonnet (Codex miał wyczerpany limit; przegląd kodu bezpieczeństwa: podagent `reviewer`). Praca offline: bez adb/telefonu/flashowania/commitów. Kopie plików sprzed edycji: `orig/` (ścieżki względne od `android-19`). Nie ruszano E1–E5 ani `rear-fix/deploy-*`. **Domyślny build (jądro i ROM) nie zmienia zachowania**; wszystko poniżej jest wariantem za `TALKMAN_HILL_FLASH` i propem `persist.vendor.camera.talkman.re16.hillflash` (domyślnie 0).

## 1. Wybór bazy: gotowy kod z sieci (decyzja i uzasadnienie)

Przeczytano `flash29/RAPORT.md` (Codex) i **zweryfikowano w sieci 17.12.2026** (GitHub API/`gh`, GitLab API, wyszukiwanie WWW). Wynik przeglądu:

| Kandydat | Stan na 17.12 | Licencja | Werdykt |
|---|---|---|---|
| **hraj9258/android_kernel_mmo_msm8994**, gałąź `talkman-cam-clean`, commit `bb9466cbe5d1` (https://github.com/hraj9258/android_kernel_mmo_msm8994/commit/bb9466cbe5d10c71171ac884356499c0c7cebf81), HEAD `6ab0e0e9018` z 1.10.2026 | jedyna niezależna, **zmierzona na sprzęcie Talkman** implementacja (ID 0x16 @0x60 CCI0; torch, preflash i „flash w trybie torch” zweryfikowane; opis wprost: LED-y miały potem zepsuty styk, więc `flash_sof_sync`/powtórki NIE są zweryfikowane) | GPL-2.0 only (nagłówki plików, `MODULE_LICENSE("GPL v2")`, jądro Linux) | **BAZA** |
| **giannoccarol/android_kernel_mmo_msm8994**, `lineage-23-cityman` (HEAD `666c061cefe`, push 13.12.2026): `b33387258375` (sprawdzenie ID przed każdym zapisem), `3efa8fbada48` (nagłówek z kredytami), `9332bd6100d` (DT cityman) | to samo co wyżej + ID-check + pełne kredyty; nowych zmian Hill od 23.11 brak | GPL-2.0 only | **użyte**: ID-check i nagłówek `hill.c` |
| giannoccarol/android_device_msft_cityman `camera-sensors/hill-flash/flash_lib_hill.c` (84ffef8, 23.11) i hraj9258 `flash_lib_hill.c` (GitLab `android_device_msft_talkman`, `lineage-18.1-talkman`) | biblioteka userspace Hill | **brak licencji** (GitLab API: `license: null`; repo bez pliku LICENSE; dopisek giannoccarol tylko „by hraj9258”) | **NIE kopiowane**; czytane jako dokumentacja faktów (układ struktury ABI, sekwencje) |
| shadowofleaf96/android_kernel_msft_cityman, commit `5e9013328f8` (19.11.2026) | kopia tego samego `hill.c` + `msm_flash_sync.h` dla Citymana (bez licencji repo, nagłówki GPL) | kod pochodny hraj9258 | nic nowego, nie użyte |
| Android4Lumia950 (`…-new`, `lineage-23-cityman`), txloss/raulmoranguerra/archienz/EpicLPer (kernel mmo), Android4Lumia950/cityman-camera | te same commity hraj9258/giannoccarol albo tylko GPIO-latarka („Bring up flashlight on both”) | GPL-2.0 | brak innej implementacji Hill |
| Mainline4Lumia/Linux (DTS talkman bez aparatu), postmarketOS, LumiaWOA/Lumia-Drivers (binarki MS, bez źródeł Hill), Renegade edk2-msm, ET-dev-ops (analiza Ghidry 8994, bez tabeli prądów) | brak sterownika Hill | różne | tylko dokumentacja |
| lokalne Hill (etap 1) i Hill2 (`camera-re10-20261204`, własny kod Codexa, `talkman_hill.inc`) | bez testu na sprzęcie; Hill2 zakłada, że opuszczenie GPIO12 gasi lampę | własny | **odrzucone jako baza** (zob. niżej), zachowane jako archiwum |

**Dlaczego nie Hill2.** (1) Duża część (~1000 linii) to nowy, niesprawdzony kod, a ten sam zakres ma gotowy, zmierzony kod GPL. (2) Fundament bezpieczeństwa Hill2, „hrtimer opuszcza GPIO12 i lampa gaśnie”, jest sprzeczny z pomiarem dawcy: *„Toggling it alone lights nothing – the torch comes up over I2C with the pin low”* (dtsi hraj9258) oraz z obserwacją „świeci przy obu stanach GPIO12” z raportu Codexa. Jedynym pewnym wyłączeniem jest zapis I²C `08=03`, więc w wariancie priorytetem jest niezawodne OFF po CCI (zob. 4). (3) Aktualny stos: patch bazowy Hill ma niedopasowane hunki, a bazowa wersja jądra lokalnego = rodzic `bb9466c` + nasz stub GPIO12; `bb9466c` nakłada się z jednym trywialnym wyjątkiem (include w `msm_flash.c`; `torch.dtsi` i `msm_camsensor_sdk.h` nie są potrzebne).

## 2. Źródła zapożyczonego kodu (URL, commit, licencja, co wzięto, co zmieniono)

| Plik w drzewie | Źródło | Licencja | Co wzięto | Co zmieniono |
|---|---|---|---|---|
| `sensor/flash/msm_flash_hill.c` (+ `msm_flash_hill.h`, `camera_v2/msm_flash_sync.h`) | nasz `msm_flash.c` (CAF, Linux Foundation, nagłówek zachowany) + hraj9258 `bb9466cbe5d10c71171ac884356499c0c7cebf81` (generyczne bindingi DT I²C-flash, 4 poprawki ścieżki I²C, watchdog `flash_high_timeout_ms`, budżet cieplny z Windows `0x406b1c`, haki SOF) + giannoccarol `b33387258375a7df02b726e9c10ff4d3f95c2463` (`qcom,flash-id`) | GPL-2.0 only | cały diff obu commitów, bez zmian merytorycznych (rebase jednego hunka na nasz stub `talkman_flash_led`; pominięte: `ACTUATOR_VCM_BE`, `torch.dtsi`) | dopisana nagłówkowa nota proweniencji; bloki oznaczone `TALKMAN E6` (zob. 3) |
| `sensor/flash/hill.c` | giannoccarol `3efa8fbada481eaad36808374a65dae25260c3b5` = hraj9258 `bb9466c` + ID-check, https://github.com/giannoccarol/android_kernel_mmo_msm8994 | GPL-2.0 only | cały plik (nagłówki Linux Foundation + kredyt hraj9258 zachowane) | nota proweniencji na górze; bloki `TALKMAN E6`: bramka stage, limit poziomu, auto-off, bramkowanie ścieżki subdev |
| `dts/mmo/compat/make-talkman-hill-dtb.{sh,py}` | układ węzłów i wartości rejestrów z `arch/arm64/boot/dts/mmo/msm8992-talkman-camera.dtsi` hraj9258 (`bb9466c`/`61e5d7c`) | GPL-2.0 | struktura węzłów `qcom,camera-flash` (grupa 16) i `qcom,led-flash@60`, tabele init/off/low/high | własny skrypt transformacji przypiętego DTB; **poziomy 1/2 zamiast 4/7**, `qcom,gpio-flash-now=<0>`, usunięcie `/leds/flashlight` |
| `Documentation/arm64/talkman-credits.txt` | wzór `cityman-credits.txt` giannoccarol | – | – | nowy plik z kredytami |
| `camera/sensors/hill_flash/hill_flash.c` | **własny** (Apache-2.0); układ ABI z pomiaru Clarka (etap re10, `evidence/clark-abi.txt`), wartości rejestrów = fakty z DT hraj9258 i Windows | – | – | INIT = `05=00` (nie bajty Windows `C0…08=06`, które zapalają LED), LOW poziom 1, HIGH poziom 2 |
Kopie commitów źródłowych: `upstream/patches/{bb9466c,b333872,9332bd6,3efa8fb}.patch`; płytkie klony do odczytu: `upstream/{hraj9258-kernel,giannoccarol-kernel}` (niebudowane, niewykonywane). Łatki wynikowe z nagłówkami proweniencji: `patches/01-kernel-dt-hill-variant.patch`, `patches/02-vendor-hill-variant.patch`.

## 3. Co zrobiono (kroki 1–2 planu)

**Mechanizm wariantu.** `device/msft/talkman/BoardConfig.mk`: `TALKMAN_HILL_FLASH=true` → `TARGET_KERNEL_ADDITIONAL_FLAGS += TALKMAN_HILL_FLASH=1`. Bez zmiennej: `flash/Makefile` kompiluje dokładnie te same obiekty co wcześniej, a `arch/arm64/boot/Makefile` wybiera przypięte DTB (SHA256SUMS bez zmian). Z `=1`: `msm_flash.o` jest linkowany z `msm_flash_hill.o` (nazwa modułu i parametry nadal `msm_flash`), dochodzi `hill.o`, a DTB wariantu `talkman-camera-hill.dtb` powstaje z przypiętego skryptem (potrzebuje tylko `dtc` jądra i `python3`; w chroocie budowy nie ma `fdtput`, więc skrypt z etapu 1 został zastąpiony).

**DTB wariantu** (różnica względem przypiętego, pełny diff w `logs/`): `/soc/qcom,camera-flash` (grupa 16, ten sam phandle `0x18c`, który wskazuje sensor IMX230) dostaje CCI master 0, SID `0x60`, ID-check rejestr `0x00` = `0x16`, tabele init (`05=00`), off (`08=03`,`05=04`), low (poziom 1, `08=06`), high (poziom 2, `08=06`), usunięte źródła PMIC; nowy `qcom,led-flash@60` (LED class `flash-torch`); usunięty `/leds/flashlight` (jeden właściciel GPIO12).

**Warstwa bezpieczeństwa (własny kod, NIE 1:1 z Windows)**, `msm_flash_hill.c` i `hill.c`, bloki `TALKMAN E6`:
- `hill_stage` (domyślnie **0**): 0 = żadnego zapisu do układu (tylko odczyt ID); 1 = LOW/torch; 2 = HIGH. Bramka obejmuje INIT, LOW, HIGH, klasę LED i ścieżkę subdev grupy 11 (wada wykryta w przeglądzie: ta ścieżka była niebramkowana).
- `hill_dt_only=1`: tabele rejestrów, adres SID i sekwencja zasilania z userspace są ignorowane (chroni przed niedopasowaną `libflash_*.so`, np. tabele Sky81296); brak tabeli w DT = odmowa, nie wpadnięcie na tabelę userspace; zapis tylko, gdy DT zawiera tabelę OFF.
- OFF: nigdy nie blokowane stanem ID po pierwszym zapisie; zapis OFF przy `release` (z ponowieniem); watchdog z ponawianiem co 1 s (do 30×) po nieudanym OFF; `hill_torch_timeout_ms` (60 s, auto-off torch), `hill.torch_timeout_ms`, `hill.max_level=1` (limit poziomu klasy LED i subdev).
- `hill_identify` (write-only): CCI up, odczyt ID, CCI down, **bez zapisu**; nie modyfikuje stanu ID (wada z przeglądu: mógł zablokować OFF).
- `qcom,gpio-flash-now = <0>` (własna): `msm_led_i2c_trigger.c` zapisuje `gpio_num[FL_NOW]` bez sprawdzenia `valid[]`, więc przy braku właściwości dotykałby GPIO 0; alias do GPIO12 (to samo co FL_EN) usuwa zapis „w ciemno”. Odstępstwo od przetestowanej u dawcy konfiguracji, patrz ryzyka.

**Vendor/HAL (wszystko za propem, domyślnie 0):** `persist.vendor.camera.talkman.re16.hillflash`. `libflash_hill.so` (nowy, własny, ARM32, nie instalowany bez wariantu), wrapper IMX230 `select` nazwy flash na `hill` tylko gdy prop=1 i istnieje `/sys/module/msm_flash/parameters/hill_stage` oraz biblioteka Clarka ma `sky81296` (inaczej log błędu i bez zmian), `QCameraTorch.cpp` pisze brightness 1 do `/sys/class/leds/flash-torch/brightness` tylko gdy prop=1 i węzeł istnieje, `ueventd.talkman.rc` (uprawnienia do `flash-torch/brightness`, bez efektu gdy węzła brak). **Korekta raportu Codexa:** wrapper IMX230 jest *zawsze* budowany ze źródła (`BoardConfig.mk:295-296` ustawia `TALKMAN_PDAF_SENSOR_LAB/TALKMAN_WINGAINSPLIT_LAB := true`), więc dopisanie wyboru do pliku C zmienia obraz, ale bit-identycznie tylko gdy prop=0 (kod nieaktywny).

**Zakres planu:** kroki 1–2 wykonane jako wariant (jądro+DT, vendor, wrapper ze źródła). Krok 3 przygotowany jako procedura (`PROCEDURA-KROK3.md`), nie wykonany.

## 4. Bezpieczeństwo sprzętu: wartości i niepewności (jawnie)

- **Prąd na poziom jest NIEZNANY.** Są tylko pomiary względne hraj9258 (ekspozycja AEC przy poziomach 0/1/2/4/7: 3292/197/127/77/20 linii; poniżej poziomu 1 nic nie świeci). Wariant używa **najniższego użytecznego poziomu 1** dla torch i **2** dla „HIGH” (tryb torch `08=06`, nie flash `08=07`); upstream używa 4 i 7. Zmiana poziomów tylko świadomie: `TALKMAN_HILL_LOW_LEVEL/…HIGH_LEVEL` (1..7) + `hill.max_level`. NIE 1:1 z Windows (Windows: prąd z NVM modułu i „algorytmu B”, `qccamflash8992.sys 0x40859C`).
- Limity prądu Windows (`mA/50`, `0x18`/LED, `0x30` łącznie) są **sprzeczne z pomiarem na sprzęcie** (hraj9258: wartości 0..0x18 nic nie emitują, liczą się bity [7:5]); nie przenoszone. Zakres Windows nie został ponownie odtworzony w Unicornie (nie było potrzeby: istniejące dowody re9/re10 + pomiar dawcy wystarczają dla kroków 1–2).
- Brak sprzętowego auto-off (rejestr 07 nie wraca do standby, zmierzone u dawcy) ⇒ jedyne zabezpieczenia to programowe timeouty i OFF po CCI. Awaria CCI przy świecącej lampie = lampa świeci do odcięcia zasilania (bateria jest wyjmowana).
- Budżet cieplny z Windows (800/1600 ms) jest otwartopętlowy; drugi, termiczny hamulec Windows nie jest zaimplementowany.
- GPIO12: źródła są niespójne (własny stub w głównym ROM-ie zapala lampę GPIO12; hraj9258: GPIO12 sam nic nie zapala). W ścieżce klasy LED `msm_flash_led_init` podnosi GPIO12 **przed** zapisem rejestrów (chwilowy prąd domyślny układu); ścieżka `msm_flash` grupy 16 przy `hill_dt_only=1` GPIO nie dotyka. Do zmierzenia w kroku 3 (monitor `debugfs/gpio`).

## 5. Build i testy (realne wyniki)

- Jądro wariantu: `scripts/build-kernel.sh hill` (chroot `build-host/run-ubuntu`, gcc 4.9 aarch64, `mmo_defconfig`, `TALKMAN_COMPAT_DTBS=1 TALKMAN_HILL_FLASH=1`, osobne `O=build/kernel-hill`): **sukces**, bez ostrzeżeń w nowych plikach (`logs/kernel-hill.build4.log`).
- Jądro domyślne z poprawionym drzewem: `scripts/build-kernel.sh default`: **sukces**; `.config` identyczny z głównym `KERNEL_OBJ/.config`; kod maszynowy `msm_flash.o`, `msm_led_trigger.o`, `msm_led_i2c_trigger.o`, `msm_led_flash.o` **identyczny** (objdump) z główną budową z 12.12; rozmiar sekcji `size vmlinux` identyczny co do bajtu (18264636/1707088/2728372). Różnice w `Image` to znaczniki czasu/wersji i skompresowany `ikconfig` (sprawdzone w .text/.rodata).
- Kontrola procedury pakowania: ponowne spakowanie fabrycznego jądra z ramdyskiem/cmdline głównego `boot.img` daje plik **identyczny bajt w bajt** (SHA-256 głównego boot.img `3a3aafc05a7e…f172`, niezmieniony).
- Moduły vendor: `m libflash_hill libmmcamera_mot_imx230_longexp camera.msm8992` z `TALKMAN_HILL_FLASH=true`: sukces; bez zmiennej: sukces, a `libmmcamera_mot_imx230_longexp.so` i `camera.msm8992.so` są **bit-identyczne** z buildem wariantu (kod Hill nieaktywny przy prop=0). Uwaga porządkowa: głównym `out/` zostały zaktualizowane obie biblioteki (to ich nowy, domyślnie nieaktywny kod); `libflash_hill.so` usunięto z `out/…/vendor/lib` i `symbols/` (nie wchodzi do obrazu). Poprzednie wersje: `build/vendor-before/`.
- Regresje (`LC_ALL=C.UTF-8`, po zmianach HAL/vendor): `codex-p2`, `neon-p3`, `front-colour-start`, `E4-speed-cpu`, `E5-la40-color`: **wszystkie PASS** (EXIT=0, `logs/regress-*.log`).
- `run-checks.sh` etapu E6: **24/24 PASS** (`logs/run-checks.out`): bramki wariantu w Makefile/BoardConfig, SHA przypiętych DTB, zawartość DTB wariantu (ID, poziomy, brak `flashlight`), odmowa poziomu 9, artefakty i SHA, boot.img = ramdysk głównego + jądro wariantu + wbudowany DTB, identyczność obiektów domyślnych, łatki odwracalne na drzewie, zachowane nagłówki.
- Przegląd kodu (`reviewer`, Sonnet high): 1 blokujący + 4 poważne + kilka drobnych ustaleń, **wszystkie poważne i większość drobnych naprawione** (bramka ścieżki subdev, tryb dt-only bez wpadnięcia na userspace, ponawianie OFF, odczyt ID bez zmiany stanu, timer także po nieudanym zapisie, `FORCE` dla DTB). Nie naprawione: dwa niezależne sterowniki (`msm_flash` i `hill.c`) piszą do jednego układu bez wspólnego mutexu → w teście używać **jednej ścieżki naraz**; po podniesieniu `hill_stage` demon nie powtarza INIT (LOW/HIGH z DT same ustawiają tryb).
- Czego NIE sprawdzono: działania na sprzęcie (nie wolno), zachowania `fastboot`/bootloadera, rzeczywistego wyniku `hill_identify` na RM-1104.

## 6. Artefakty (w katalogu etapu)

| Plik | SHA-256 |
|---|---|
| `boot-hill-variant.img` (jądro wariantu + ramdysk/cmdline głównego boot.img) | `<SHA>` |
| `talkman-camera-hill.dtb` | `598bd41d7f31f1d21ca2b7a37de476e33fb2e1fc0d8b8a8b7bf3f10f9aa59812` |
| `modules/libflash_hill.so` | `7a7e20e2016bc682013728c2f56ce1f8752ab83dac02d1e317ae2c8b458e19a3` |
| `modules/libmmcamera_mot_imx230_longexp.so` | `0952fa034c571b0c0669a505f1dbad4bf920187ddb82bb6b4c5a4c2c44b9e3d7` |
| `modules/camera.msm8992.so` | `0c6472472f974b90d7851a88a24aebd9cc942d24b2dd43b2cc37140efbbe7c8e` |
Wszystkie w `SHA256SUMS`. Główny `boot.img` nie został zastąpiony. Moduły `.so` potrzebne dopiero od kroku G procedury (kafelek/aparat). Odtworzenie: `scripts/build-kernel.sh hill` → `scripts/pack-variant-boot.sh`; vendor: `TALKMAN_HILL_FLASH=true m libflash_hill libmmcamera_mot_imx230_longexp camera.msm8992`.

## 7. Jak sprawdzić na telefonie

`PROCEDURA-KROK3.md` (decyduje właściciel): A start bez zapisów, B tylko odczyt ID (`echo 1 > /sys/module/msm_flash/parameters/hill_identify`, oczekiwane `TALKMAN_HILL_ID … read=0x16 … MATCH`), C potwierdzenie blokady stage 0, D torch poziom 1 przez 2 s z pomiarem prądu/temperatury, E watchdog, F seria, G ścieżka aparatu (po osobnej decyzji). Rollback: główny `boot.img` (lub `fastboot boot` wariantu, jeśli bootloader pozwala), prop 0, w ostateczności wyjęcie baterii. Oczekiwane linie logu: `TALKMAN_HILL_BOUND`, `TALKMAN_HILL_ID`, `TALKMAN_HILL_DENY`, `TALKMAN_HILL_TORCH level=1`, `TALKMAN_HILL_OFF reason=torch-timeout|release|watchdog`, `TALKMAN_HILL_VENDOR flash_name=hill` (logcat).

## 8. Ryzyka i otwarte kwestie

1. **mA na poziom i temperatura LED nieznane**; pierwszy pomiar dopiero w kroku D.
2. **GPIO12/GPIO0**: sprzeczne źródła o roli GPIO12; wariant aliasuje FL_NOW do GPIO12 (odstępstwo od konfiguracji dawcy, który zapisywał GPIO 0 w ciemno). Jeśli to się okaże błędem, usunąć `qcom,gpio-flash-now` ze skryptu DTB.
3. **Brak sprzętowego OFF**; awaria CCI + świecąca lampa wymaga odcięcia zasilania.
4. Zakres potwierdzony tylko dla **RM-1104** (schemat obejmuje też RM-1118; ID i pomiary osobno). Alternatywny SID 0x28 (Hill2) nie jest używany, tylko 0x30 (jak u dawcy i w DT).
5. Dwie ścieżki zapisu (`msm_flash` i `hill.c`) bez wspólnej blokady.
6. HIGH w wariancie = torch poziom 2 (nie impuls flash, nie zsynchronizowany z ekspozycją); Dynamic Flash, `flash_sof_sync`, powtórki, NVM modułu: nie ruszone (kroki 4–6 planu). Synchronizacja HIGH wg dawcy 300–400 ms przed ekspozycją.
7. `libflash_hill` hraj9258 (z sekwencją przedładowania flash z torch) nie kopiowana (brak licencji); jeśli potrzebna do kroku 5, napisać własną na podstawie pomiarów (fakty nie podlegają prawu autorskiemu).
8. Wpis w głównym `out/` (dwie biblioteki) jest bit-identyczny funkcjonalnie, ale nowy plik: przy następnym pełnym buildzie wejdzie do obrazu.

## 9. LUKI.md / stan

Wiersz 29 w `neon-p3/LUKI.md` zaktualizowany (stan: **wariant offline gotowy, brak testu sprzętowego**, prop, NIE 1:1).

## STAN ETAPU: zakończony (zakres kroków 1–2 + procedura kroku 3)
Niedokończone: test sprzętowy (krok 3, decyzja właściciela), kroki 4–6 planu (kalibracja, AE/synchronizacja, parzystość Windows).
