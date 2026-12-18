# F1b — Analyzer przodu, luka 30 / I1

## Materiał i identyfikacja toru

Praca offline. FA, drugie ujęcie z 17.12.2026, `IMG_20261217_185646`. Log FA w. 7353–7360 i 7727–7733 potwierdza 21,345 ms, ISO 200, AG/DG 1024/256, timestamp 1133526440334 i wykonanie `talkman-icaros-direct-analyzer` na pełnym 2592×1944. W. 7755–7775 pokazują wymianę UV i programowy JPEG. To osobny tor od CC40 wizjera. Graf wskazał `run_pipe_z` w `talkman_icarosd.c`. Android.mk i skrypt E1 prowadzą do harnessu temp2, `gamma/private_d3d11_gles.h` i tablicy shaderów HLSLcc. Identyfikator wyjściowego workera ARM32 SHA-256 `f10a6249b056de7f`. Punkt odniesienia F1 to mediana JPEG dół 110/118/95, prawa 88/119/98. F1 liczył model na medianach, bez pomiarów między shaderami.

## 1. Replay GPU na hoście

`replay.sh` uruchamia w Unicorn ARM32 główną funkcję rzeczywistego ELF z `windows_arc/rom`, mapuje obrazy Icaros i CRT z produktu oraz DCC, NVM właściciela, factory i pakiet FA. Używa lokalnych odpowiedników wywołań Bionic, kooperatywnych wątków i VCOMP=1. Cała warstwa D3D11, w tym wyszukiwanie DXBC po skrócie i pakowanie UBO, wykonuje się w ELF. Dopiero EGL/GLES trafia do Mesa llvmpipe surfaceless. Zapis pliku odpowiada wyjściu przed transportem memfd. Pierwsze uruchomienia wykryły brak adaptera EGL, błąd zapisu PC do nieaktywnego kontekstu Unicorn (139), limit 16 wątków i brak gmtime_r (1). Po poprawieniu hosta wynik workera 0, Feed/Reserve/End 0, 7 558 272 bajty NV12, FNV fd4e4771. Zapisano 698 przebiegów (22 różne PS), cele `FA/pNNNN-RT.npy`, uploady `FA/u*.raw`, parametry i powiązania w `FA/passes.jsonl`. Log `logs/FA.log`. Dla Y korelacja 0,999614 z JPEG telefonu, po odbiciu X −0,120, po odbiciu Y 0,446. Mediany NV12 Y/U/V 113/118/126 i 107/123/114 dają po BT.601 full RGB 110/118/95 i 87/119/98, różnica od FA do jednego poziomu. Ściana 156/123/101 daje 118/177/147. Zafarb jest już przed koderem. Nie jest to dowód bitowej identyczności Mesa z Adreno.

## 2–3. Pierwsza różnica i kontrola tyłu

Dekodowany DNG FA zawiera dokładnie bajty pakietu po nagłówku 56 B. W OpcodeList2 (tag 51009) są 4 mapy GainMap po 17×13, kolejno R (0,1), Gr (0,0), Gb (1,1), B (1,0). Dostępna jest więc rzeczywista mapa tej klatki. W FA i FB brakuje `Image/LSC.Width` i `LSC.Gain*`, `GridExists=0`, mimo wyliczonych tablic 33×25. `IsLscAppliedOnStats=1`, `IsLscAppliedOnRaw=0`. Zmiana samych ustawień F1 daje bitowo ten sam NV12 (FNV fd4e4771). FB z DNG i Kurre, w. z raw_ns=1229948773180, także dostaje stałą teksturę. W A log tyłu w. 6754, 6878, 7854 identyfikuje drugi RAW, AG/DG 558/256, 42°C i 264006013412 ns. Replay z jego DNG, odtworzonym nagłówkiem i zapisanym `arc-dump-rear-lsc.f32` daje `GridExists=1`, przestrzenną teksturę 33×25 i NV12 FNV 4898d20e. Kod wyjścia A, FB i F1 po 0.

W Icaros `0x10184084–0x101840ce` ustala GridExists według rozmiarów wejściowych i wybiera odczyt płaszczyzn. `0x101034c2–0x101034de` odczytuje tę flagę w 3A. W `CGpuAlgorithm_LinAwbGainsDgLsc::ImplApplySettings` przy `0x10118d46–0x10118d66` fałsz pomija odczyt Width/Height i zostawia 17×13. Prawda prowadzi do 33×25 z LSCA i GainGr/R/B/Gb (`0x1011914a–0x10119306`). Ślad w `logs/arm.txt`. Bez mapy GPU widzi 221 jednakowych czwórek Q8 321/256/702/321. Pierwszy test odseparowania przyczyny z co drugim węzłem LSCA tej klatki jako wejściem oryginalnego writera uruchomił prawdziwą siatkę 33×25. To kontrola robocza, nie źródło danych dla telefonu. Test docelowy używa wyłącznie mapy z DNG.

