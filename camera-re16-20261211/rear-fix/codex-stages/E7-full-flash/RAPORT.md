# E7-full-flash · LUKA 29 · „pełna lampa” Hill (talkman / RM-1104), możliwie 1:1 z Windows 10 Mobile

Wykonawca: Sonnet (bez podagentów; Codex nie używany). Praca offline: bez adb/telefonu/flashowania/commitów. Wejścia E6, E6b, E6c, E6d tylko czytane (SHA256SUMS E6/E6d sprawdzone w `run-checks.sh`); poza katalogiem etapu zmienione są tylko pliki drzewa `android-19` wymienione w sekcji 8 (za flagą/propami, kopie sprzed edycji w `orig/`, łatki w `patches/`) oraz wiersz 29 `neon-p3/LUKI.md` (kopia `orig/LUKI.md`) i `../stages.log`.
**Domyślny build ROM-u i jądra nie zmienia zachowania** (dowody w sekcji 6). Materiał pochodny od Microsoft i dane egzemplarza: `LOCAL-ONLY.md`.

## 0. Wynik w pigułce (punkty zadania)

| Pkt | Zrobione | Stan |
|---|---|---|
| 1 | Jądro: `hill_win.c` (+`hill_win_core.h`): tryb flash Windows (02..08), prądy per-LED z tablicy B wg (RG,BG), budżet baterii z `current_now`, wiadro 420 ms/14,8 s Windows **i** wiadro E6 800/1600 ms jako druga granica, timer `07`, torch Windows opcją (z ACK), odczyt NVM przy starcie (skrypt, stage 0) + walidacja (nibble, CRC), fallback = tablica domyślnego NVM. Tablica B liczona offline na PC, ładowana z pliku w `/data/vendor/camera`. | gotowe, zbudowane, testy hosta; **brak testu na sprzęcie** |
| 2 | HAL: AUTO wg wzoru E6c (`flashauto`, próg `flashauto_thr`=250 HIPOTEZA), timeout preflashu 1,5·fps+3 (`flashpre`), (RG,BG) → kernel (`flashwb`), preflash = te same prądy B w pulsach (bit 2, eksperyment), main flash w ramce (haki SOF w ISP + `flash_sof_sync`). Red-eye: **wyłączone** (wartości nieznane). | gotowe za propami (domyślnie 0); do AWB mieszanka NIE wraca |
| 3 | Bezpieczeństwo: `flash_cap_ma_total` domyślnie 150 mA (max 600 bez ACK; pełne Windows tylko `WINDOWS-2400-ACK`), watchdog zawsze, `hill_stage` ustawiany przez skrypt dopiero NA KOŃCU (domyślnie 1 = kafelek latarki), po wgraniu bez propów nic się nie dzieje. | gotowe |
| 4 | Instalator `tools/install-hill-table.sh` (odczyt NVM z telefonu `hill_nvm_dump` → model → tablica → push → props). | gotowe; model wymaga emulatora lub pliku modelu (Microsoft) |
| 5 | `boot-hill-full.img`, pakiet `deploy/` (files.txt, new/, deploy.sh z kopią, chmod, restorecon, weryfikacją SHA, `dd` boot + kopia; `rollback.sh`), `PROCEDURA-TESTU.md`, `run-checks.sh`: **52 PASS, 0 FAIL** | gotowe |
| 6 | Ten raport, `LOCAL-ONLY.md`, `../stages.log`, wiersz 29 `LUKI.md` | gotowe |

## 1. Jak flash działa w tym ROM-ie (ustalone z kodu; decyduje o zakresie)

