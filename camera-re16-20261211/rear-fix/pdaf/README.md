# PDAF tylnego aparatu: P0-1, P0-5, P0-6 (runda RE16, 12.12)

Praca offline (bez adb, flashowania i commitow). Dokonczenie przerwanej pracy Neona.
Pelny opis wynikow: `RAPORT.md`. Ten plik: co jest w katalogu i jak to uruchomic.

## Zawartosc

| Sciezka | Opis |
|---|---|
| `patches/0001-windows_af-pdaf-fixes.patch` | zmiany PDAF wzgledem stanu po lacie CAF (`tree-before` + `../af/patches/0001-windows_af-af-fixes.patch`); `patch -p1` z katalogu `.../camera/` (sciezki `a/windows_af/...`) |
| `neon-partial.diff` | stan zostawiony przez Neona (diff wzgledem tree-before, zawiera tez zmiany CAF) - tylko dokumentacja |
| `tests/run.sh` | komplet testow PDAF + regresja CAF; wymaga `gcc -m32` i `camera-re16-20261211/.pylib` (Unicorn) |
| `tests/test_pdaf_fixes.c` | prawdziwe siatki S6/S7/V0: semantyka komorek, y0, parser `pdafconf`, porownanie 3 strategii wyboru celu |
| `tests/test_pdaf_bridge.c` | 32-bit: `PDAF_DIVERT`/`PDAF_GRID_MISS`, `pdaforient=2`, sciezka non-RDI tylko dla WIDE |
| `tests/test_pdaf_nips_unicorn.py` | prawdziwy Windows `qccamcore8992.sys:0x4f1dd4` w Unicornie na prawdziwych siatkach |
| `tests/test_pdaf_clark_y0.py` | rejestry PD ROI z prawdziwego `libmmcamera_mot_imx230.so` vs `af_pd_window_y0()` |
| `test-pdaf.out`, `test-caf.out`, `build.log` | prawdziwe wyjscia testow PDAF, CAF i builda |

## Uruchomienie

```
bash camera-re16-20261211/rear-fix/pdaf/tests/run.sh      # PDAF (5 krokow, konczy sie "ALL RE16 PDAF HOST+UNICORN TESTS PASSED")
bash camera-re16-20261211/rear-fix/af/tests/run.sh        # CAF (dwa razy "ALL PASS")
```

## Wlasciwosci (wszystkie domyslnie wylaczone / stare zachowanie)

| Prop | Domyslnie | Efekt |
|---|---|---|
| `persist.camera.talkman.pdafconf` | brak (= 230, dokladnie zachowanie Windows) | `1` = prog komorki 120, tryb "konsensus"; `40..230` = wlasny prog (<230 wlacza konsensus) |
| `persist.camera.talkman.pdafgrid` | 0 | log pelnej siatki (`PDAF_GRID ... orient=N`) i diagnostyka `PDAF_GRID_MISS` |
| `pdaforient`, `pdafdccregs` | 0 | bez zmian; **nie wlaczac** (psuja PD na telefonie wg `phone/RAPORT-TESTOW.md`) |

Konsensus (`af_pd_aggregate_vectors`, `af_pdaf.h`): komorki z `conf >= pdafconf` i waznym oknem sa sprowadzane do JEDNEJ komorki
(mediana wazona pewnoscia), o ile jest ich >= 3 i >= 50 % lezy w +-60 jednostek defocus od mediany. Ta komorka dostaje pewnosc 230 i trafia do
nieruszonego silnika Windows (minimum po komorkach = mediana). Bez konsensusu silnik dostaje 0 komorek (jak przy conf < 230).

## Linie logu na telefonie

Wlaczenie: `setprop persist.camera.talkman.pdafconf 1`, restart aparatu, `pdaf=1 pdafrdi=1 nativemodes=1 nativepdaf=1 pdafmotor=1 afframe=1`.

- `PDAF_CONF minConf=120 stockThreshold=230 mode=consensus minCells=3 band=60 supportPct=50` (raz na sesje)
- `PDAF_DIVERT ... phased=N confident=0 confidentMin=M minConf=120` (`confident` = zawsze prog 230, `confidentMin` = prog z propa)
- `PDAF_SHADOW ... centerPhase=<reprezentant, zwykle != -512> cell86Phase=-512 centerCell=c/r centerConf=.. confident=.. confidentMin=.. minConf=120`
- `PDAF_NIPS ... confidenceCells=1 minDefocus=-xxx minDefocusTarget=... aggCells=a aggSupport=b aggMedian=m` (po konsensusie)
- `PDAF_AGG_REJECT ... reason=too-few-cells|no-consensus` (gdy brak konsensusu, max 16 + co 120.)
- `PDAF_GRID ... orient=N` oraz `PDAF_GRID_MISS frame=.. layout=.. rdi=.. orient=.. pdReports=.. size=WxH reason=layout-unsupported|no-rdi-divert|frame-unmatched`