## 4. Poprawka i build

Usterka konfiguracji wejścia przodu. F1b rozszerza istniejący `persist.vendor.camera.talkman.re16.frontcolor` (0 domyślnie). HAL3 (`QCamera3HWI.cpp`, `talkman_arc_hal.{h,cpp}`) żąda i wysyła mapę Camera2 dla pełnego RAW przodu 2592×1944. `windows_arc/talkman_arc_hal_lsc.{h,inc}` zachowują datagram tyłu 3544 B i prop `archallsc`, dla przodu dodają identyfikator kamery i pole zarezerwowane (razem 3552 B). Pozostają kontrole nadawcy, rozmiaru i zakresu [1,16]. `talkman_icarosd.c` kojarzy próbkę z RAW według kamery i dokładnego znacznika ns. Brak lub błąd mapy pozostawia dotychczasowe przetwarzanie. Gdy włączone są arcdiag i arcdump, można zachować też `arc-dump-front-lsc.f32`. Doprecyzowano opis w `talkman_arc_lsc_input.inc`.

Skrypt etapu `build-direct-analyzer.sh` buduje prebuilt w `windows_arc/rom` ze źródeł temp2. Dla jednego prawdziwego GRBG 2592×1944, flagi 3A i poprawnego fd wywołuje writer Icaros `0x101e12c0` z R/Gr/Gb/B, gdzie Gr jest zielenią parzystego wiersza, odwrotnie niż w tylnym GBRG. Bez zmian shaderów, CCM, stałych WB, jądra i APK. **NIE 1:1 z Windows** dla drogi dostarczenia danych Camera2 i całego renderu. Sam wybór LSCA, wyliczenie siatki, ColorCube i sterowanie GPU wykonuje oryginalny Icaros. Zdarzenie wykryte offline, więc dodatkowego mechanizmu zrzucania render targetów na telefonie nie dodano.

Build workera rc=0. `m -j12 camera.msm8992 talkman-icarosd talkman-icaros-direct-analyzer` w build-host rc=1 (Soong, gniazdo .path_interposer_log). Ten sam lunch `lineage_talkman-userdebug`, Ninja `-j12 -f out/combined-lineage_talkman.ninja` na trzech poniższych ścieżkach w out/target/product/talkman rc=0. Do testu potrzebny jest komplet. Kopie sprzed zmian w `orig/`.

| Plik | SHA-256, pierwsze 16 znaków |
|---|---|
| vendor/lib/hw/camera.msm8992.so | 7bbc02f682979861 |
| vendor/bin/talkman-icarosd | 1981e2ecc5ac70ac |
| vendor/bin/talkman-icaros-direct-analyzer | 0788a16ca7822cec |

## 5. Pomiary i wykluczenia

**Przyczyna znaleziona.** Obecność tablic LSCA w Kurre nie oznacza użycia ich w renderze. Port ograniczał przekazanie mapy do tyłu w HAL, w usłudze i w workerze. Pierwsza różnica w GPU to PS `50a4ae32b706b5d7` (draw 1), który rozwija mapę do 163×122. W FA bez wejścia każdy węzeł zawiera samo WB. Pierwszy błędny obraz to PS `3d89647486602f2a` (draw 4 pierwszego pasa, 448/479 dla prawej kartki, 495/529 dla dolnej). Po zdjęciu pedestal mnoży fazy przez mapę i wykonuje gamma. Na prawej kartce R zostaje około 119 przy G około 130. Następnie ColorCube zwiększa różnicę. Po podaniu właściwej mapy R i G są około 177–178 przed ColorCube. To kontrolowane porównanie na identycznych pikselach i tej samej ekspozycji. Spośród 57 uploadów zmienia się wyłącznie u0002. Oba cele draw 3 i cel draw 2 są identyczne bajtowo. Nie zmieniałem parametrów pod kolor kartki.

ROI F1 w układzie RAW, końce wyłączne. Dół [1554,1684) × [1594,1652), prawa [2150,2254) × [1398,1476). Mediany składowych, skala ×255 poza wzmocnieniami. RGB końcowe to dekodowanie median Y/U/V, JPEG to mediany pikseli po dekodowaniu pliku.