Są **dwie ścieżki** i E7 obsługuje obie:
1. **Strobe HAL** (`QCamera2HWI::ledStrobeStart`, gdy mm-camera nie zgłasza lampy): HAL zapala LED-klasę `flash-torch` (E6 `hill.c`, torch poziom 1..7) na czas AE + zdjęcia. To jest ciągły torch, nie błysk. E7: poziom z propa `torchlevel`, AUTO/timeout/target za propami (sekcja 4).
2. **Natywna** (Clark + subdev `msm_flash`, po `hillflash=1`, o ile sensorowa biblioteka zgłosi lampę): daemon wysyła `CFG_FLASH_LOW` (preflash) i `CFG_FLASH_HIGH` (main). **Tu** działa profil Windows-flash jądra. W kodzie HAL `m_bLedTorchOnly` wyłącza strobe, gdy backend ma lampę, więc ścieżki nie dublują się. Czy Clark zgłosi lampę po `hillflash=1` – nie wiadomo offline (E6 krok G nigdy nie uruchomiony).
Natywna AEC (`libmmcamera2_q3a_core`, blob Qualcomma) nie jest naszym kodem: jej decyzja AUTO i timeout preflashu są natywne (nie da się ich zmienić bez łatania binarki). Wzory Windows z E6c są więc zastosowane tylko w HAL-owym strobie.

## 2. Jądro (`kernel/…/camera_v2/sensor/flash/`, tylko `TALKMAN_HILL_FLASH=1`)

Nowe pliki (własny kod, GPL-2.0): `hill_win_core.h` (czysta logika, ta sama w jądrze i teście hosta), `hill_win.c` (klej), `hill_win.h`. Hooki: `msm_flash_hill.c` (3 miejsca), `hill_nvm.c` (1), `flash/Makefile`, `isp/{Makefile,msm_isp_util.h,msm_isp_axi_util.c}`.

**Parametry** (`/sys/module/msm_flash/parameters/`): `hill_win_mode` (0 = E6; bit0 torch Windows w `CFG_FLASH_LOW`, bit1 flash Windows w `CFG_FLASH_HIGH`, bit2 preflash pulsowy), `flash_cap_ma_total` (150), `hill_win_ack`, `hill_win_ms` (8), `hill_win_prime` (1), `hill_win_batt`/`hill_win_therm` (1), `hill_win_torch_level` (1), `hill_win_require_nvm` (1), `hill_pre_{ms,period_ms,frames}`, `hill_win_table` (zapis), `hill_win_target` (`"rg bg"`), `hill_win_status`, `hill_win_mix`, oraz **pomocnicze stołowe**: `hill_win_fire` (jeden impuls tą samą ścieżką co `CFG_FLASH_HIGH`, wymaga stage ≥2 i bit1) i `hill_win_regs` (odczyt rejestrów 02..08, 0c).

