# RAPORT PDAF (P0-1, P0-5, P0-6) - dokonczenie pracy Neona

Data: 12.12.2026, offline. Baza porownania: `tree-before` + lata CAF (`../af/patches/0001-windows_af-af-fixes.patch`, nie ruszana, testy CAF dalej `ALL PASS`).
Dane: prawdziwe siatki z logow S6/S7/V0 (soczewka ruchoma po poprawce VAF, DCC12 layout=6), NVM wlasciciela, Clark `.so`, dekompilacja Windows.

## P0-1: PDAF nie steruje soczewka (centerPhase -512, confident=0)

### Przyczyna (po lancuchu siatka -> silnik)

Lancuch zweryfikowany ogniwo po ogniwie; skala, znak, Q-format, kalibracja i okno SA POPRAWNE. Brakuje tylko osiagalnosci progu 230 i tego, jak go obejsc.

| Ogniwo | Werdykt | Dowod |
|---|---|---|
| dekodowanie komorki (conf8, phase s10) | OK, zgodne z Windows 0x10032514 | w Windows kod -512 daje phase=0, u nas -512 + conf 0; w danych KAZDA komorka -512 ma conf==0 (95775/95775 S6, 34065 S7, 111003 V0), wiec brak roznicy |
| skala/Q-format (`>>13`, nachylenia NVM 8x6) | OK | nachylenie d(defocus)/d(DAC): S6 0,911; S7 0,836; V0 0,867 (idealnie 1,0) - `pd_slope` na tych samych siatkach |
| znak | OK | nachylenie dodatnie; zero zadnej ramki "w zla strone" dla komorek conf>=230 |
| offset/kalibracja | OK | cele z komorek conf>=230: mediana bledu +12 DAC (S6), IQR +-25; 99 % w +-80 DAC |
| okno/ROI | OK dla DCC12 (geometria natywna), niezalezne od y0 | `af_pd_native_geometry`; wartosci y0 nie dotycza tego trybu |
| nasycenie/clamp | NIE jest przyczyna -512 | faza ograniczona do +-480 (max |phase| = 480), tylko 1,5-1,6 % waznych komorek >= 470; -512 to kod sprzetowy "brak korelacji" z conf 0 |
| **centerPhase = -512** | **artefakt diagnostyki + tekstura sceny** | `PDAF_SHADOW` czytal wylacznie komorke (8,6). Komorka (8,6) jest wazna w 15 % klatek S6, 60 % S7 i **0 % V0** (scena: drewniane pudelko = gladka powierzchnia, PD sprzetowo oddaje -512). Zywe komorki leza gdzie indziej (S6: gorne rzedy, kolumny 9-12) |
| **confident = 0** | **prog 230 nieosiagalny na tych scenach** | pewnosc wazna komorek: p50=25-39, p90=101-190, p99=187-255. Klatki z jakakolwiek komorka >=230: S6 60 % klatek poza ostroscia, S7 4 %, V0 9 % (M1: max `peak` w logu 169 - nigdy >=230). Warianty rejestrow (V3 win, V4 dccregs, V5 noclark) NIE zmieniaja rozkladu pewnosci (validavg 38-40, p99 ~200), wiec to nie wina rejestrow |
| silnik po stronie Windows (0x493188 -> 0x4f1dd4 -> 0x4e5f48) | dziala | R15 (`PDAF_NIPS` z conf>=230): `state=1 action=2 resultTarget=783` przy `minDefocusTarget=778`; test Unicorn: ring target == physical - minDefocus w 6 zestawach (3 nagrania x prog 230/120) |

Pewnosc to prawdziwy wskaznik jakosci: blad celu pojedynczej komorki (S6, klatki >=100 DAC od ostrosci):
conf>=230: IQR [-3,+27], 99 % w +-80 DAC; 160-229: 86 %; 100-159: 77 %; 40-99: 70 %; <40: 44 % (ogony +-300).

### Czy samo obnizenie progu (pdafconf Neona) jest wlasciwa poprawka? NIE

