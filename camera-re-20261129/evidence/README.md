# Dowody i granice ich użycia

Wyniki odnoszą się do lokalnych źródeł RM-1104. Katalog sesji Windows znajduje się pod `projekt/outputs/windows-ref-session/`, a źródła work pod `projekt/work/`. Offset plikowy jest liczony od początku pliku. VA dla Windows obejmuje bazę obrazu PE, a adres ELF podawany w wierszu funkcji odsyła do oryginalnej biblioteki.

## R01 i tor obrazu

| Twierdzenie | Źródło i kotwica |
|---|---|
| DCC i powiązanie gamma z rzeczywistym podblokiem | `local-resources/extracted/windows-camera-dsp/dcc/{0AEACA05,0A214000}.dcc`, katalog od `0x38`. Rear `0006/0x0F` od `0x2EA92`, wektory od `0x2EDA9`. Front od `0xBD06`, wektory od `0xC013`. `r01/replay.json → windows_runtime`; `r01/curves.json → dcc, dcc_serializer`. |
| Kształt gamma AG/DG i kontrastu | `windows-rear-camera-20261030/parser-port/complete-parameters-0006.json:23651` (`iAGGamma`), :23681 (`iDGGamma`), :24171 (`iYBoostDarkSatTable`). `0x46370C` serializuje obiekt parsera `+0x510`. Odpowiedniki FE9B zapisano osobno. |
| FE9C to profil DNG/ARC, FE9D daje progi planu | Tylny `0AEACA05.dcc` `0x19C5 / 0x29692`. `camera-parity-20261113/gamma/CONTINUATION.md:311` i `full-plan/r14-auto-hdr-re-20261123/README.md:18–38`. `parameters-fe9c.json` ma wyłącznie status próbnego parsera i pustą listę komponentów. Szczegółowe profile FE9C nie są wyeksportowane przez nowy parser. |
| Windows gamma statyczna | `local-resources/extracted/windows-camera-dsp/qccam{frontsensor_secondary,rearsensor_primary}SMIApp8992.sys` od `0x502F8`. `qccamcore8992.sys`: `0x52C308`/plik `0x12B708`, `0x52C4E0`/plik `0x12B8E0`. `gamma/stock-gamma-original-oracle.json` podaje dla każdego wejścia skrót wzorca. |
| Windows gamma temporalna i DMI | `qccamcore8992.sys`: adapter `0x48BBA8` (plik `0x8AFA8`), WB16 `0x48F41C` (plik `0x8E81C`), VFE `0x4810F0` (plik `0x804F0`). `gamma/temporal-gamma-original-oracle.json`. `gamma/native-gamma-hardware-format-verification.json` identyfikuje `0x52C77C` i Android `0x23E4`, wynik wcześniejszych prób bez kolejkowania do sprzętu. |
| Biblioteki Androida | `android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_isp_gamma44.so` `0x2818`, `0x2CF4`, dane z ELF profilu od `0x3004`. Dziewięć profili i skróty w `r01/curves.json → android_chromatix`. Ścieżka na urządzeniu jest ustalana przez `proprietary/etc/camera/mot_imx230_chromatix.xml:16–103` i Ducati `ducati_lib.c:294–299` dla przodu. |
| LTM Windows i różnica lokalnego portu | `qccamcore8992.sys` `0x526014`/plik `0x125414`, `0x5265C0`/ `0x1259C0`, `0x5267F0`/ `0x125BF0`. Poszczególne dane LUT i offsety plikowe w `r01/curves.json → ltm_luts`. SHA-256 w `binary-hashes.txt`. |
| Krzywe zdjęcia i klatki 3A | `makernotes.json` zawiera źródłowe JPEG, sumy i offset EXIF 0x927C. Po dekompresji szuka top-level `AWB.Results/*` dla ARC JPEG oraz `DNG/MakerNote::AWB.Results/*` dla 3A klatki. `r01/curves.json → captured_tone` zawiera eksport 128 par. |
| Strojenie NR, wyostrzanie, gain i bracketing | `outputs/windows-ref-session/analysis/R08-R02-wzmocnienie-nr.md:5–45` i `R02-nr-parametry-iso.txt`. Serie `by-test/R08_*`, `R01_*`, `R19_*`. `camera-parity-20261113/full-plan/r14-auto-hdr-re-20261123/README.md:13–38` i `selector-probe.json` dla progu planu. |
| LSC i scena barw | `camera-lsc-20261105/front_lsc_oracle.py:13–35` oraz `lsc_oracle.py` i `frame_oracle.py` dla tyłu. Zmierzony zakres aplikacji i metadanych w `camera-parity-20261113/parity-ledger.json` według R10/R12/R19. Optyczne odniesienie `outputs/windows-ref-session/analysis/s1-colorchecker.json`. |
| AVC w zapisanym materiale | `video.json` i `video.log`. `sync[].offset` to położenie pakietu w pliku, `gop` to różnica numerów kolejnych pakietów flagowanych przez demukser jako sync. To obserwacja archiwalnych prób, bez wniosku o domyślnych parametrach dowolnego trybu. |

## Interfejs

- Każdy wpis `xaml-nodes.json` wskazuje plik w `camera-parity-20261113/full-plan/ui-windows-20261122/xaml/`. Ścieżka zawiera indeks elementu w rodzicu i zachowane Name, Key albo connection ID. `ms` przelicza tylko czasy jawnie zapisane. `null` oznacza brak bezpośrednio przeliczalnego okresu.
- `ui-pixels.json` zawiera nazwy, SHA-256, rozmiary i RGB w punktach PNG z `outputs/windows-ref-session/screens/`. W układzie panoramy próbki x=276–283 przy y=1200 wyznaczają prawą krawędź białej ramki. Próbki y=1027/1028 i 1531/1532 wyznaczają granice pionowe.
- Szczegółowe prostokąty, odległości i typografia wcześniejszej sesji są w `full-plan/ui-fullres*-20261124/README.md` i `ui-pro-fullres-20261124`. Pliki `screens-spec-additions.md` i `gap-list.md` wskazują też wiersze źródeł Androida. Istniejący dziennik `progress.md:516–546,609–654` rozróżnia renderer, pomiary Windows i pozostały test Androida.

## Sprawdzenia tej sesji

- `python-tests.log` · dekoder DCC, błędne rekordy, downsampling, selektor, konwersja i packer.
- `java-offline.log` · kompilacja wszystkich plików Java z kopii i JUnit oraz test ostrości. Zależy od lokalnych klas zasobów wydania 9648, zasoby patcha pozostały takie same.
- `gradle-offline.log` · próba `:app:assembleRelease --offline` nie rozpoczęła kompilacji, system blokad Gradle nie znalazł lokalnego wildcard IP.
- `patch-check.log` · Próba bez zapisu i zastosowanie na roboczej kopii czterech plików oryginału. Wyniki są bajtowo zgodne z kopią źródeł.