| PS / format | FA dół | F1b dół | FA prawa | F1b prawa |
|---|---|---|---|---|
| 50a4ae3, wzmocnienie Gr/R/B/Gb | 1,25/1,00/2,74/1,25 | 2,04/1,82/4,32/2,02 | 1,25/1,00/2,74/1,25 | 2,57/2,40/5,31/2,48 |
| 8f90ae4, IVST RT0 Gr/R/B/Gb | 43,2/49,4/22,7/45,6 | tak samo | 47,2/50,0/25,5/48,9 | tak samo |
| 3d89647, po LSC i gamma Gr/R/B/Gb | 122,8/118,4/125,4/126,2 | 152,5/154,6/153,5/156,1 | 128,4/119,2/133,5/130,7 | 177,8/176,8/179,5/178,1 |
| 89b0b24, demosaik RGB | 118,3/124,4/125,4 | 154,4/154,1/153,3 | 119,0/129,4/133,2 | 176,6/177,8/179,4 |
| 55424c0, ColorCube → YUV | 142,3/117,5/126,1 | 180,7/111,2/139,8 | 144,3/123,0/114,8 | 207,9/112,6/139,1 |
| 9b87deb, kontrast YUV | 128,1/117,5/126,1 | 177,8/111,2/139,8 | 130,6/123,0/114,8 | 208,8/112,6/139,1 |
| 040334f, końcowe NV12 | 113/118/126 | 177/111/139 | 107/123/114 | 209/112/139 |
| RGB z NV12 | 110/118/95 | 192/175/147 | 87/119/98 | 224/207/181 |
| JPEG telefonu | 110/118/95 | do testu | 88/119/98 | do testu |

`logs/FA-passes.tsv` i `logs/FA-fixed-passes.tsv` obejmują każdy draw i RT z numerem, PS, formatem, pozycją, skalą, obiema kartkami, ścianą i czernią. Puste pole oznacza brak przecięcia lub powtórzony margines. Dla filtrów wieloskalowych użyto środków komórek odpowiednich podpasm i bloków 128 wierszy. Są to współczynniki, nie RGB. Dla siatki podano mediany węzłów w ROI. Próbkowanie subpikselowe sprawdzono oddzielnie. Pasy Y mają 96 wierszy, aktywne 80 od +8, UV odpowiednio 48/40/+4. Złączenie wszystkich 25 pasów daje identyczne bajty obu płaszczyzn wyjścia. Zestawienie po PS w `logs/roi.txt`.

- Formaty z `gamma/private_d3d11_gles.h:133–137` i przechwyconych SRV. Wejście 56 R16 UNORM, po IVST 54 R16F. Siatka 11 RGBA16 UNORM, rozwinięcie 10 RGBA16F i mnożenie przez 256. Mapa DNG FA ma zakres 1,00–4,59. Weryfikacja czterech płaszczyzn bit po bicie w Kurre i 825 węzłów tekstury względem LSCA. Maksima Q8 1263/1263/2509/1217. Wyjście demosaiku 10, kostka 2 RGBA32F, LUT 41 R32F, Y/UV 54/34, na końcu 61/49 R8/RG8. Na tych etapach nie występują BGRA ani sprzętowa konwersja sRGB.
- `tests/verify_sampling.py` odtwarza biliniowe próbkowanie rzeczywistych współrzędnych z bufora wierzchołków, fazę, offset, gain i LUT gamma PS 3d89647. Na 60 000 próbek F1b średni błąd w skali 255 to 0,044, po lustrze X 2,389, po lustrze Y 7,607, po zamianie R/B 22,472. Właściwa jest orientacja RAW bez lustra wizjera. Dowód w `logs/sampling.log`.
- Cbuffer LSC w bajtach 0/16/32/40 w obu ABI. Dla ColorCube dx/dy 0/8, rozmiar 16, RGBLutOffset 20 w D3D → 24 w GL, wektory Y/U/V w 32/48/64. Potwierdzone śladem `D3D11_GLES cb` w `logs/FA.log`. PS `5e1107be3cc37492` został utworzony, lecz nie wykonał żadnego draw. Faktyczny `55424c067fc4ad9e` bierze RGB.yxz, skaluje 32 × 4095/4096, używa 33³ w 33×1089 (kolumna G, wiersz R+33B), czterech wierzchołków tetraedru, następnie .yxz i tożsamościowego LUT 1024. Niezależne przeliczenie w NumPy na 14 700 próbkach dla każdego wariantu zgadza się z oboma RT do 0,125 poziomu.
- Wiersze macierzy 0,299/0,587/0,114, −0,168736/−0,331264/0,5 i 0,5/−0,418688/−0,081312, środek chromy 0,5. Średni błąd RGB bloków 8×8 względem JPEG FA dla BT.601 full NV12 wynosi 0,315, po zamianie UV 16,234, BT.709 full 2,294, BT.601 limited 6,499. Wymiana do NV21 przy kodowaniu w aplikacji jest właściwa.
- Tył A ma 1314 draw, ten sam początek toru i macierz, własną kostkę i aktywną mapę 33×25 o zakresie Q8 od 256/323/655/256 do 630/860/1524/636 w kanałach tekstury. Po wycięciu x=176, szerokość 4992, korelacja Y z JPEG 0,999737. Kartka 187/172/158 według `phone/scene-1217/WYNIKI-1217.md`, w. 7. NV12 przed i po F1b identyczne SHA-256 `44361d0b4e963b16`. Drugie ujęcie przodu FB potwierdza kierunek zmiany 108/118/93 → 193/176/148 i 87/119/98 → 224/207/181.
- **Ryzyko.** Znika przewaga zieleni, zostaje ciepły odcień i wyższa jasność. W FA B/G dołu 0,84 i prawej 0,87 przy 0,92 w tylnym A. Jasna ściana 118/177/147 → 254/250/223, ciemne pole 7/0/0 → 32/11/0. Udział Y≥250 w FA 0,001% → 2,298%, w FB 0,001% → 2,738%. Bez testu na telefonie nie należy uznawać koloru, czerni i świateł za docelowe.

