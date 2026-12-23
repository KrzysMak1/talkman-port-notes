# W13 • Sonnet (W13) • raport

## 1. Błąd spustu w trakcie CAF

### 1.1 Co pokazują logi (system na telefonie = W8; fastshot W12 nie brał udziału)
Skrypt przeglądu: 101 zdjęć we wszystkich logach telefonu (znacznik `TALKMAN_CPP_RESULT intent=2`).

* **„brak zdjęcia” (phone/w21-clar1-0.logcat.txt): przyczyna NIE jest w AF.** AF stało w state=4 od 18:03:46.366 (7,4 s przed spustem). Aplikacja wysłała still (18:03:53.712), HAL przyjął (frame=203, 53.803), CPP oddał wynik (54.277). Po tym HAL nie utworzył sesji JPEG (`mm_jpeg_create_session`), która przy każdym innym zdjęciu pojawia się ok. 20 ms po metadanych. Przejścia AF 1→2→3→4 o 54.6-55.4 to restart CAF PO zdjęciu; `afTrigger=2` to zwykły cancel po still. To jedyne zdjęcie bez JPEG na 101; 11 zdjęć zrobionych w stanach AF 1-3 dało JPEG. Dokładne miejsce zacięcia w postprocesorze/dostarczeniu klatki nie jest do ustalenia z tych logów (CDBG wyłączone).
  W `UWAGI-TESTY-20261221.md` zapisano dla tego przypadku „brak żądania still”. Logi temu przeczą: `RE16_REAR_STILL_REQUEST_APP` 18:03:53.712, `RE16_REAR_STILL_REQUEST frame=203` w HAL 53.803. Po wyniku z 54.277 aplikacja nie dostała obrazu (brak `ARC_RAW_SIGNAL`, który w sąsiednim udanym przebiegu w21-clar2-1 pojawia się ok. 430 ms po wyniku).
* **„rozmyte” (phone/w21-scena0.logcat.txt): skan CAF 2→3→4 był ok. 3 s PO zdjęciu.** Przed zdjęciem (28.629) AF Windows nie opublikował żadnego ORIGINAL_AF_STATE: powtarzane `RESTORE_NATIVE reason=original-worker-input` (ramki 11, 64, 117, 170), soczewka stała na physical=901 (ostre pozycje w tej scenie ok. 874-877). Czyli oryginalny worker AF odrzucał wejście (`input_accepted=0`), a nie „spust przerwał skan”.
* **Prawdziwa osobna różnica względem Windows:** przy domyślnym „optimise for latency” aplikacja strzela natychmiast także w trakcie skanu CAF (np. log Z-z42-afwinbf: still przy AF state 2). Nic nie czeka na ostrość.

### 1.2 Co robi Windows (Microsoft.CameraApp.WP.dll)
* `FocusEngine.AssureFocusAsync`: stan Focused → zdjęcie od razu; stan Searching lub Lost → `WaitForCafAsync` (czeka na Focused/Failed, z limitem czasu); wynik inny niż Focused → `SweepFocusAsync` (pojedynczy przebieg AF) i dalej zapasowe ustawienie ostrości.
* `CaptureFocusTask.RunAsync`: całość ograniczona `CancellationTokenSource.CancelAfter(5000 ms)`.
* Wartość samego limitu CAF (pole FocusEngine+0x20) **nieustalona**.


### 1.3 Poprawka i dowód
* Błąd potwierdzony testem odtwarzającym na **niezmienionym kodzie W12**: `tests/shutter_caf.py --source orig` kończy się rc=1 („still fired while CAF is scanning”). Test wykonuje prawdziwe metody `Preview` na atrapie kontrolera.
* Poprawka za `persist.vendor.camera.talkman.re16.cafwait` (domyślnie 0): demon zgłasza bit w odpowiedzi ARC v6, `Preview.lumiaAssureFocus()` wykonuje sekwencję Windows (1.2), `CameraController2` udostępnia stan AF i AF z własnym limitem. Po zmianie `tests/shutter_caf.py` rc=0.
* Poprawka dotyczy różnicy „strzał w trakcie skanu”. **Nie naprawia** braku zdjęcia z w21-clar1-0 (przyczyna w ścieżce postprocesor/JPEG, nieustalona) ani odrzucania wejścia przez worker AF z w21-scena0 (kod błędu nie był logowany). Dla obu dodano zapis: etapy `TKD_STAGE_*` i stała linia `RE16_AF_REJECT frame= exchange= status= accepted=`.
* Liczby NIE 1:1 z Windows i ograniczenia: `../../neon-p3/LUKI.md`, sekcja W13.

## 2. Uwagi z recenzji W12

