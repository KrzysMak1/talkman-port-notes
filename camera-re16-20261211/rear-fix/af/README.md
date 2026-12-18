# RE16 rear-fix / AF (windows_af) - poprawki autofokusu

Zmienione tylko pliki w `camera/windows_af/` (`af_live_bridge.c`, `original_af_worker.c`, nowy `af_flat_guard.h`).
Łatka: `patches/0001-windows_af-af-fixes.patch` (`patch -p1` w katalogu zawierającym `windows_af/`, wzorzec: `../tree-before`).
Testy offline: `tests/run.sh` (host, gcc -m32). Build: `libtalkman_windows_af`, `talkman-stock-afd` (logi `build1.log`, `build2.log`).

## Werdykty

| Błąd | Przyczyna | Poprawka | Prop |
|---|---|---|---|
| B2a CAF po zdjęciu kończy `RESTORE_NATIVE ...timeout`, soczewka 901 | CAF startuje, gdy sensor jest jeszcze w slocie 0 (4992x3744, `native_modes=0`). Późniejsza zmiana odczytu na 2496x1872 (`type==3`) była obsługiwana tylko gdy `s->native_modes`, więc geometria/backup sesji zostają nieaktualne, BF nie pasuje, po 90 klatkach restore ze starym backupem, a faza 2 nigdy się nie kończy | restore przy zmianie odczytu dla każdej posiadanej sesji (log `NATIVE_AF_READOUT ... nativeModes=` + `RESTORE_NATIVE reason=sensor-readout-change`) | domyślnie włączone, wyłącznik `persist.camera.talkman.afreadout=0` |
| B3 po video->foto brak restartu CAF | faza 2 (czekanie na BF z odtworzoną konfiguracją) nie miała limitu: gdy BF nie odpowie, sesja wisi, `begin()` nigdy nie wywołane. Brak bezpośredniego logu z video->foto; mechanizm udowodniony w B2a, ta sama pułapka | watchdog 120 klatek: `RESTORE_WAIT_TIMEOUT`, faza 0, CAF startuje normalnym `begin()` po `caf_hold` | domyślnie włączone, wyłącznik `persist.camera.talkman.afrestorewait=0` |
| B2b tap po zdjęciu: `type=9 value=2 mode=3` | `type=9` to zmiana trybu AF (value=nowy tryb; 3=CONTINUOUS_PICTURE, 2=AUTO). Restore przy 3->2 jest normalnym przebiegiem taps (jak w T4). Prawdziwa awaria to ciche odrzucenie w `begin()` przy `type=6`: ROI tapnięcia w układzie RAW (afroimap=0) poza CAMIF -> `roi_ok=0` | powód odrzucenia logowany (`ORIGINAL_AF_BEGIN_REFUSED reason=...`); opcjonalny fallback na domyślne okno środkowe (`ORIGINAL_AF_ROI_FALLBACK`). Zalecane `afroimap=1` | `persist.camera.talkman.afroifallback=1` (domyślnie wył.); logowanie zawsze |
| B1 CAF kończy ~903 | Windows liczy zmiany FV w procentach z progami 0.5%/2% i wspiera się PDAF-em. Przy silnie rozmytej, płaskiej scenie krok +-18 DAC rozstrzyga szum, silnik odwraca kierunek i zgłasza stan 4 na przypadkowym maksimum (~902). PDAF u nas nie steruje | guard: gdy silnik zgłosi stan 4 po płaskim FV w wąskim zakresie, jeden gruby sweep (infinity..macro, krok 40), parabola, powrót, reset silnika; sweep bez wyraźnego maksimum (kontrast < 10%, maksimum na brzegu) wraca do pozycji wyjściowej i blokuje się do zmiany poziomu FV o 30% | `persist.camera.talkman.cafsweep=1` (domyślnie wył.), strojenie `cafsweepflat` (20), `cafsweepprom` (10), `cafsweepstep` (40) |
| B6 | wynika z B1/B3, osobnej zmiany brak | | |

Ograniczenie: harness Unicorn w trybie CAF (mode 1) nie reaguje na FV (dither niezależny od FV), więc B1 nie dał się odtworzyć offline;
progi guarda są ustawione z logów i nieskalibrowane na urządzeniu.

## Oczekiwane linie logu (tag TalkmanWindowsAF)
- B2a: `NATIVE_AF_READOUT from=4992x3744 to=2496x1872 mode=3 nativeModes=0`, potem `RESTORE_NATIVE ... reason=sensor-readout-change`, po ok. 2 s `ORIGINAL_AF_BEGIN`.
- B3: ewentualnie `RESTORE_WAIT_TIMEOUT frame=.. waited=121`.
- B2b: `ORIGINAL_AF_BEGIN_REFUSED mode=single reason=roi-outside-sensor ...`; z fallbackiem `ORIGINAL_AF_ROI_FALLBACK`, `ORIGINAL_AF_BEGIN mode=single`.
- B1: `CAF_SWEEP_ARMED range=901..1190`, `CAF_SWEEP frame=.. start origin=.. spread=..`, `point pos=.. fv=..`, `done accept=1 peak=~1100`, `released target=..`.

## Rewizja po recenzji (zmiany względem pierwszej wersji)
1. `afreadout` bez native_modes restore'uje tylko sesję CAF (faza 1/3); zablokowana single po tapnięciu (faza 3) nie przechodzi w fazę 2, więc nie publikuje "AF failed" przy zdjęciu.
2. Po `RESTORE_WAIT_TIMEOUT` zapamiętywany jest nieaktualny config donora (`cfg_stale`); `begin()` odmawia (`config-stale`), dopóki donor go nie przebuduje (zdarzenie type 3 / inna zawartość 0x3c18). Dwa kolejne timeouty = `CAF_DISABLED_AFTER_TIMEOUTS` (jeden log), Windows CAF wyłączony do nowej sesji (type 2); begin odmawia `caf-disabled-after-timeouts`.
3. Zmiana odczytu w fazie 2 odświeża backup i zeruje `restore_wait` (ponowny restore z nową konfiguracją).
4. Fallback ROI: tylko dla powodów `roi-*` (`roi-invalid-request` = zły kind/count, `roi-outside-sensor` = poza CAMIF; `extended-roi-disabled`, `not-owned`, `mode` bez fallbacku); po nieudanym drugim `begin()` przywracane są `roi_ok/roi_active/roi_fallback`.
5. Worker: błąd `reset_af()` po sweepie wyłącza guard i zwraca błąd 4 (bridge robi restore), silnik nie jest wołany na wyzerowanym adapterze.
6. Plan sweepu zawsze kończy się na `hi` (minimalny krok liczony z AFG_MAX_STEPS, ostatni punkt = hi); prop `cafsweepstep` min 25.
7. Guard widzi stan 4 zgłoszony na klatce `busy` (bridge wstrzymuje go jako `pending_terminal` i odtwarza bez pytania silnika): `afg_busy()` zapamiętuje go, wyzwalacz działa na najbliższej ustabilizowanej klatce (stan 4 lub 6).
Drobne: `afrestorewait` czytany raz w `restore()` (przy `0` licznik nie rośnie); `NATIVE_AF_READOUT` tylko przy `windowsaf=1`; odmowy `begin()` dla tapnięć logowane za każdym razem (CAF raz na powód).