## Testy offline

Z katalogu work, `bash camera-re16-20261211/rear-fix/codex-stages/F1b-front-turkus/run-checks.sh`. Wyniki i kody w `logs/*.log`, `logs/*.rc`, skróty w `logs/{nv12,modules}.sha256`.

| Uruchomienie | Kod | Wynik |
|---|---:|---|
| Stary worker + mapa i --win, test check_mesh | 1 | Test odtworzył usterkę. Sam worker kończył z 0 i ignorował fd, brak GridExists=1. |
| F1b run-checks.sh --full | 0 | Powtórzenie FA, FA-fixed, wyłączony prop z mapą, brak mapy z propem, FB, FB-fixed i A przed/po. Porównanie NV12 z zapisanymi wynikami. |
| F1b run-checks.sh | 0 | Po rozszerzeniu o test próbkowania i parsera. Odbiór datagramów symulowany w teście C, kontrola UID, długości, obcięcia, kamery, geometrii, timestampu i zawartości memfd. Ponowny render FA i weryfikacja zrzutów. |
| codex-p2 / neon-p3 / front-colour-start | 0 / 0 / 0 | Regresje COMMON. |
| F1-scena1217 | 0 | W tym odczyt danych FA. |
| E5-la40-color bez zmian | 1 | srgb-offsets-test SIGSEGV, la40-consumer-test 6 błędów. W piaskownicy process_vm_readv na sobie zwraca EPERM. |
| E5 z tests/e5-host.sh | 0 | Tylko te dwa testy skompilowane z host-readv.c z F1, odczyt własnej pamięci przez /proc/self/mem. Bez zmian E5 i modułów. |
| E8-hw-jpeg z regresjami | 1 | E2E rc=1, daemon nie wystartował. Dodatkowo jedno porównanie archiwalne E8 i dwa w E7 wyłączone zgodnie z ograniczeniem. Oddzielny przebieg E7 rc=1 tylko na tych dwóch porównaniach. |

W E8 zaktualizowano asercje SHA bieżącej binarki i źródła icarosd, sprawdzany jest też osobno zachowany SHA E8 i warunek startu z uwzględnieniem frontcolor. Te testy, core ASan/UBSan, lock, kompilacja hosta i JUnit 167/167 przeszły. Użyto `LSAN_OPTIONS=detect_leaks=0`. Reprodukcja E8 uruchamiana przez `BASH_ENV="$PWD/$D/tests/exclude-archives.sh" F1B_DENIED="$PWD/$D/logs/archives-excluded.log" LSAN_OPTIONS=detect_leaks=0 bash "$D/../E8-hw-jpeg/run-checks.sh"`, gdzie D oznacza względną ścieżkę etapu. Filtr przerywa z 125 przed wykonaniem trzech poleceń dotyczących chronionych katalogów. Są widoczne jako FAIL, nie zaliczone. W osobnej próbie proces 32-bitowy icarosd-host zginął od SIGSYS (−31 w subprocess), a test systemowy bind AF_UNIX na obu rodzajach adresu zwraca EPERM. Zob. `logs/sandbox.log`. Brak weryfikacji E2E przez rzeczywiste gniazdo w tej piaskownicy.