| # | uwaga | zmiana | dowód |
|---|---|---|---|
| 1 | rawfd na torze HAL: `mkstemp` nie da się zapieczętować, a rezerwa była wyłączona | po nieudanym `F_ADD_SEALS` worker włącza rezerwę arcreserve dla kolejnych zadań | `tests/worker_packet.py --mutate` (też mutacja bez rezerwy), rc=0 |
| 2 | wyrównanie rawfd: `packet+56` = 24 mod 32 | pożyczany tylko bufor z `(pkt+56)%32==0`, inaczej kopia | ten sam test; mutacja bez warunku wykryta |
| 3 | `ARC_SCALER_RETRY` ponawiał na zapieczętowanym FD | `retryPacket()` buduje nowy pakiet i FD | `tests/arc_retry.py`, rc=0 |
| 4 | wspólna nazwa pliku tymczasowego arccache | `<nazwa>.<pid>.<tid>.tmp` | `tests/cache_tmp.py`, rc=0 |
| 5 | W12 `deploy.sh` bez kontroli odcisków platformy | poprawiona kopia `deploy-poprawione/W12` | `tests/transport-w12.sh` (obca platforma: rc=2), rc=0 |
| 6 | W10 `deploy.sh` nietransakcyjny | kopia `deploy-poprawione/W10` na transakcji W12 | `tests/transport-w10.sh`, rc=0 |

Skutek uboczny punktu 2: mapowany FD zaczyna się od strony, więc `packet+56` nigdy nie jest wyrównane do 32 i **worker zawsze kopiuje dane przy rawfd**. Zysk „zero-copy” z W12 po stronie workera znika (mapowanie bez czytania gniazda zostaje). Przywrócenie wymagałoby nagłówka pakietu o długości 64 B w HAL, demonie i workerze. Harness W9/W12 oczekiwał `borrowed=1`; w kopii `tests/w12/profile_arc.py` oczekuje teraz `borrowed=0`.

Katalogów W10 i W12 nie zmieniano. `WGRANIE-20261221/wgraj.sh` nadal woła ich oryginalne skrypty.

## 3. Diagpack (`re16.diagpack`, domyślnie 0)

Format: `android-19/device/msft/talkman/camera/talkman_diagpack.h`, czytnik `tests/analiza/tkdg.py`. Pliki `/data/vendor/camera/diag/<tag>-<0..3>.tkdg`, do 16 MiB każdy, 4 na tag, najstarszy nadpisywany. Przy 30 kl./s tagi `af` i `ae` mieszczą ok. 2 ostatnich minut (szacunek z rozmiaru rekordu, nie zmierzony). Przy 0 każdy hak kosztuje jeden odczyt właściwości.

| tag | gdzie | rekord |
|---|---|---|
| hal | QCamera3HWI | wynik każdej klatki: SOF, ET, ISO, AWB, CCM, AF/AE/AWB, lampa, crop, twarze framework i backend (po PP) |
| jpeg | PostProc, Channel | etapy zdjęcia od metadanych reprocess do JPEG |
| af | af_live_bridge | siatka BF każdej klatki statystyk, pozycja soczewki, AEC; odrzucenia workera |
| ae | aec_live | BHIST 4x256, średnie BG w blokach 16x12, ET, AG, DG sensora, DG ISP z momentem submit |
| ack | sensor_ack | zapis CCI: linie, shift, gain, czas zakończenia |

Ograniczenia:
* **Nie zbiera:** Embedded Data i PIX, aktywnych banków DMI/LTM/gamma (tylko wpisy z `ispackdiag`), pakietów CPP ASF/WNR/TNR, próbek gyro i OIS, zatrzaśniętego w sensorze shift (jest wartość zapisana), pełnej siatki BG (tylko średnie 16x12, więc nie da się na nich odtworzyć solvera AEC/AWB bit w bit).
* „DG ISP” to ostatnio wysłany program, bez dowodu, której klatki dotyczy (`physical_frame_bound=false`).
* Katalog `diag` musi utworzyć skrypt sesji (`camera:camera 0770`): domena `camera` nie ma prawa tworzyć katalogów. Bez tego rekordy `af`, `ae`, `ack` mogą nie powstać.
* Jądra nie zmieniano.

## 4. Skrypt sesji

`camera-re16-20261211/phone/w13-sesja.sh` (numer `LUMIA`, domyślnie <SERIAL>). Sceny S1-S11, S12 z lampą tylko po potwierdzeniu L1/L2. Przywraca właściwości także po przerwaniu, kasuje pliki diag tylko po zgodnym pobraniu. Sprawdzony wyłącznie na atrapie adb (`tests/sesja.py`, rc=0).

## 5. Analizatory

`tests/analiza/analiza.py KATALOG` + lista 41 grup w `luki.tsv`. Dla każdej grupy: czy są pomiary i czego nadal brakuje. **Żadnej luki sam nie rozstrzyga.** **Nie wykonano** replayu oryginalnego ARM w Unicornie na zebranych danych (brief punkt 5): harnessy z wcześniejszych etapów oczekują pełnych statystyk, których diagpack nie zapisuje.

