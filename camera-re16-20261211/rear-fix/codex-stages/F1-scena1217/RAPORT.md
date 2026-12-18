# F1 — scena 17.12.2026

Praca offline na drzewie po E8b. Materiał z telefonu pochodzi z wieczornej sceny w świetle żarowym przy lampie OFF. Kopie źródeł sprzed zmian są w `orig/`.

## P1 — offsety CC40

**Przyczyna: tak, dla zer w zapisie RE16 i braku logu diagnostycznego.** W A w. 788, C w. 1129 i FA w. 1106 `ccApp=0` oznacza podmianę znalezionego węzła CC40 (0x5d0, 0x34 B). We wszystkich trzech seriach `off=000/000/000` (9/31/13 wpisów A/C/FA), a `props.txt:164` ma `re16.quietpreview=1`. Ten prop wycina skan `WIN_SRGB_IOCTL` w `talkman_isp_ioctl` także przy `winsrgb=1`. Brak logu nie świadczy o braku węzła, innym fd ani innej ścieżce ioctl. E5 uznaje same zera za prawidłowe 11-bitowe offsety i zapamiętuje je globalnie. Następna lista z samym WB może więc dostać zera z cache. Wejściowych słów CC40 z 17.12 nie zapisano. Wpisy RE16 pokazują wynik po podmianie. Stary parser czytał od początku bufora nawet przy niezerowym `data_offset`; zapis z 17.12 nie pozwala ustalić jego wartości.

**Poprawka.** Odczyt uwzględnia i sprawdza `data_offset`. Port zachowuje znane słowa 9..11 z Clarka (np. 0x7bf z R00 13.12). Zerowy blok unieważnia cache i pozostawia parę WB/CC nietkniętą. Cache ma spójny odczyt/zapis i jest ograniczony do tego samego fd, sensora i sesji. Brak znanej kompensacji pomija podmianę. Prop istniejący `persist.vendor.camera.talkman.re16.srgb` (domyślnie 0), bez nowego propa.

**NIE 1:1 z Windows.** `qccamcore:0x46e674` bierze offsety z `CCM+0x10/+0x14/+0x18`, a `0x5234fc` neguje je i zapisuje w GBR. Źródłem wartości w tej poprawce jest Clark. Interpretacja trzech zer jako braku potwierdzonego pedestału jest konserwatywną polityką portu.

**Test hosta.** Rekonstrukcja kształtu wpisu A w. 788 (CC obecne, brak WB, zerowy triplet) i następna lista WB-only. Pierwsze uruchomienie `rc=139` z powodu odmowy `process_vm_readv` dla własnego procesu (EPERM) w piaskownicy. Test hosta z lokalnym odpowiednikiem odczytu przez `/proc/self/mem` przed zmianą `rc=1` (dwie asercje), po zmianie `rc=0`. Logi `logs/p1-*.log`. Moduł `vendor/lib/libtalkman_windows_gamma.so`; wynik buildu poniżej.

**Telefon.** Powtórzyć A/C z lampą OFF i zrobić A/B `re16.srgb=0/1` przy `re16.quietpreview=0`, `persist.camera.talkman.winsrgb=1`. Zabrać logcat od startu i zrzut podglądu z kartką i ciemnym polem. Przy znanej korekcji oczekiwane `RE16_SRGB_IOCTL … off=…` z zachowanym tripletem. Bez niej `RE16_SRGB_OFFSETS_SKIP … native=zero/missing/invalid`. Bazowa seria ze sRGB=0 pokaże wejściowy `WIN_SRGB_IOCTL … offset=5d0` i pozwoli sprawdzić, czy Clark w tej konfiguracji rzeczywiście zleca zerowe offsety.

## P2 — turkusowy podgląd tylnego aparatu

