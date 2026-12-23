# L2 • Wyzwalanie lampy przez tor sensora
Codex (L2) • 21.12.2026

18:38 — Na wejściu brak PLAN i RAPORT. LOCKS bez zajętych plików. Zaczynam od grafów i śladu Windows. Punkt odniesienia L1 to działanie latarki, brak obserwowanego błysku po 11 wywołaniach i brak pomiaru FSTROBE. Praca offline, bez telefonu i commitów.

## 18:42 • Dwa odrębne wyzwalacze

- Grafy logs/graphify-out*.log wykonane przed szukaniem w źródłach. Brak symbolu SMIApp w grafach, -src prowadzi do msm_sensor_driver.c i msm_flash.c. W telefonicznych krok4c-100mA.txt w. 5–9 widać po powrocie 08=03. Wspólne założenia L1/E6/E7, F6/F9 i ścieżka A emulatora obowiązują.
- Ghidra (kopia projektu, scripts/ghidra.sh, decomp/), Thumb logs/sensor.S. qccamrearsensor_primarySMIApp8992.sys 0x410164 odczytuje 1a02, bit 0 single, bit 1 multiple. 0x4101be dla obsługi daje min i krok 1 µs, max 0x639b9c64 / zegar w setnych MHz. 0x40c070–a8 ustawia 0136 z (zegar*256+50)/100. 0x40be6c zwraca limity. 0x405e60 wybiera 0x40aa00 przy niezerowym max, 0x40af80 dopiero bez niego i z zasobem CCI. Jest też jawna odmowa „Capture flash is not supported with CCI HW!!” przy zapisywaniu parametrów still. To rozróżnienie zmienia wniosek z samego xref L1.
- Natywny 0x40d04e → 0x41450c, 0x40f0cc bajt, 0x40f138 słowo. Osobny przypadek migawki mechanicznej 0x41608a pomijam. Przy braku potwierdzenia 1a02 nie należy pisać do 0c1b. Alternatywny 0x40b114 układa polecenia przez 0x41fbd0, dopiero SendEmbeddedData wysyła IOCTL 23207b z 48 B i ustawia licznik 2, po którym zgłasza flash. To też nie jest pomiar światła.
- Schemat [RM-1104/1118 ark. 3](https://www.scribd.com/document/849867133/Microsoft-Lumia-950-RM-1104-RM-1118) i flash29 rozróżniają FSTROBE na B1 N1400, TXMASK na GPIO125, TORCH 12 i ENABLE 8. DTB L1 tworzy make-talkman-hill-dtb.py, Hill master 0 SID 30, GPIO12. Tył master 1 SID 10. msm_cci.c:1028 przy MSM_CCI_GPIO_WRITE tylko break. Brak dowodu mapowania fizycznego wyjścia kolejki na FSTROBE. Nie wymuszać GPIO ani MMIO. Wybieram natywną gałąź SMIA przy potwierdzonych możliwościach. Pozostałe moduły mają otrzymać odmowę.

18:44 — logs/windows.log, tests/windows.py. Po próbie z niepełnym stanem solvera (PC 42df56) używam fresh z E6c do wstrzyknięcia znanej trójki po capie. Pomiar VPH i solver są tam atrapami. Osobno pełny przebieg L1. 32 kombinacje, fazy 2/4, 4 wiersze po 400 mA, czasy 8/20/40/80. Dla 24 MHz dopasowanie 04/08/10/20 hex i szerokość bb80/ea60/ea60/ea60. Przy 9,6 MHz 02/04/08/10 i 9600/bb80/bb80/bb80. Test CCI LP dał 44080 µs dla 6000 µs ekspozycji, 3010 linii po 6024 i zegara 476160000. Słowa WAIT mają jednostkę 10 µs. Pliki z files.txt zablokowane i istniejące skopiowane do orig.

## 22.12 • Wznowienie • Codex (L2)

07:42 — Zgodność wszystkich zastanych plików z orig, własne blokady obecne, brak nowego hill_sensor.h. Ponowiłem zapytanie do trzech grafów (logs/graph-resume.log). Test gates.py przed zmianą nie znajduje wyzwalacza. ISP ma już hook PIX i żądania klatki. getLedStrobeMode dopuszcza ON/AUTO na ścieżce torch-only, więc oprócz CFG_FLASH_HIGH potrzebny jest punkt wejścia HAL. Do blokad i orig dodany hill.c. Wybór atrybutu LED pod flash-torch wynika z istniejącej etykiety sysfs_leds i praw hal_camera. Nie rozszerzam polityki SELinux. Punkt końcowy root dla stołu pozostaje osobno.

07:44 — Pierwszy Kbuild potwierdził obecność talkman_strobe_* w System.map. Poprawiona kolizja main w przygotowanym teście (host1.log). host2.log potwierdza E7, L1 i 32 porównania L2. Oddzielny kanał HAL z prawami system:camera 0220 i bez powrotu do torch. W gałęzi flashsof=1 automat czeka na żądanie i PIX SOF do 400 ms, po SOF dopuszcza do 20 ms na wejście do pracy. Przy 0 oraz na stole czeka do 150 ms na następny PIX SOF. Weryfikuję kolejki i warunki odmowy.

07:47 — Host3 i windows64 potwierdziły 64 porównania (dwa zegary), test kolejki z kodem IRQ/worker odrzucił stare i anulowane żądania. AUTO i timeout z E6c bez różnic. Ninja wykonała 8/8. W obrazie libmmcamera_mot_imx230_clark.so w out są pary 0136=18, 0137=00 pod offsetami 6928 i 8de4 hex. To wskazanie 24 MHz, w czasie pracy rozstrzyga odczyt. W w21-scena0.logcat.txt o 17:59:18 QCameraParameters podaje zero natywnych trybów lampy. W ramach przeglądu dodałem odrębną pracę ratunkową OFF dla HAL bez otwartego subdev, wyłączenie zwykłego LOW w L2 i anulowanie przy cancel_picture. Test uprawnień odczytuje atrapę arm przez deskryptor otwarty przed chmod 0220.

## 22.12 • Przejęcie i przegląd • Sonnet (L2)

Codex przerwał na limicie. Logi pokazują, że buildy (07:47) i `run-checks.sh` (07:48, PASS) powstały już po jego ostatnich edycjach, więc dopisane wtedy poprawki były przetestowane. Przegląd pełnego `diff` orig ↔ drzewo wykazał jednak trzy błędy i jedną lukę w OFF, których testy nie obejmowały.

### 1. OFF przed strobem (błąd, najważniejszy)
- **Przyczyna:** po `0c1b=1` kod czekał `ms+2` (10 ms) i pisał `08=03`. Port pisze `0c1a=0`, a bit 3 tego rejestru to „async” (nazwy CCS z jądra: `CCS_FLASH_MODE_RS_ASYNC`, `CCS_FLASH_STATUS_RETIMED`). Windows 0x41450c ustawia ten bit (wartość 8) tylko dla „Lada still case”. Strob IMX230 jest więc synchroniczny z klatką i przychodzi z którąś z następnych klatek (33–67 ms i więcej). Test na telefonie dałby najpewniej „brak światła” z `rc=0`.
- **Dowód:** `tests/l2.c`, atrapa okna strobu: przed poprawką `armed 10 ms` (`logs/strobe-window-before.log`, rc=1).
- **Poprawka:** `talkman_strobe_hold()` w `msm_flash_hill.c` trzyma Hill uzbrojony do 3 nowych początków klatek PIX, nie krócej niż `ms+2` i nie dłużej niż 250 ms. Potem OFF, odczyt `0c1c` (tylko diagnostyka) i `0c1b=0`. Wiadro E6 obciąża całe okno (254 ms) zamiast `ms+4`. Limit prądu, wiadro Windows 420 ms i jeden impuls bez powtórki bez zmian.
- **NIE 1:1 z Windows:** Windows trzyma Hill uzbrojony do końca capture. Alternatywę `0c1a=8` (async, krótkie okno) odrzuciłem, bo to inna sekwencja niż w Windows dla tego sensora.
- **Skutek uboczny:** mutex sensora, `flash_mutex` i mutex latarki są trzymane przez okno, więc AEC demona czeka ok. 3 klatki.

### 2. Podwójny SOF w trybie dual-VFE
- **Przyczyna:** hak SOF jest wołany w `msm_isp_notify` dla PIX każdego VFE. Licznik okna z punktu 1 mógłby policzyć jedną klatkę dwa razy.
- **Poprawka:** początki klatek bliższe niż 2 ms liczą się raz. Czy na talkmanie oba VFE zgłaszają SOF tego sensora, nie sprawdzono. Test w `sync.c` obejmuje oba warianty.

### 3. Losowe `-ENODEV` z `mutex_trylock` sensora
- **Przyczyna:** strzał zaczyna się tuż po SOF, a wtedy demon zapisuje ekspozycję pod `msm_sensor_mutex`. Jedna nieudana próba gubiła błysk. To wniosek z kodu, bez pomiaru.
- **Poprawka:** `talkman_strobe_get()` czeka najwyżej 19 × 0,5–1 ms. Nie powtarza impulsu. Nowy `tests/sensor.c` kompiluje rzeczywisty kod sesji (epoki, stary token, zajęty mutex, zły adres CCI). Ta część nie miała dotąd testu.

### 4. Sensorowy preflash bez pracy ratunkowej OFF
- **Przyczyna:** ścieżka `CFG_FLASH_LOW` (bit 2) przekazywała `off_failed=NULL`. Po dwóch nieudanych `08=03` zostawał watchdog latarki E6 po 60 s.
- **Dowód i poprawka:** `logs/preflash-off-before.log` (FAIL, rc=1), po `hw_rescue_start(0)` PASS. HAL torch-only tej ścieżki nie używa.

### Sprawdzone bez zmian
- IRQ: hak SOF/request tylko atomiki, `ktime_get` i `wake_up`. CCI wyłącznie w kontekście procesu.
- Kolejność blokad `flash_mutex → torch → sensor (ograniczone czekanie)`. Nie znalazłem ścieżki w przeciwnej kolejności. Brak `cancel_*_sync` pod mutexem.
- Zamknięcie sesji i restart strumienia zmieniają token. Worker ma termin 400 ms i 20 ms od SOF. `arm(0)`, `cancel_picture` i każde CFG INIT/RELEASE/OFF/LOW anulują oczekujący strzał.
- Domyślnie wyłączone: `hill_win_sensor=0`, `re16.flashesensor=0`, `flash_sof_sync=0`, `hill_stage=0`.

### Weryfikacja
| Co | Wynik |
|---|---|
| `tests/host.sh` (E7 glue, L1 30 wektorów, L2 64 porównania, okno, IRQ, sesja) | rc=0, `logs/host6.log` |
| `build-kernel.sh` pod flock, wariant Hill | rc=0, `logs/kernel-review.log` |
| `build-vendor.sh` (Ninja z grafu) | rc=0, `no work to do` (HAL i skrypt bez zmian od 07:47), `logs/vendor-review.log` |
| Domyślny kernel: `msm_sensor.o`, `flash/`, `isp/` bez `TALKMAN_HILL_FLASH` | rc=0, brak symboli strobu i obiektów Hill, `logs/kernel-default.log` |
| `package.sh` | rc=0, `logs/pack-review.log` |
| `run-checks.sh` (ARM, host, NVM, HAL, bramki, prawa, transport, codex-p2, neon-p3, front-colour-start) | rc=0, `logs/checks.log` |
| Statyczne limity E7 (sekcja 2 `run-checks.sh`, tylko odczyt) | 11 PASS, 3 FAIL wyjaśnione niżej |
| `android-l2.patch` | stosowanie i cofanie na kopii zgodne bajtowo |

Trzy FAIL z E7 to nieaktualne wzorce: szukane `pulse = true` nie istniało już w `orig` (stan L1); „jedno wywołanie `i2c_write`” liczy teraz zapisy do sensora (Hill nadal tylko `hw_wr`); wzorzec `hw_check_table()` nie pasuje po dodaniu argumentu (kolejność tabela → bateria → cap → cooldown → zapis → OFF sprawdziłem osobno, rc=0). Pełnych `run-checks.sh` E7 i L1 nie uruchamiałem: porównują stare obrazy i piszą do katalogów tamtych etapów.

### Paczka i moduły
| Plik | SHA-256 |
|---|---|
| `deploy/boot/new/boot.img` (10 379 264 B, baza L1) | `<SHA>` |
| pełna partycja po L2 | `a03e5a59732a7d077f52011e0965e089f2fafd81f0104d777b7bbf153de6b9f7` |
| `vendor/lib/hw/camera.msm8992.so` | `ee71b84ef41e067c128def13667e8b57d145a974e889187e885d7005e493173b` |
| `vendor/bin/talkman-hill-setup.sh` | `42d74a8c3cfc9b18f36c4999a3688c42b5888b976b3e0f0f0f5cc315918ed843` |

[Instalacja i rollback](deploy/README.md), [procedura właściciela](PROCEDURA-TESTU.md), źródła w `android-l2.patch`. Wymaga wdrożonych W12 i L1. Sumy zawarte w `SHA256SUMS`.

### NIE 1:1 z Windows
Okno 3 klatek / 250 ms i OFF po nim; szerokość strobu = `hill_win_ms` (Windows liczy z ekspozycji i odczytu); HAL uzbraja przez atrybut LED; powiązanie z klatką przez request + SOF; brak gałęzi CCI GPIO (odmowa przy braku `1a02`); ograniczone czekanie na mutex; osobna praca ratunkowa OFF; obciążenie wiadra E6 całym oknem.

### Ryzyka i pytania otwarte (wymagają telefonu)
- Nie wiadomo, czy IMX230 zgłasza `1a02` bit 0 i czy jego wyjście strobu jest połączone z FSTROBE.
- Nie wiadomo, czy Hill reaguje na FSTROBE przy `05=d9`. Jeśli świeci od samego `08=e7`, błysk może trwać do całego okna (prąd nadal ≤ cap, ≤600 mA bez ACK).
- Ścieżka HAL z `flashsof=0` nie gwarantuje, że zapisane zdjęcie ZSL jest oświetlone. Z `flashsof=1` HAL1 może nie wysyłać żądań klatek (`rc=-110`, bez błysku).
- Bez ZSL przełączenie trybu sensora unieważnia token, błysk dla zdjęcia w pełnej rozdzielczości nie zadziała.
- Kontekst SELinux atrybutu `hill_sensor_arm` niesprawdzony (telefon jest permissive; sprawdzić `ls -Z` i `avc`).
- Trwały błąd OFF: 30 prób ratunkowych, potem Hill może zostać uzbrojony. Procedura każe odłączyć zasilanie.
- W13, jeśli zmieni HAL lub skrypt Hill, wymaga przebudowy paczki na nowej bazie (skrypt odmówi wdrożenia).

(Sumy boot z tej sekcji są nieaktualne, patrz sekcja po recenzji.)

## 22.12 • Poprawki po recenzji • Sonnet (L2)

Wszystkie sześć ustaleń sprawdzone w kodzie i potwierdzone. Doprecyzowanie do 1: `hill_dirty` było ustawiane tylko w torze subdev `CFG_FLASH_LOW` (tam zostawał watchdog E6 60 s); tor `hill_win_sensor_fire` (ramię HAL i stół) omijał je całkiem.

| # | Przyczyna | Poprawka |
|---|---|---|
| 1 | Tor sensora nie zostawiał stanu „uzbrojony”; po nieudanych OFF i 30 próbach ratunkowych nic nie wysyłało już `08=03` | `hw_armed` ustawiane przed sekwencją z `08=e7`, czyszczone tylko przez potwierdzony zapis `08=03` (`hw_off`). Praca OFF 500 ms, potem 30 × 100 ms i 60 × 1 s, komunikat `gave up`. Nowa runda: `brightness=0`, `hill_sensor_arm`, `INIT/LOW/OFF/RELEASE`, wybudzenie. OFF i anulowanie strzału przed uśpieniem i restartem (notifiery). Praca ratunkowa usunięta, zastępuje ją ta jedna |
| 2 | `ack` z parametru trafiał do limitu także w torze sensora (test: 1500 mA z wiersza tabeli) | w torze sensora `ack=0`: najwyżej 600 mA; `cap_ma` w statusie pokazuje to samo. Żaden limit niepodniesiony |
| 3 | `msm_flash_load_charge` przy budżecie `<=0` przepuszcza wszystko | tor sensora odmawia (`-EPERM`), zanim cokolwiek zapisze |
| 4 | `l2.c` podmieniał `talkman_strobe_hold` i ignorował czas w budżecie E6 | nowe `tests/review.c` + `review.sh`: cały prawdziwy `hill_win.c` oraz wycięte z `msm_flash_hill.c` i `hill.c` budżet, tor uzbrojenia, `msm_flash_config`, release, SOF i latarka; udawane tylko magistrala, czas i kolejka prac |
| 5 | instrukcja awaryjna i limit przed 50 mA | `PROCEDURA-TESTU.md`: nowa sekcja gaszenia, `flashcap=50`, obowiązkowe `cap_ma=50 ack=0`, hipoteza braku „prime” |
| 6 | `adb wait-for-device` nie wraca w recovery | pętla `get-state` z limitem 60 s; w recovery tylko `boot rollback` (tymczasowo `/tmp`); ręczne przywrócenie w `deploy/README.md` |

Dowody:

| Co | Wynik |
|---|---|
| `review.sh` na źródłach sprzed poprawek (`build/pre-review`) | rc=1, 9 z 14 pada, `logs/review-before.log` |
| `review.sh` po poprawkach | rc=0, 14 z 14, `logs/review-after.log` |
| Mutacje (naliczenie okna, przechwycenie HIGH, anulowanie, czyszczenie stanu, ponowienie przez zdarzenie, ponowienia pracy) | każda daje rc=1 we właściwym przypadku, `logs/review-mutations.log` |
| `transport.py` ze starym / nowym `transfer.py` | rc=1 (wisiałby w recovery) / rc=0, `logs/transport-before.log`, `logs/transport-after.log` |
| `tests/host.sh` | rc=0, `logs/host7.log` |
| `build-kernel.sh` pod flock | rc=0, `logs/kernel-review2.log`; od poprzedniej paczki zmienione tylko 5 plików Hill |
| `package.sh`, `run-checks.sh` (z `codex-p2`, `neon-p3`, `front-colour-start`) | rc=0, `logs/pack-review2.log`, `logs/checks.log` |
| `android-l2.patch` | odtworzony, stosowanie i cofanie zgodne bajtowo (9 plików) |

Aktualna paczka: `boot.img` (10 379 264 B) `<SHA>`, pełna partycja po L2 `<SHA>`. Vendor bez zmian (`ee71b84e…`, `42d74a8c…`). HAL i pozostałe pliki vendor nieruszane.

Ryzyka, które zostają:
- „Potwierdzony `08=03`” to zapis przyjęty przez CCI, bez odczytu zwrotnego rejestru.
- Praca OFF czeka na `flash_mutex`; wszystkie oczekiwania pod nim są ograniczone, ale zawieszony wątek z tym mutexem zablokowałby też ją.
- Po `gave up` i przy trwałym błędzie magistrali sterownik nie zgasi Hill; pozostaje odłączenie zasilania. Uśpienie nie jest wtedy blokowane.
- `brightness=0` i wybudzenie po nieudanym OFF mogą zgasić także włączoną później latarkę.
- `flash_load_budget_ms` ustawiony bardzo wysoko nadal praktycznie wyłącza budżet E6 (odmowa tylko dla `<=0`); zostaje cooldown Windows.
- Poza zakresem (stan L1, do osobnego etapu): stołowy `hill_win_fire` przy `hill_win_sensor=0` po dwóch nieudanych OFF trzyma CCI i nie ma pracy ponawiającej.
- Przywracanie przez LK2ND i TWRP nie było ćwiczone z tą paczką; notifiery uśpienia sprawdzone tylko na hoście.

STAN ETAPU L2: zakończony offline