**Sekwencja jednego błysku** (`hw_flash_pulse`), w tej kolejności: (a) tablica obecna i **związana z NVM** (CRC32 NVM odczytanego w tym uruchomieniu = nagłówek tablicy; przy złym nibble tylko tablica domyślnego NVM – jak Windows używa wbudowanego NVM; brak odczytu NVM = odmowa); (b) wybór wiersza = najbliższy (RG,BG) do `hill_win_target` („0 0” = wiersz domyślny Windows, bez zadania); (c) próbka `current_now` do historii 20 próbek i budżet baterii Windows (kody 1..7; 7 = blokada przy obciążeniu ≥5000 mA; start bez historii/bez gauge = 250 mA); (d) **cap całkowity** (największe reszty, nigdy powyżej 0x18/LED ani 0x30 łącznie; bez ACK ≤600 mA); (e) cooldown Windows (420 ms/zdarzenie, próg 14,8 s, kara 1,6 s) + wiadro E6 (800/1600 ms); (f) zapisy: „prime” (`05=19`, 02..04=0, `08=06`: tryb torch poziom 0 – hraj9258: flash nie startuje ze standby), potem Windows `02,03,04` = liczniki, `05=0xD9`, `06` (0 gdy ≤250 mA, +stopień wg sumy), `07=(ms−4)/4+1`, `08=0xE7`; (g) `msleep(ms+2)`, **zawsze `08=0x03`** (3 próby), także po błędzie zapisu; przy nieudanym OFF działa watchdog E6.
Denials nie są błędami ioctl (`rc=0`, bez światła, log `TALKMAN_HILL_WIN_DENY reason=…`), żeby nie zabić sesji kamery.
Torch Windows (bit0): `02..04 = level<<5`, `05=19`, `06=07=0`, `08=06`, poziom `hill_win_torch_level`, powyżej 2 tylko z ACK.
Preflash pulsowy (bit2): ten sam błysk (z `06=0x58` w pierwszym), powtarzany co `hill_pre_period_ms` do `hill_pre_frames` razy (49 = 1,5·30+3) albo do OFF/HIGH/INIT/RELEASE; termika naliczana raz na początku serii.
Hooki ISP: `msm_isp_notify` (SOF PIX0) → `msm_flash_sof_notify`, `msm_isp_request_frame` → `msm_flash_capture_request`; w pustych makrach w `msm_isp_util.h`, wywołania na **istniejących liniach** (bez przesunięcia `__LINE__`), aktywne tylko z `-DTALKMAN_HILL_FLASH_HOOKS` (isp/Makefile, tylko z flagą). Do tej pory `flash_sof_sync` nigdy nie dostawał SOF (w drzewie nie było tych wywołań – poprawka błędu E6, nie nowa funkcja).

## 3. Tablica B, generator, instalator

* **Algorytm B (E6c)** wymaga NVM egzemplarza; NVM właściciela zrzucony (E6d, `nibble=ok`, identyczne 2 odczyty). `tools/hill_btable.py` jest **własnym portem** pętli LUT (0x42c034: wszystkie (c0,c1,c2) 0..24, suma ≤48, strumień >200, RG*256 ≥100 – regułę RG≥100 wyprowadziłem z danych: 381 kombinacji odpada, wszystkie z RG<100) i solvera (0x42dcfc: 10 najbliższych, maks. strumień), pracujący na MODELU (krzywe CIE/czułości, widma LED na poziom prądu, skala strumienia). **Weryfikacja z oryginałem w emulacji** (`tests/test_btable.py`): zbiór wierszy LUT identyczny (egzemplarz 10592/10592, domyślny 10542/10542), (RG,BG) wierszy ≤4e-4, solver 60/60 celów identycznych, na obu NVM.
* Tablica w jądrze to **200 wpisów** (egzemplarz) / 192 (domyślny): unikalne wyniki solvera dla siatki zadań (krok 8), ≤3,1 kB (PAGE_SIZE). Jądro wybiera najbliższy wpis do (RG,BG). **NIE 1:1**: błąd względem dokładnego rozwiązania średnio 2,9 (p95 7,8, max 13,8) jednostek RG*256 (~1%).
* **Co jest pochodną Microsoftu:** MODEL (powstaje z oryginalnego kodu 0x42ba28/0x42c034 w emulacji – `tools/build_model.py`, 2,5 min, wymaga `qccamflash8992.sys`) i tablice z niego. Nie ma kodu Microsoftu na telefonie ani w repozytorium; instalator u innych: własny sterownik użytkownika → emulator → model → tablica (albo gotowy model od kogoś z sterownikiem, albo `--allow-default-table`). **Pełny port NVM→widma bez emulatora nie został zrobiony** (~30 KB kodu 0x40e9d4…0x428514 + dane DFC) – wprost w `LOCAL-ONLY.md`.
* **Instalator** `tools/install-hill-table.sh`: stage 0 → `hill_nvm_dump` (zapisuje tylko 08/0a/0b/0d) → weryfikacja długości/nibble → model (`--model`, `--model-dir`, `--emulator-dir`) → `hill_btable.py gen`+`check` → push do `/data/vendor/camera/hill_btable.txt` → opcjonalnie `--apply` (props). `--dry-run` nic nie wysyła. NVM zapisuje prywatnie w katalogu wyjściowym. Nie uruchamiany na telefonie (zakaz) – tylko składnia i logika (część PC przetestowana tymi samymi narzędziami).
* Boot telefonu: `talkman-hill-setup.sh` (z `talkman-hill-flash.rc`, tylko wyzwalacze `on property:…hillflash=1` / `…hillapply=1`): stage 0 → NVM → tablica → parametry z propów → **stage ostatni**.