Do analizy własnego przebiegu FA użyć `bash "$D/replay.sh" /tmp/f1b-fa --win --grid` z nowym katalogiem wynikowym. Bez flag odtwarzany jest przypadek bez mapy. `ANALYZER="$PWD/$D/orig/windows_arc/rom/talkman-icaros-direct-analyzer"` wybiera starą binarkę. `--fb` wybiera drugą serię, `--rear` tył z jego własnym plikiem LSC. W `passes.jsonl` są SHA shaderów, viewport, sloty, stałe i wierzchołki. `pNNNN-RT.npy` przechowuje aktywny viewport danego celu, FP16 odczytane jako float32. `u*.raw` zawiera bajty uploadów przed próbkowaniem.

## Telefon

1. Po zgodzie właściciela sprawdzić komplet trzech zgodnych modułów z tabeli. Zachować te same ustawienia co w FA, ARC Analyzer, pojedynczy pełny RAW 2592×1944, zoom 1, lampa OFF. Do diagnostyki `persist.vendor.camera.talkman.re16.arcdiag=1`, `persist.camera.talkman.arcdump=1`, `persist.camera.talkman.wincolourdiag=1`. Stan źródła mapy można sprawdzić przez `persist.camera.talkman.lscdiag=1` i `PUBLISHED_STOCK_LSC sensor=1`. Most `windows_lsc/lsc_isp_bridge.c:163–185` może publikować mapę Windows przy winlsc, windowsgeometry i winfrontlsc. DNG sam nie rozstrzyga jej pochodzenia na żywym telefonie.
2. Według `SCENA-TESTOWA.md` powtórzyć B (telefon ekranem do sceny, mała lampka, biel na środku i przy krawędziach, czarne pole). Potem A w świetle dziennym. Porównać `persist.vendor.camera.talkman.re16.frontcolor=0` i `=1` przy niezmienionym świetle, kadrze, ISO i czasie. Osobny start usługi dla każdej próby, bo gniazdo jest otwierane przy starcie. Dla kontroli zrobić też tył z dotychczasowym archallsc.
3. Dla 1 oczekiwać `RE16_ARC_HAL_LSC socket=ready`, następnie `RE16_ARC_HAL_LSC frame=… raw_ns=… sent=1 errno=0 camera=1` i `RE16_ARC_HAL_LSC seq=… raw_ns=… grid=matched camera=1` z tym samym ns. Dalej `RE16_FRONT_COLOR camera=1 analyzer=windows-3a`, `RE16_ARC_LSC input=Camera2 width=17 height=13 camera=1`, `RE16_ARC_WIN_3A awb=1 lsca=1 contrastMode=0`, `RE16_ARC_META camera=1 status=0 … raw_ns=…`, `ARC_REQUEST … camera=1 pipe=Analyzer frames=1 status=0` i `ARC_APPLIED`. Przy 0 brak wstrzyknięcia mapy przodu. Przy `missing` lub braku workera nie zaliczać porównania jako aktywnej korekty.
4. Po **każdym** zdjęciu zachować logcat od startu, stan propów, JPEG, DNG, PNG podglądu, `arc-dump-front.packet`, `arc-dump-front-metadata.kurre`, `dngwin-meta-front.bin` i dla dopasowania `arc-dump-front-lsc.f32` (3536 B). Sprawdzić zgodność 884 floatów z OpcodeList2 i GridExists=1 w Kurre, brak odwrócenia narożników, R/G i B/G obu papierów, czerń, Y≥250 oraz obcięcie świateł względem 0. Po teście wyłączyć zrzuty i przywrócić poprzednie propy. Test dopisany w `KOLEJKA-1do1.md`.

## STAN ETAPU: zakończony offline

Przyczyna wykazana, poprawka domyślnie wyłączona, trzy moduły zbudowane. Pozostaje weryfikacja na telefonie. Oryginalny E5 i ograniczony E8 mają kod 1 z przyczyn opisanych wyżej. Nie potwierdzono zgodności 1:1 z Windows.
