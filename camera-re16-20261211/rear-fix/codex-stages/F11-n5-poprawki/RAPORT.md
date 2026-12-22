# F11 · Poprawki N5b przed N6, 19.12.2026

Przejęto trzy blokady N6. Zgodnie z krokiem 0e/h dodatkowo zablokowano wywołanie w `QCamera3PostProc.cpp` i nagłówek `talkman_zsl.h`, testy N5 i wpis do raportu N6. Kopie pod `orig/` z pełną ścieżką od work. [Zapytanie grafu](logs/graph.log) przed wyszukiwaniem. Zmiany tylko offline, bez ADB, telefonu, jądra i commitów. Propy poniżej mają prefiks `persist.vendor.camera.talkman.re16.`, domyślnie 0.

## Punkt wyjścia

[Uwagi F10](../F10-architektura-plan/PROJEKT.md#uwagi-do-n5) i powtórka na kopii testów w F11. Kryterium poprawki to konkretny numer żądania HAL oraz rezerwacja RAW w chwili BLOB, bez zgadywania brakującej klatki po czasie.

## g, h · identyfikacja i selektor

[Powtórka F10 przed zmianą](logs/F10-before.log) potwierdziła 4 przypadki HAL i 2 rozbieżności dla duplikatów. [Testy przed](logs/red.log) i [po zmianie](logs/green-core.log). Nagłówek `talkman_zsl.h` przerywa przy zerze dopiero po aktualizacji w pętli (`qccamisp8992.sys` 0x0040cbc8–ca, 0x0040cc02–0e). W N5 dodałem duplikaty, remisy i nowszych kandydatów. ARM 126/126, 1:1 dla zbadanych wektorów. `0x0046ab08–28` odejmuje lag od celu, selektor porównuje moduł różnicy. Nowszy kandydat może wygrać. Brak podstaw do bezwarunkowego odcinania dodatniego znaku. Przy `zsl=1/2` wymagane jednoznaczne, niezerowe ID VFE tego samego aparatu i poprawne dane. Usunięto ts-direct i ts-comp, brak udowodnionej granicy poniżej pół okresu. To zabezpieczenie **NIE 1:1 z Windows**.

## e, f · przypisanie do JPEG i rezerwacja

`QCamera3Channel.cpp` 1738/1898 wiąże pamięć docelową JPEG i `markFrameNumber`. To samo ID wraca w callbacku ok. 1645. `QCamera3PostProc.cpp::encodeData` zestawia teraz numer bufora docelowego z ważnym `CAM_INTF_META_FRAME_NUMBER`, osobno przenosi numer VFE z `src_metadata`. Brak lub konflikt klucza wyklucza wybór. W `talkman_arc_hal.cpp` rejestracja po walidacji parametrów przypina wybrany slot po sekwencji i zapamiętuje metadane także wtedy, gdy dotrą po RAW. Nadpisanie pomija rezerwacje i kopie w toku. Bez dodatkowych wielkich buforów. Pusty wpis, ponowny odbiór i piąte żądanie wypierające najstarsze nie pożyczają innego klucza. Kolizja dwóch rezerwacji jednego RAW daje pominięcie drugiej. Odrębny fallback bieżącego RAW przy aktywnym ZSL wymaga numeru VFE z metadanych. Flush, rekonfiguracja i zamknięcie unieważniają rezerwacje. **NIE 1:1 z Windows** dla polityki HAL.

## a–d · cykl życia

- a. Przed N5 (`N5-worker-zsl/orig/.../talkman_icarosd.c` 580–617) rodzic ignorował SIGCHLD, handler przywracał SIG_DFL. Przy starcie bez `arcworker` powrót do tych dyspozycji i poll trzech FD bez timera. Z workerem SIGTERM/SIGINT ustawia flagę i budzi poll nieblokującym self-pipe. Brak możliwości przygotowania obsługi sygnałów przerywa start nadzorcy.
- b. Ważne metadane podglądu przy otwartym aparacie uruchamiają co 60 s lekki HEARTBEAT, wyłącznie przy `arcworker=1`. Odnawia istniejącą dzierżawę, nie otwiera ponownie aparatu po CLOSE. Bez klatek nadal obowiązuje termin 180 s. **NIE 1:1 z Windows**.
- c. `RE16_ZSL_SKIP` rozróżnia `meminfo-unreadable` i `low-memory`, z errno i dostępną pamięcią.
- d. Do próby po pierwszym uruchomieniu włączono oba typy sysfs, również przy 0/0. Reguł sepolicy nie zmieniano.

## i · dodatkowe ryzyka

AUTO_FLASH, jawne ENABLE_ZSL=false i nieznane ponownie użyte ustawienia wykluczają historię. Sprawdzane są obie informacje o błysku i pełnym polu, z historii i z bieżącego zdjęcia. Nie rekonstruuję całego CaptureResult ze starszej klatki. W nadzorcy ponowna ocena termiki podczas podbicia, odwołanie także przy utracie odczytu. Wspólne 35 s od odebrania żądania na warmup, zadanie i ewentualny zimny proces. Nieblokujący connect i ograniczone czekanie poll. Po wysłaniu FD bez wiarygodnej odpowiedzi brak ponownego renderowania do tego samego FD. Pozostaje margines względem 40 s odbioru HAL, bez gwarancji ograniczenia blokującego I/O plików lub czasu przed odebraniem pakietu. To lokalne zabezpieczenia **NIE 1:1 z Windows**.

## Dokończenie po Codexie (Neon, 19.12.2026)

Wykonawca przejmujący: `Neon (F11 po Codexie)`. Przejęto blokady Codexa w `rear-fix/LOCKS.md`, zweryfikowano pełny diff względem `F11-n5-poprawki/orig/` dla wszystkich 8 zmodyfikowanych plików w `android-19/**` (`QCamera3HWI.cpp`, `QCamera3PostProc.cpp`, `talkman_arc_hal.cpp`, `talkman_arc_hal.h`, `talkman_zsl.h`, `talkman_arc_worker_mgr.inc`, `talkman_arc_worker_protocol.h`, `talkman_icarosd.c`) oraz 3 zaktualizowanych testów N5 (`test_zero_impact_static.py`, `test_zsl_core.c`, `test_zsl_unicorn_and_pixels.py`). Nie cofano ani nie nadpisywano żadnych zmian Codexa.

### Build i moduły (flock)

Uruchomiono pełny build Androida pod `flock $WORK/.android-build.lock`: `build.sh m` (`m -j12 camera.msm8992 talkman-icarosd`, pełny Soong + Ninja poza piaskownicą: `build completed successfully`). Zapisano `F11-n5-poprawki/modules.sha256`.

| Moduł (w `out/target/product/talkman/`) | SHA-256 (16 zn.) | Uwagi |
|---|---|---|
| `vendor/lib/hw/camera.msm8992.so` | `7744b4c88768032d` | ARM32 ELF, przebudowany w F11 |
| `vendor/bin/talkman-icarosd` | `4d120d4a22c8006e` | ARM32 ELF, przebudowany w F11 |
| `vendor/bin/talkman-icaros-worker` | `24a467b1ff5edcf9` | ARM32 ELF, bez zmian z N5b (ABI IPC identyczne) |
| `vendor/etc/init/talkman-icarosd.rc` | `30a697ea1969648b` | bez zmian z N5b |
| `vendor/etc/init/hw/init.talkman.camera.rc` | `51ac17f19700c0de` | bez zmian z N5b |
| `vendor/etc/selinux/vendor_property_contexts` | `95a0eb4d294ad231` | bez zmian z N5b |
| `vendor/etc/selinux/vendor_sepolicy.cil` | `27f0a00b68f3153e` | bez zmian z N5b |
| `vendor/etc/selinux/precompiled_sepolicy` | `ac99e067b45fb5ec` | bez zmian z N5b |
| `vendor/bin/talkman-icaros-direct-analyzer` | `100803b4a73a0792` | zachowany z F3/F8 (kontrola regresji) |

### Testy offline i regresje

1. **`F11-n5-poprawki/run-checks.sh` (7/7 PASS, `logs/run-checks.log`):**
   - `[1/7]` Weryfikacja `F11/modules.sha256` (2/2), nagłówków ARM32 ELF, 6 niezmienionych modułów N5b i `talkman-icaros-direct-analyzer`.
   - `[2/7]` Markery binarne F11 (`RE16_ARC_WORKER_HEARTBEAT`, `meminfo-unreadable`, `no-request`, `request=%lld`, `RE16_ARC_WORKER_ABORT`, `thermal-unreadable`, brak `ts-direct`/`ts-comp`) oraz domyślne propy `arcworker=0`, `zsl=0`.
   - `[3/7]` `tests/host.sh` (ASan/UBSan): nadzorca `manager.c` (`arcworker=0` z `SIGCHLD=SIG_IGN` i domyślnym `SIGTERM` bez self-pipe; `arcworker=1` z wybudzeniem `poll()` przez self-pipe przed `poll`; `HEARTBEAT` odnawia tylko istniejące `OPEN`; cofnięcie boostu przy 48,0 °C i przy nieczytelnym `msm_therm`; wspólny budżet 35 s; seqpacket sukces / błąd / zła sekwencja / timeout -> `ARC_JOB_UNCONFIRMED`), selektor Unicorn `qccamisp:0x0040cb70` (320 wektorów + 3 duplikaty `[0,0,100]`, `[0,0,0]`, `[-100,0,0]` → F11=1 == Windows=1) oraz skompilowana jednostka `talkman_arc_hal.cpp` (zero-impact przy 0/0, heartbeat, regresje F10: zamiana 41/42 w obu kolejnościach, wyparcie 5. żądania, brak/późne metadane, crop/lampa/veto, a także 20 MP scena A z przypiętym MIPI10 + 24 callbackami między rezerwacją a odbiorem → RAW16 bit-exact).
   - `[4/7]` `N5-worker-zsl/tests/test_zero_impact_static.py` (`PASS_N5B_ZERO_IMPACT_STATIC`, w tym nowy test `wmgr_init_signals(supervise)`) i `host_init_verifier`.
   - `[5/7]` N5 ASan/UBSan `test_worker_policy` + `test_zsl_core` + `test_daemon_e2e.py` (wszystkie scenariusze `[1]`–`[8]` PASS).
   - `[6/7]` `N5-worker-zsl/tests/test_zsl_unicorn_and_pixels.py`: Unicorn Path A `qccamisp:0x0040cb70` **126/126** wektorów 1:1 + 20 MP ZSL vs bez ZSL NV12 (`44361d0b4e963b16`) i JPEG (`e6420d0e6e9a80a2`) **100% bit-exact (0 różnic)**.
   - `[7/7]` `tests/verify_windows.py` (`PASS Windows ARM instructions and literals`).
2. **`N5-worker-zsl/run-checks.sh`:** kroki `[2/11]`..`[9/11]` **ALL PASS** (w tym `test_persistent_worker_emu.py` FA 3 zdjęcia bit-exact NV12 `a5762e0bbbfeccc9`); krok `[1/11]` wykazuje wyłącznie oczekiwane historyczne SHA N5b dla 2 modułów przebudowanych w F11 (`camera.msm8992.so`, `talkman-icarosd`).
3. **Regresje (`regress.sh` + potwierdzenie COMMON/F1/F1b):**
   - `rc=0`: `codex-p2`, `neon-p3`, `front-colour-start`, `F1-scena1217`, `F1b-front-turkus`, `N3`, `N4`, `F10`.
   - `rc=1` wyłącznie z wcześniej znanych przyczyn historycznych (zero nowych regresji funkcjonalnych): `F2` (`test-artifacts.py` porównuje historyczny zestaw prop/rc sprzed N5), `F3`/`F5`/`F6`/`F7`/`F8`/`N2`/`N5` (historyczne `modules.sha256` przebudowane w późniejszych etapach — funkcjonalne testy przed `sha256sum` przeszły), `F4` (`verify.py` sprawdza historyczny diff sepolicy sprzed N5), `F9`/`N1` (dry-run łatek już zastosowanych w F8).

### Podsumowanie „NIE 1:1 z Windows” (dopisane do `LUKI.md`)

- **1:1 z Windows:** selektor `talkman_zsl_find_nearest_100ns` (`qccamisp8992.sys:0x0040cb70`, 126/126 + 320+3 wektory, w tym duplikaty przy 0).
- **NIE 1:1 z Windows:** (1) twarde wykluczenie `ts-direct`/`ts-comp` i wymaganie jednoznacznego niezerowego VFE `frame_idx` (fail-closed); (2) polityka rezerwacji/przypinania slotu RAW w HAL3 po `requestFrame` (kolejka 4 żądań, brak pożyczania obcych kluczy, wykluczenie kolizji i brak rekonstrukcji całego `CaptureResult`); (3) lekki `HEARTBEAT` co 60 s z metadanych podglądu; (4) wspólny budżet 35 s w nadzorcy, blokada ponownego renderu na niepotwierdzonym FD (`ARC_JOB_UNCONFIRMED`) oraz ciągła ponowna ocena termiki `msm_therm < 48 °C` z odwołaniem przy utracie odczytu.

### Jak sprawdzić na telefonie (SCENA-TESTOWA.md → „Testy odłożone” w `KOLEJKA-1do1.md`)

1. **Po pierwszym boocie z nowym sepolicy (także przy `re16.arcworker=0`, `re16.zsl=0`):** sprawdzić `dmesg`/`logcat` pod kątem 0 AVC dla nowych typów `sysfs_cpu_scaling_min_freq` i `sysfs_kgsl_min_pwrlevel` (relabel działa przy każdym starcie systemu), potwierdzić natychmiastowe zatrzymanie `talkman-icarosd` na `SIGTERM` (`stop talkman-icarosd`) oraz brak `RE16_ARC_WORKER_HEARTBEAT` i `RE16_ZSL_*`.
2. **Przy `re16.arcworker=1, re16.zsl=0`:** zostawić otwarty podgląd >3 min (>180 s) → oczekiwać co ~60 s `RE16_ARC_WORKER_HEARTBEAT camera=0 sent=1 errno=0`, brak `RE16_ARC_WORKER_LEASE_EXPIRED`, a po zamknięciu aparatu i po zatrzymaniu `talkman-icarosd` czyste wyjście bez wiszącego `poll()`. Przy podgrzaniu `msm_therm >= 48 °C` w trakcie zdjęcia oczekiwać `RE16_ARC_BOOST state=0 ref=0 reason=thermal-limit`.
3. **Przy `re16.zsl=1` (scena ze stoperem i seria 2 zdjęć z różną lampą / lag 100–200 ms):** oczekiwać `RE16_ZSL_SELECTED ... meta_match=frame-idx ... request=<N>` bez zamiany żądań i bez cofania do klatki po nadpisaniu 8-klatkowego ringu; przy `AUTO_FLASH` / `ENABLE_ZSL=false` / braku wpisu oczekiwać `RE16_ZSL_SKIP reason=flash|disabled|no-request|meminfo-unreadable`.

STAN ETAPU F11: zakończony offline