## 4. HAL (`device/msft/talkman/camera/QCamera2/…`, wszystko za propami `persist.vendor.camera.talkman.re16.*`)

| Prop (domyślnie) | Efekt | Status |
|---|---|---|
| `torchlevel` (1) | poziom torch kafelka i strobe (`QCameraTorch`), jądro i tak obcina do `hill.max_level` (`torchmax`, domyślnie 1) | domyślnie identycznie jak E6 |
| `flashauto` (0), `flashauto_thr` (250) | AUTO w strobe: lampa gdy lux_idx ≥ próg | wzór reguły 1:1 (0x63ceb4, E6c); **próg 250 = HIPOTEZA**; lux_idx = **ESTYMATA** z `exp·ISO/50` (krok 1,03/indeks z E6c, kotwica: dotychczasowa heurystyka 30 ms/ISO 400 = 250) |
| `flashpre` (0) | wait strobe w klatkach: limit = ⌊1,5·fps+3⌋+1 (fps z kadencji metadanych) zamiast 300 ms | limit 1:1 (0x64469c; tabela 30→49, 24→40, 15→26, 10→19, 7,5→15 sprawdzona testem) |
| `flashwb` (0) | (RG,BG) = 256·g_G/g_R, 256·g_G/g_B z AWB (zapas: CCT → 13 punktów Plancka) → `hill_win_target` przed zdjęciem | NIE 1:1 (Windows podaje własny cel); mieszanka do AWB **nie wraca** (port AWB nie ma wejścia flash) |
Red-eye: brak (wartości tuningu nieznane, E6c); nic nie jest zgadywane.

## 5. Co 1:1 z Windows, co NIE

| 1:1 (kod/wartości z emulacji Windows, zweryfikowane testami) | NIE 1:1 z Windows (heurystyki E7, oznaczone w kodzie) |
|---|---|
| rejestry flash 02..08 (`0xD9`, `0xE7`, `06`=0/0x58+stopień wg sumy, `07`=(ms−4)/4+1, normalizacja 4..80 ms), torch 0xC0/0x19/0x06, limity 0x18/0x30, krok 50 mA; budżet baterii 0x40967c+0x409838 (**690 wektorów z oryginału, 0 rozbieżności**, 119 blokad); wiadro 0x406b1c (blokada po 24 zdjęciach przy 0,25 s, po 40 przy 0,5 s, nigdy przy ≥1 s – jak oryginał); algorytm B (LUT 100% zgodny, solver zgodny); NVM: sekwencja odczytu (E6d), reguła nibble, fallback domyślny; reguła AUTO LED (≥ próg), timeout preflashu 1,5·fps+3 | tablica ≤220 wpisów + najbliższy (RG,BG); cap 150/600 mA i ACK; „prime” `08=06` przed `08=E7`; `08=03` po każdym impulsie (Windows polega na timerze `07`, a u dawcy nie wygasa); wiązanie tablicy z CRC NVM; wiadro E6 800/1600 ms jako druga granica; `hill_stage`/`hill_dt_only`/watchdogi E6; torch poziom 1 (Windows 6) domyślnie; preflash pulsowy zamiast per-klatkowego; próg AUTO 250 i lux_idx z ekspozycji; fallback 250 mA po starcie liczony z próbek gauge (gauge `current_now` ≠ próbka IRP Windows, kolejność/przedział próbek inne); `platform14=1` (MSM8992, wnioskowane w E6b, nie odczytane); brak red-eye; AWB flash; synchronizacja z ramką tylko przybliżona (pojedynczy impuls od SOF, bez kolejki per-klatka sensora i `nFlashFramesOn`) |
Pewność sprzętowa: **semantyka licznika [4:0] w trybie `0xE7` nie była mierzona nigdzie** (hraj9258 mierzył torch i `08=07`; jego flash z licznikiem 0x18/0x0d kończył w standby ~15 ms = zapad VPH). Dlatego cap i drabina w PROCEDURZE.