**Przyczyna: tak.** A w. 1023 ma `nativeMode=0 windowsMode=5 CCT=2003 gainsQ8=256/315/1047`. C w. 1283 i 1314 ma `windowsMode=0 CCT=2820 gainsQ8=328/256/669`. Przy włączonym propie E3 bridge wymuszał laboratoryjny preset na AUTO. ARC analizuje still osobno, co jest spójne z brakiem różnic A/C w zdjęciu. `qccamcore:0x4977b8` rozpoznaje 0 i 5 jako rozłączne wejścia; wywołanie `0x4b9570` dostaje tryb adaptera z pola +0x7c i podaje go jako parametr trybu do `0x4b99d8`. Archiwalny replay tego samego BG/BHIST w `camera-wb-presets-20261107/original-WB-native-vs-Windows.json` pokazuje dla trybu 5 końcowy wynik 1996 K na tyle i 2162 K na przodzie. To preset bardzo ciepłego światła (w poprzedniej analizie „candle”). Dokładna nazwa i wiązanie z pozycją UI Windows wymagają dodatkowego dowodu z wywołującego. Log z 17.12 nie zawiera binarnych BG/BHIST dla cytowanych klatek.

**Poprawka.** Usunięcie remapowania AUTO→5 z `windows_awb_bridge.c`. Błąd mapowania, więc korekta działa również z utrwalonym `persist.vendor.camera.talkman.re16.awbmode5=1`. Prop jest wycofany. Samodzielny solver pozostaje pod dotychczasową kontrolą. Jawne nastawy i tryb Kelvin zachowują mapowanie. Zgodne z gałęzią AUTO Windows (0); mapowanie pozycji UI na preset 5 pozostaje nieustalone.

**Test hosta.** Wykrycie starego wymuszenia przed zmianą `rc=1` (`logs/p2-red.log`), replay i build odnotowane poniżej. Moduł `vendor/lib/libtalkman_windows_awb.so`.

**Telefon.** Tył, lampa OFF, aplikacja AUTO WB, ta sama kartka i żarówka. Powtórzyć podgląd z dwiema wartościami starego `awbmode5`. Oczekiwane `ORIGINAL_AWB_APPLIED … nativeMode=0 windowsMode=0` w obu przebiegach, CCT zbliżony do C przy tym samym świetle. Zebrać log, PNG podglądu i still ARC.

## P3 — zielono-turkusowy JPEG z przodu

**Przyczyna: nie, dokładny etap pozostaje niepotwierdzony.** Zafarbowany JPEG pochodzi z Analyzera (FA w. 7353, 7360, 7729, 7733, 7775). Do pakietu pasuje drugi JPEG FA (`IMG_20261217_185646.jpg`) i Kurre z timestampem 1133526440334. W. 1088/1106 opisują oddzielny, wcześniejszy podgląd ISP. P1 dotyczy rejestru CC40 podglądu, a ARC przetwarza Bayer niezależnie. Sensor to Ducati SMIA 0x2140, die 0x03bb według odczytów i DCC w `camera-re5-20261130/sections/front.md`. `ov5693` nazywa biblioteki dawcy CPP. RAW ma `BayerOrder=1`; ten kod oznacza GRBG w oryginalnym Icaros `0x10183322–0x10183340`. DNG ma CFA 1/0/2/1, też GRBG.

**Pomiary i porównanie.** `tests/front-color-replay.py` odczytuje Kurre na oryginalnym Icaros w Unicorn (`0x100bc748`, gettery typów i serializacja stasha), a następnie modeluje piksele na medianach ROI. HAL dla tego znacznika ma BlackLevel 66/66/66/66. W Kurre Icaros zapisuje `Ped.*=64` przy `Ped.BitDepth=12` oraz `Arc.RawDecode.OutputBpp=12`. Próba czysto liniowego modelu z 64/4 jako poziomem wejściowym daje wyraźnie jaśniejsze ciemne pole niż JPEG. Samo to porównanie pól z różnych domen nie ustala pedestału efektywnego po pełnej ścieżce renderu. Białe pola mają użyteczny sygnał R nad czernią i 0% próbek poniżej BlackLevel. Icaros na stillu dał 2742 K, WB Q8 256/321/702, frontową CCM, gammę 45, siatkę 33×25 i osobny ColorCube. To wartości z odczytu dla jednego zdjęcia. Brak dowodu zamiany B/R, użycia tylnego profilu, awarii formatu Bayera albo braku czerni z P1. B 2,742× zbliża surowy B do G po odjęciu czerni.