Silnik Windows bierze **minimum** defocus po komorkach z conf>230. Po obnizeniu progu do 120 i "awansie" wszystkich komorek do 230 (wersja Neona)
minimum wybiera najbardziej ujemny outlier -> cel jest zawyzony i soczewka przestrzeli. Pomiar na siatkach (klatki >=100 DAC od ostrosci, DAC ruchomy 650..1400,
ostrosc sceny szacowana z komorek conf>=160: S6 1088, S7 990, V0 1037):

| strategia | S6 pokrycie / mediana bledu / `|err|<60` / zly kierunek | S7 | V0 |
|---|---|---|---|
| Windows 230, min (domyslne) | 59,6 % / +24 / 97 % / 0 | 4,0 % / +64 / 0 % / 0 | 8,9 % / +9 / 100 % / 0 |
| Neon: >=120 awans do 230 + min | 100 % / **+59** / 47 % / 0 | 68 % / +31 / 53 % / **37** | 99,8 % / **+77** / 22 % / 0 |
| **konsensus >=120 (wdrozone, opt-in)** | 92 % / **+8** / 90 % / 0 | 57 % / **-4** / 81 % / 0 | 91 % / **0** / 89 % / 0 |

Test Neona sprawdzal tylko znak korekty ("rightDir"), wiec tego nie wykryl.

### Poprawka

`af_pdaf.h`: `af_pd_aggregate_vectors()` + `af_pd_limit_vectors_conf()`. Domyslnie (brak propa) zachowanie jest **bit w bit** stare (minimum po conf>=230).
Z `persist.camera.talkman.pdafconf` < 230 komorki z conf >= prog (waznym oknem i celem w zakresie soczewki) sa sprowadzane do jednej komorki konsensusu
(mediana wazona pewnoscia; >=3 komorki i >=50 % w +-60 DAC od mediany), ktora dostaje pewnosc 230 i trafia do nieruszonego silnika Windows.
Bez konsensusu silnik dostaje 0 komorek (`PDAF_AGG_REJECT`). Diagnostyka: `PDAF_SHADOW` pokazuje reprezentatywna komorke (`af_pd_select_representative`, z Neona) obok `cell86Phase`.
`confident=` we wszystkich logach to teraz zawsze prog Windows 230 (porownywalnosc ze starymi logami), `confidentMin=` to prog z propa.

Domyslnie PDAF nadal kieruje soczewka tylko tam, gdzie conf>=230 (silnik Windows tak chce). Zeby sterowal na gladkich/slabych scenach: `setprop persist.camera.talkman.pdafconf 1`.
Nie wlaczam tego domyslnie, bo petla zamknieta nie byla testowana na telefonie.

## P0-5: y0=224 w starym ukladzie PDAF

**Werdykt: odrzucona zmiana domyslna Neona (AF_PD_CLARK_Y0 224 -> 88 dla LEGACY).** Stan koncowy = stan sprzed rundy, z nazwanymi stalymi.

Dowod (`tests/test_pdaf_clark_y0.py`, prawdziwy `libmmcamera_mot_imx230.so`, rejestry 0x3150..0x3157):

| tryb Clark | wyjscie | 0x3152/3 (y0) | crop 0x0346 | uklad w `af_pdaf.h` |
|---|---|---|---|---|
| 0, 1 | 5344x4016 pelna klatka | 88 | 0 | FULL, FULL_WIN_* -> 88 (juz tak bylo) |
| 2, 5 | 5344x3006 (16:9 WIDE) | 224 | 504 | WIDE -> 224 |
| 3, 6 | skalowane 0,875 (pitch 280) | 192 | 504 | tylko natywne uklady DCC |