## 6. Testy i dowody (`logs/run-checks.out`: 52 PASS, 0 FAIL)

* **Domyślny build bez zmian:** kod maszynowy (`objdump -d -r`) obiektów domyślnego jądra E7 (`build/kernel-default`) **identyczny** z dostarczonym jądrem z 12.12 dla `isp/{msm_isp_axi_util,msm_isp_util,msm_isp,msm_isp_stats_util}.o` i `flash/{msm_flash,msm_led_trigger,msm_led_i2c_trigger,msm_led_flash}.o`; `.config` identyczny; głównego `boot.img` (`3a3aafc0…f172`) nie ruszono; `BoardConfig.mk`, `device.mk`, `ueventd.talkman.rc` bez zmian (SHA). (Pierwsza wersja haków ISP przesuwała `__LINE__` w printk – wykryte w diffie, naprawione przez wywołania na istniejących liniach.)
* **Host – logika (`tests/hill_win_test.c`, ASan/UBSan):** budżet vs 690 wektorów z emulacji oryginału; seria termiczna; rejestry (3×16 → 06=0x06, 8×3 preflash → 0x58, itp.); cap (100 000 losowych przypadków: nigdy powyżej limitu); parser tablicy (odrzuca >0x18, >0x30, zerowe, zła suma, ucięte, śmieci; fuzz 200 000, zaakceptowana tablica zawsze spełnia limity); CRC32.
* **Host – klej jądra (`tests/hill_win_glue_test.c`):** PRAWDZIWY `hill_win.c` z symulowanym układem: tryb 0 nic nie robi; odmowy (brak tablicy, nieznany NVM, niedopasowany NVM, zły nibble z tablicą egzemplarza, blokada baterii ≥5000 mA, wiadro E6/Windows) = **zero zapisów**; po udanym błysku dokładnie prime+Windows+`08=03` i suma liczników ≤ cap; torch poziom 6 bez ACK = poziom 2; błąd zapisu → i tak `08=03`; pociąg preflashu zatrzymuje się na limicie i po `cancel`; `hill_win_fire` odmawia na stage 1/mode 0/złym ID, bilans CCI; **3000 losowych tablic/capów/obciążeń: nigdy ponad cap/limity Windows i nigdy bity torch w prądach flash**.
* **E6d NVM po dodaniu haka:** test E6d (`hill_nvm.c`: dokładna lista zapisów, whitelista 256×256, standby na każdej ścieżce) przechodzi z hakiem E7 (`tests/run-nvm-regress.sh`).
* **HAL:** `tests/flash_logic_test.cpp` (progi, estymata, kotwica 250, gains→(RG,BG), CCT, odwrotność mapowania jasności `hill.c`).
* **Generator vs oryginał:** `tests/test_btable.py` (sekcja 3).
* **Statyczne limity** (`run-checks.sh`, część 2): domyślne wartości, jedna ścieżka zapisu I²C w `hill_win.c`, kolejność bramek (tablica/NVM → bateria → cap → termika → zapisy), `08=03` po każdym impulsie, hak po bramce stage E6, rc tylko z wyzwalaczami własności, stage zapisywany ostatni w skrypcie, HAL zapisuje tylko `hill_win_target`, brak NVM egzemplarza w źródłach. Mutacje (domyślny cap 1500; usunięcie `hw_off`) powodują FAIL (sprawdzone).
* **Build:** jądro `scripts/build-kernel.sh hill` i `default` (gcc 4.9, bez ostrzeżeń w nowych plikach; `logs/kernel-*.build*.log`); vendor `TALKMAN_HILL_FLASH=true m libflash_hill libmmcamera_mot_imx230_longexp camera.msm8992 talkman-hill-setup` bez błędów (`logs/vendor-hill.build.log`); `libflash_hill.so` i `libmmcamera_mot_imx230_longexp.so` bit-identyczne z E6, `camera.msm8992.so` nowy (kod E7 za propami). Ze `out/` usunięto dodatkowe pliki (`libflash_hill`, skrypt, rc), jak w E6; `out/…/camera.msm8992.so` jest wersją z kodem E7 (wejdzie do obrazu przy następnym pełnym buildzie).
* **Regresje** (`LC_ALL=C.UTF-8`): `codex-p2`, `neon-p3` (też po edycji LUKI), `front-colour-start`, `E6b`: PASS (`logs/regress-*.log`). `E6-hill-flash` i `E6d-hill-nvm` run-checks zgłaszają FAIL tylko tam, gdzie opisują stan drzewa sprzed E7 (łatki E6 nie odwracają się na zmienionych plikach, `Image.gz-dtb` starszy niż `hill_nvm.c`, liczba linii `msm_flash_hill.c` zmienia się o hooki, host-test NVM E6d nie linkuje się, bo `hill_nvm.c` woła teraz hak E7 `hill_win_nvm_update`); ich artefakty (SHA256SUMS) są nietknięte, a test zachowania NVM jest odtworzony w E7 (wyżej).