| Pole w JPEG FA, ROI w pikselach | RAW Gr/R/B/Gb | RGB nad czernią | WB | CCM | Gamma z LUT | Gamma z LSC | Model cube z LSC | JPEG |
|---|---|---|---|---|---|---|---|---|
| Kartka dół, 1554/1594–1684/1652 | 214/236/136/223 | 170/152,5/70 | 170/191/192 | 152/201/195 | 108/123/121 | 150/150/146 | 169/193/151 | 110/118/95 |
| Kartka prawa, 2150/1398–2254/1476 | 230/240/146,5/236 | 174/167/80,5 | 174/209/221 | 141/226/236 | 104/130/132 | 170/173/175 | 201/220/168 | 88/119/98 |
| Jasna ściana prawa, 2202/272–2358/388 | 330/326/195/343 | 260/270,5/129 | 260/339/354 | 190/377/376 | 120/164/164 | 204/210/215 | 246/255/199 | 118/177/147 |

W kolumnach WB i CCM pominięto LSC. W wariancie z LSC użyto najbliższego węzła osobno dla czterech faz przed WB. Kolumna cube przybliża próbkowanie zapisanej tablicy po gammie, zgodnie ze ścieżką shadera, i nie jest dalszym etapem iloczynu CCM. JPEG ma dużo niższy R/G niż model z siatką. Zaobserwowana różnica zawęża poszukiwanie do zgodności zastosowania siatki i dalszego renderu (m.in. przeliczenia na YUV, kontrast, chroma). Brak zrzutów pośrednich z GPU uniemożliwia przypisanie efektu konkretnemu shaderowi.

Próba pełnej ścieżki A (`tests/front-icaros-full.py`, `rc=1`) zatrzymała się przed podaniem RAW na `Icaros:0x100b7c98 → d3d11.dll!D3D11CreateDevice` (LR 0x100de29b). Host odtwarza oryginalny odczyt Kurre i mapowanie Bayer, a wartości pikseli po etapach oblicza modelem. Nie ma referencyjnego renderu Windows na tym samym pakiecie.

**Poprawka próbna.** `persist.vendor.camera.talkman.re16.frontcolor=1` (domyślnie 0) wybiera w `talkman-icarosd` istniejący worker bezpośredni dla pojedynczego niezoomowanego Analyzera przodu i przekazuje jawne ustawienia Windows still: `Awb.Enable=1`, `Lsca.Enable=1`, `GlobalContrastMode=0` (odczyty `0x10102f42–0x10102f70` i `0x10103b76`). Ustawienia AWB i LSCA nie występują jawnie w zrzucie FA. Ta zmiana umożliwia kontrolowany pomiar różnicy konfiguracji. Nie stroi ręcznie macierzy, gainów ani RAW na podstawie pojedynczego zdjęcia. **NIE 1:1 z Windows dla pełnego toru i wyniku**. Okno próby nie obejmuje wizjera, bracketów ani ścieżki Default. Worker `vendor/bin/talkman-icaros-direct-analyzer` jest zależnością z E8b, w tym etapie bez zmian. Zmieniony moduł to `vendor/bin/talkman-icarosd`.

**Test.** Test hosta rozdzielenia propa przodu i tyłu `rc=0`, pomiary w logu F1. Próba renderu na oryginalnym Icaros w Unicorn `rc=1`, jak opisano wyżej.

**Telefon.** Powtórzyć FA i FB z lampą OFF w scenie B z instrukcji `SCENA-TESTOWA.md`. Ustawić tę samą ekspozycję, tę samą kartkę w środku i przy prawej krawędzi oraz czarne pole. Porównać `frontcolor=0/1` w oddzielnych uruchomieniach usługi, przy `arcdiag=1` i `arcdump=1`. Oczekiwane w B `RE16_FRONT_COLOR camera=1 analyzer=windows-3a`, dalej `ARC_REQUEST … camera=1 pipe=Analyzer … status=0`, `RE16_ARC_META` z pasującym timestampem, `ARC_APPLIED`. Zabrać nieprzeskalowany JPEG, PNG wizjera, pakiet, Kurre, DNG, ring DNG, logcat oraz propy z obu prób. Zmierzyć R/G i B/G na tych samych fizycznych polach. Jeśli odcień zostanie, potrzebny jest jeszcze zrzut NV12 przed zapisem JPEG i ślad wartości liniowych oraz realnej siatki przy wejściu do GPU, z odniesieniem do stilla Windows.

## Dowody uzupełniające