- Neon mial racje, ze pelna klatka ma y0=88 i ze 504+224 = 728 = 88+2*320 (krata NVM 408+640r lezy na co drugiej granicy komorek) - ale to **juz bylo** w kodzie dla FULL/WIN.
- `AF_PD_LAYOUT_LEGACY` to sciezka non-RDI (statystyki ISP). `af_live_bridge.c` przyjmuje ja WYLACZNIE dla klatek WIDE (`pd_layout_ok`); test `test_pdaf_bridge.c` potwierdza: 5344x4016, 4992x3744, 2496x1872 non-RDI -> `reason=layout-unsupported`, 5344x3006/3008 -> dopuszczone. Dane LEGACY maja wiec origin WIDE = 224. Zmiana na 88 zepsulaby ten przypadek (przesuniecie o 136 px i 12 zamiast 8 waznych wierszy).
- Na telefonie (DCC12 slot 8 podglad, geometria natywna; zdjecie slot 0 = FULL) y0 w ogole nie wchodzi do podgladu DCC12, a dla zdjecia jest 88 od zawsze. Zadna prawdziwa siatka nie rozroznia 88 od 224, wiec nie ma testu "na siatkach", ktory uzasadnilby zmiane domyslna; prop nie jest potrzebny (nie ma trybu, w ktorym dane LEGACY maja origin 88).
- Znane, nieruszone: LEGACY nie dodaje cropu 504 do wspolrzednej Y komorki przy odczycie nachylen NVM (wplyw: kilka % nachylenia, tylko sciezka non-RDI, nieuzywana na telefonie).

## P0-6: pdaforient=2 "wylacza logowanie siatki PD"

**Przyczyna: nie pdaforient.** `PDAF_GRID` jest logowany w `inspect_pdaf` przed jakimkolwiek uzyciem orientacji; `pdaforient=2` wplywa tylko na dekodowanie wektorow (po zalogowaniu siatki).
- S1-orient2 (ten sam `pdaforient=2`): **696** linii `PDAF_GRID`, `PDAF_ORIENT worker=sw_decode_flip180_negate`.
- V1-orient2: 0 siatek, ale tez **0 `PDAF_DIVERT`** i 0 wywolan `imx230_parse_PDAF_stats` (V0: 1103) - klatki meta PD w ogole nie dotarly do demona kamery (to przed kodem AF). Jedyna roznica propsow V0->V1 to `pdaforient`, a kod sensora dla `orient=2` tylko loguje.
  Wniosek: w tym przebiegu strumien PD nie wystartowal (nie odtworzony w S1); nie da sie rozstrzygnac offline, czy to wyscig przy starcie, czy co innego.
- Naprawa/diagnostyka (z Neona, przyjeta): `PDAF_GRID` dostaje `orient=N`; `PDAF_GRID_MISS frame layout rdi orient pdReports size reason=layout-unsupported|no-rdi-divert|frame-unmatched` (przy `pdafgrid=1`, 1. brak + co 60.) zamiast ciszy. `grids_from_log.py` dalej czyta nowa linie (test).
  Dla V1 log da `reason=no-rdi-divert pdReports=0` (testowane w `test_pdaf_bridge.c`).

## Co z pracy Neona

| Element | Decyzja |
|---|---|
| `af_pd_select_representative`, `cell86Phase/centerCell/centerConf` w `PDAF_SHADOW` | przyjete (naprawia mylacy centerPhase) |
| `PDAF_GRID orient=`, `PDAF_GRID_MISS`, `pd_grid_misses`, `af_measure_pd_reports` | przyjete bez zmian |
| prop `pdafconf` + parser + `PDAF_DIVERT/PDAF_CONF minConf` | przyjete, **semantyka zmieniona**: awans+min -> konsensus; `confident=` zawsze 230, nowe `confidentMin=` |
| `AF_PD_CLARK_Y0 = 88`, `af_pd_window_y0` (LEGACY=88) | **odrzucone** (patrz P0-5), zachowane nazwane stale `AF_PD_FULL_Y0=88` / `AF_PD_WIDE_Y0=224` |
| testy: asercja `rightDir`, `assert(oof_optin_conf > oof_stock_conf)`, `LEGACY y0=88` | zastapione testami dokladnosci, y0 z prawdziwych rejestrow i Unicorn na wielu klatkach |

## Zmienione pliki

`android-19/device/msft/talkman/camera/windows_af/`: `af_pdaf.h`, `af_pdaf_wire.h` (Neon, bez zmian), `af_measure_event.h`, `af_live_bridge.c` (Neon, bez zmian), `original_af_worker.c`.
Testy: `tests/run.sh`, `tests/test_pdaf_fixes.c`, `tests/test_pdaf_bridge.c`, `tests/test_pdaf_nips_unicorn.py`, `tests/test_pdaf_clark_y0.py` (nowy).
Lata: `patches/0001-windows_af-pdaf-fixes.patch` (wzgledem tree-before + lata CAF; sprawdzona `patch --dry-run`).
Nie ruszano: `windows_aec/`, `QCamera2/HAL3/`, lata CAF.