## 7. Artefakty (SHA-256)

| Plik | SHA-256 |
|---|---|
| `boot-hill-full.img` (= `deploy/new/boot.img`; ramdysk, cmdline, offsety z `deploy-1212/new/boot.img` 3a3aafc0…f172, jądro E7 + DTB E6) | `<SHA>` |
| `modules/vendor/lib/hw/camera.msm8992.so` | `da80849490e8aa0a6a3933bbb3d0e9ea4872a98353f06b5007d7ee062e75f7f9` |
| `modules/vendor/lib/libmmcamera_mot_imx230_longexp.so` (= E6) | `0952fa034c571b0c0669a505f1dbad4bf920187ddb82bb6b4c5a4c2c44b9e3d7` |
| `modules/vendor/lib/libflash_hill.so` (= E6) | `7a7e20e2016bc682013728c2f56ce1f8752ab83dac02d1e317ae2c8b458e19a3` |
| `modules/vendor/bin/talkman-hill-setup.sh` | `dc563a0b160b70e0d8945aeb781cc9dba44ca585276b8b588b71edc2c1387fda` |
| `modules/vendor/etc/init/talkman-hill-flash.rc` | `dd2bdec5166d54fafdf73502fc962c1b85ddb60a093dbb7cf831d6d9226f7dfa` |
| `calib/btable-owner.txt` (LOCAL-ONLY; nvm=<UNIT-DATA>) | `<SHA256>` |
Wszystkie w `SHA256SUMS`; pakiet: `deploy/{files.txt,new/,new.sha256,deploy.sh,rollback.sh}`. Odtworzenie: `scripts/build-kernel.sh hill` (w `build-host/run-ubuntu`) → `scripts/pack-variant-boot.sh`; vendor jak w sekcji 6; tablica: `tools/build_model.py` + `tools/hill_btable.py gen`.

## 8. Pliki zmienione w drzewie (łatki: `patches/01-kernel-hill-win-flash.patch`, `02-vendor-hill-win-flash.patch`; kopie sprzed: `orig/`)