- P1. Rozszerzenie testu sprawdza też, że fd innego strumienia nie odziedziczy offsetu i że blok z `data_offset=4` zachowuje poprawną kompensację. Dokładna zawartość natywnego bufora CC40 z 17.12 pozostaje do zapisania przy `quietpreview=0`.
- P2. Icaros `0x10103b24` podaje jawne `Settings.AwbMode` do `CNips3AAPI::SetAWBMode`. Tryb 5 jest osobnym wejściem tego sterowania. Archiwalny replay porównawczy na tych samych statystykach dla pary 0/5 daje 5594–6117 K dla AUTO i 1996 K dla 5. W tej serii replay pole gainów zostało na 383/256/493, więc o różnicy gainów w tej scenie świadczą logi urządzenia A/C, a nie ten replay. Asercja wymuszająca różne gainy była zbyt mocna (`p2-extra-assertion.log`, rc=1). Właściwe asercje porównują wejściowy hash BG i rozdzielenie wyników CCT.

## Build i moduły

Build według COMMON z `m -j12 libtalkman_windows_gamma libtalkman_windows_awb talkman-icarosd` zakończył się `rc=1` przed kompilacją. Soong dostał `setsockopt: operation not permitted` dla `out/.path_interposer_log`. Następnie bezpośrednia kompilacja Ninja z istniejącego grafu Kati/Soong `out/combined-lineage_talkman.ninja` w tym samym kontenerze Ubuntu zakończyła się `rc=0`. Kompilacje Ninja P1, P2 i łączne mają osobne logi. Sprawdziłem typy ELF32 ARM oraz sumy z plików zainstalowanych w `android-19/out/target/product/talkman/`.

| Punkt | Moduł i ścieżka w produkcie | SHA-256, 16 znaków |
|---|---|---|
| P1 | `vendor/lib/libtalkman_windows_gamma.so` | `cc13e6311393d5857` |
| P2 | `vendor/lib/libtalkman_windows_awb.so` | `0eb0509a485b2300` |
| P3 | `vendor/bin/talkman-icarosd` | `2b178b8abee6f69e` |

## Regresje

| Test | Rzeczywisty kod wyjścia i uwagi |
|---|---|
| `codex-p2/run-checks.sh` | `rc=0` |
| `neon-p3/run-checks.sh` | `rc=0` |
| `front-colour-start/run-checks.sh` | `rc=0` |
| `E5-la40-color/run-checks.sh` | `rc=1` bez adaptacji hosta. Z odpowiednikiem odczytu przez `/proc/self/mem` linkowanym wyłącznie do dwóch binarek testowych sRGB/LA40 `rc=0` (DNG także z sanitizerami, oba replaye Unicorn włączone). Globalny preload został odrzucony przez kontrolę kolejności ładowania ASan (`rc=1`), dlatego testy uruchomiłem z linkowaniem ograniczonym do sRGB/LA40. |
| `E8-hw-jpeg/run-checks.sh` | `rc=1` zarówno przed zmianą Analyzera przodu, jak i po niej. Piaskownica odmawia `bind` lokalnego gniazda AF_UNIX, więc e2e nie uruchamia usługi. Retry z `LSAN_OPTIONS=detect_leaks=0` przywrócił test rdzenia i E7, ale e2e nadal kończy się błędem. Po F1 dodatkowe trzy asercje E8 porównują zmieniony `talkman-icarosd` z archiwalnym SHA i literalną postacią dawnych bramek. JUnit 167/167 oraz pozostałe regresje E8 odnotowane jako PASS w `logs/reg-E8-final.log`. |
| `F1-scena1217/run-checks.sh` | `rc=0`. Offsety sRGB na hoście, AUTO i preset w Unicorn, izolacja propa przodu, oryginalny odczyt Kurre i pomiar ROI. Pełny render GPU jest oddzielną próbą z `rc=1`. |

**Limit użycia Codex.** W tej sesji nie wystąpił.

## STAN ETAPU: niedokończone

P1 i P2 mają poprawki, przechodzące testy F1 i binarki ARM32. W P1 pozostaje potwierdzenie natywnych słów wejściowych CC40 na urządzeniu. P3 ma pomiar i działającą bramkę próbnej konfiguracji stilla, a przyczyna zafarbu i skuteczność korekty pozostają otwarte. Pełny render referencyjny blokuje brak Direct3D w ścieżce A. Regresja E8 pozostaje z kodem 1 z przyczyn opisanych powyżej.