Sprawdzone na syntetycznej sesji (`tests/analiza_test.py`, rc=0) i na starych logach `phone/` (`logs/analiza-stare-logi.txt`: 22 grupy z danymi, 12 bez danych, 7 niezbieranych; wskazuje ramkę 203 z w21-clar1-0 jako jedyne zdjęcie bez zadania JPEG).

## 6. Paczka

`deploy/` z README (kolejność i wycofanie). Zawiera 5 modułów vendor i APK 9669. Baza HAL to **L2**, więc wgranie po W9 → W10* → W11 → W12* → L1 → L2 → W13 (* poprawione kopie). APK podpisany `sign-apk-re16.py`, certyfikat SHA-256 `25b90711…d03c4`.

`libtalkman_windows_af.so` i `libtalkman_sensor_ack.so` idą z bieżącego drzewa: od ostatnich paczek (W8, W6) zmieniły się w nich tylko źródła W13 (sprawdzone po czasie modyfikacji plików, nie przez odtworzenie binarek bazowych). Pliki SELinux w `out/` różnią się od tych z W12 i **nie** są w paczce; uprawnienia potrzebne diagpack sprawdzono w CIL z W12.

## 7. Testy i buildy (rzeczywiste kody)

| co | wynik |
|---|---|
| `build.sh` (HAL, icarosd, libtalkman_windows_af, libtalkman_sensor_ack; Ninja pod flock) | rc=0 (`logs/build.log`) |
| `build-worker.sh` | rc=0, worker SHA 5e2637a4… |
| `build-apk.sh` (APK 9669, 167 testów jednostkowych, podpis, apksigner v2/v3) | rc=0 |
| `run-checks.sh` (nowe testy, transporty, testy W12 w kopii, codex-p2, neon-p3, front-colour-start, W9 manager/hal QUICK, macierz ARC) | **ALL PASS, rc=0** (`logs/run-checks.log`) |

Testy W12 w `tests/w12/` to kopie ze zmienionymi ścieżkami i czterema dostosowaniami do W13: `fd.py` (nowa funkcja `load_packet`), `app.py` (metody AF W13 poza wycinkiem; pokrywa je `shutter_caf.py`), `profile_arc.py` (atrapy `getpid`/`gettid`, `borrowed=0`), `times.py` (testuje skrypt W12). Z W12 nie uruchomiono `policy.sh`, `chain.sh`, `windows.sh`, `apk.py`, `regress.sh` osobno: polityka i shadery nie zmieniały się w W13, a zestawy z `regress.sh` są w `run-checks.sh`.

## 8. Czego nie zrobiono

* Przyczyny braku zdjęcia w w21-clar1-0 nie ustalono i nie naprawiono.
* Przyczyny `original-worker-input` (rozmyte w21-scena0) nie ustalono; dodano tylko zapis kodu błędu.
* Zachowania Windows nie sprawdzono w kodzie AF ARM ani LumiaDeviceMFT, tylko w `Microsoft.CameraApp.WP.dll`. Limit czekania na CAF i zachowanie po 5 s pozostają nieustalone.
* `cafwait` razem z `fastshot` nie był testowany osobno.
* Analizatory nie używają Unicorna i nie rozstrzygają luk (§5).
* Diagpack nie zbiera części danych z briefu (§3).
* `wgraj.sh` nie został zaktualizowany o L2 i W13 (leży w innym katalogu); kolejność jest w `deploy/README.md`.
* Niezależnej recenzji zmian W13 nie było.

## 9. Ryzyka

* Nowy HAL, biblioteki demona aparatu, demon ARC i worker nie były uruchomione na telefonie. Po wgraniu najpierw zdjęcia bez opcji; w razie awarii `deploy/rollback.sh`.
* `cafwait=1` może wydłużyć czas do zdjęcia do 5 s, a sweep w trybie CAF nie był sprawdzony z AF Windows na sprzęcie.
* Przy `diagpack=1` rekordy AF są zapisywane pod blokadą mostka AF; wpływ na czas klatki niezmierzony.
* Jądro L2 jest w recenzji. Jeśli zmieni się HAL z L2, trzeba przebudować paczkę W13.
* Dane sesji zawierają zdjęcia i prostokąty twarzy; zostają lokalnie.

## 10. Co wymaga telefonu

Wgranie W9 → … → W13, sesja `phone/w13-sesja.sh` (w tym S10/S11 dla poprawki spustu), sprawdzenie AVC i plików w `/data/vendor/camera/diag/`, potem analiza offline.

## STAN ETAPU W13: nie w pełni zakończony (offline)
Zrobione: punkty 1-3 (diagpack w zakresie z §3), 4 i 6. Punkt 5 częściowo (bez Unicorna). Dlatego nie wpisuję „zakończony offline”.