## Wyniki testow (prawdziwe wyjscia: `test-pdaf.out`, `test-caf.out`)

- `bash tests/run.sh`: kod wyjscia 0, `ALL C PDAF TESTS PASSED`, `ALL BRIDGE PDAF TESTS PASSED`, `ALL UNICORN REAL-GRID PDAF TESTS PASSED`, `PASS [P0-5] af_pdaf.h window origins == Clark PD ROI registers`, regresja `ALL PASS` x2 (CAF) + `PASS [P1] [P2] [P3]` + `ALL RE16 PDAF HOST+UNICORN TESTS PASSED`.
- `bash ../af/tests/run.sh` (CAF): kod 0, `ALL PASS` x2.
- Unicorn: Windows 0x4f1dd4 vs model hosta - ring target == physical - minDefocus na 63/98 (S6), 3/34 (S7), 9/98 (V0) klatkach dla progu 230/120.

## Build (prawdziwe wyjscie: `build.log`)

`m -j12 libtalkman_windows_af talkman-stock-afd libtalkman_sensor_ack camera.msm8992 talkman-stock-awbd` -> `build completed successfully (3 seconds)`, `BUILD_EXIT=0`.
Przebudowane: `libtalkman_windows_af.so`, `talkman-stock-afd`. `libtalkman_sensor_ack.so`, `camera.msm8992.so`, `talkman-stock-awbd` byly aktualne (ninja nie zglosil pracy; zadne zrodlo nie jest nowsze od artefaktu: sensor_ack 10:44, camera.msm8992 i awbd 14:05), zmiany Codexa sa w nich zbudowane.

## Co sprawdzic na telefonie

Domyslnie nic sie nie zmienia poza dodatkowymi polami logu. Test opt-in: `setprop persist.camera.talkman.pdafconf 1` + restart aparatu, scena z tekstura i ruch soczewki poza ostroscia
(spodziewane: `PDAF_CONF minConf=120 ... mode=consensus`, `PDAF_SHADOW ... centerPhase=<nie -512> ... confidentMin>0`, `PDAF_NIPS ... confidenceCells=1 aggCells>=3 aggSupport>=2 state=1 action=2 resultTarget~ostrosc`, rzadkie `PDAF_AGG_REJECT`). Przy `pdafgrid=1` rowniez `PDAF_GRID ... orient=` i przy braku siatki `PDAF_GRID_MISS`.

## Ryzyka

1. Konsensus zwalidowany tylko offline na 3 statycznych sweepach jednej klasy sceny (drewniane pudelko, niebieska sciana). Blad w ogniskowej tuz przy ostrosci do 16-31 DAC (V0 max 31): silnik moze odsunac soczewke o tyle, zakladamy, ze kontrastowy AF doprecyzuje (niezweryfikowane).
2. Petla zamknieta PD->soczewka nie byla uruchamiana: stany/`controls` w CAF (spec 1.3: skok PD w stanie 0x13 wymaga `controls&2`) bez zmian i niezweryfikowane; R15 pokazuje, ze silnik reaguje na cel PD, gdy conf>=230.
3. Nie wiadomo, czemu pewnosc sprzetowa na tym egzemplarzu jest nizsza niz zaklada prog 230 (rejestry PD ja nie zmieniaja). Mozliwe: tryb 2x2 binned DCC12, scena, wewnetrzne progi sensora.
4. V1-orient2: brak strumienia PD nie wyjasniony; V2/V4 (`pdaforient=1`, `pdafdccregs=1`) maja nachylenie -0,05, choc worker dla tych propow nic nie zmienia, a w logach nie ma linii `PDAF_ORIENT mode=hw`/`PDAF_REG` z biblioteki sensora - werdykt "psuja PD" moze byc zmieszany z inna przyczyna (np. nieruchoma soczewka w tych przebiegach). Nie wlaczone domyslnie, zgodnie z poleceniem.
5. Drzewo jest edytowane rownolegle przez innych agentow (front, Codex P1); build odzwierciedla stan z 14:43.