Kernel: `flash/{Makefile,msm_flash_hill.c,hill_nvm.c}` (+ nowe `hill_win.c`, `hill_win.h`, `hill_win_core.h`), `isp/{Makefile,msm_isp_util.h,msm_isp_axi_util.c}`.
Vendor: `camera/sensors/hill_flash/Android.mk` (+ nowe `talkman-hill-setup.sh`, `talkman-hill-flash.rc`), `camera/sensors/imx230_long_exposure/Android.mk` (wymaga nowego modułu tylko z `TALKMAN_HILL_FLASH=true`), `QCamera2/util/{QCameraTorch.cpp,QCameraTorch.h}` (+ nowy `talkman_flash_logic.h`), `QCamera2/HAL/{QCamera2HWI.cpp,QCamera2HWI.h,QCamera2HWICallbacks.cpp}`. Graf `graphify update .` wykonany.

## 9. Ryzyka i otwarte kwestie

1. **Brak jakiegokolwiek testu świecenia Hill na sprzęcie** (E6 krok D nie był wykonany, pierwsze światło to krok 3 procedury). Semantyka licznika w `0xE7`, „prime”, rola GPIO12, mA na poziom torch – niezmierzone. Cap 150 mA to bezpieczeństwo przez ograniczenie, nie dowód.
2. **Brak sprzętowego auto-off:** jedyną gwarancją jest zapis `08=0x03` po impulsie + watchdogi programowe; awaria CCI przy zapalonej lampie = świeci do odcięcia zasilania (wyjąć baterię).
3. `hill_win_fire`/dwie ścieżki zapisu (`msm_flash` i `hill.c`/LED class) bez wspólnego mutexu (jak w E6): w teście używać jednej naraz; kafelek i `hill_win_fire` nie równocześnie.
4. Czy natywna ścieżka (Clark) w ogóle wywoła `CFG_FLASH_LOW/HIGH` po `hillflash=1` – nieznane; wtedy zostaje strobe-torch (poziom 1) i profil Windows-flash testowalny tylko stołowo (`hill_win_fire`).
5. Natywna AEC decyduje o AUTO i preflashu sama; wzory E6c działają tylko w HAL-owym strobe. lux_idx i próg 250 to hipotezy; kolor mieszanki nie wraca do AWB; red-eye nie jest zaimplementowany.
6. Synchronizacja z klatką: SOF to początek odczytu klatki, a ekspozycja następnej zaczyna się wcześniej – offset impulsu względem SOF nie jest zmierzony (`hill_win_ms` ≥ ekspozycja+odczyt, ≤80 ms, przy nieznanym przesunięciu dla rolling shutter tylko część klatki może być oświetlona). Do ustawienia po pomiarze z kamery.
7. Instalator dla innych wymaga własnego sterownika Windows (emulator) albo modelu od kogoś; pełny port NVM→widma nie istnieje.
8. Skrypt/rc w `/vendor` startuje w domenie `init` (SELinux permissive w cmdline; `precompiled_sepolicy` nie przebudowywany, etykieta pliku domyślna). Przy przejściu na enforcing potrzebna reguła/`file_contexts` (jak `init.talkman.charger.sh`).
9. Bateria: `current_now` gauge ≠ próbka obciążenia Windows (IRP do fuel gauge, częstsze próbkowanie w preflashu); z cap 150 mA budżet praktycznie nie ogranicza, ale jest wierny kodowi.
10. Tablica związana z NVM: po wymianie modułu/lampy trzeba powtórzyć instalator (kernel odmówi niepasującej tablicy – to zamierzone).

## STAN ETAPU: zakończony (zakres 1–6 offline: jądro, tablica+generator, HAL, instalator, obraz+pakiet, procedura+testy+raport). Niedokończone: test sprzętowy świecenia (PROCEDURA-TESTU, decyzja i wykonanie: właściciel + sesja główna), red-eye, wsteczne podanie mieszanki do AWB, pełny port NVM→widma bez emulatora, kolejka per-klatkowa preflashu jak w Windows.
