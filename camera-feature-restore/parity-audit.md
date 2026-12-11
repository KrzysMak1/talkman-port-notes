# Lumia 950 — audyt przywracania funkcji aparatu

Stan audytu: 27.10.2026. Audyt plików i źródeł; **bez ADB, bez modyfikacji telefonu i bez zmian wspólnych źródeł**. Root pozostaje wyłącznym operatorem telefonu.

## Punkt odniesienia i zakres

Zweryfikowany wynik poprzedniego etapu: `$PROJECT/archiwum/aparat/wyniki/camera-fix-20261027/README.md` i `photo-validation.json`: osiem rzeczywistych JPEG, siedem 5344×4008, zdjęcia po zimnym restarcie i z ekranowej migawki. Do ich uzyskania potrzebne były zgodne DTB, adres IMX230 0x20, dopasowanie ABI HAL do `liboemcamera.so` Clark oraz naprawa długości JPEG. Obecnie HDR/ZSL/CDS/denoise są domyślnie wyłączone, AF=fixed, brak uruchomionych OIS/front/flash.

Oficjalny Microsoft opisuje Lumię 950: tylny PureView 20 MP z optyką Zeiss f/1.9, OIS piątej generacji, trzy diody lampy o dopasowywanym kolorze, ISO do 12800, nagrywanie 4K oraz przedni szerokokątny aparat 5 MP/1080p. Jest także potwierdzenie RAW. To zakres sprzętu i Windows, nie dowód obecnej obsługi Androida. [Microsoft: Camera magic](https://blogs.windows.com/devices/2015/10/15/camera-magic-on-microsoft-lumia-950-and-lumia-950-xl/), [Microsoft: fact sheet Lumia 950](https://news.microsoft.com/pt-pt/lumia-950/).

Microsoft osobno opisuje 720p do 120 kl./s, Living Images zawierające w JPEG około sekundy filmu z wykrywaniem ruchu, oraz Rich Capture obejmujące HDR i Dynamic Flash z późniejszą regulacją. Funkcje te łączą sterowniki, aplikację i autorskie przetwarzanie; uruchomienie Qualcomm HDR samo nie oznacza przywrócenia Rich Capture. [Microsoft: Living Images, Rich Capture, slow motion](https://blogs.windows.com/devices/2015/12/15/everything-you-need-to-know-about-living-images-rich-capture-and-more-on-your-lumia/).

Instrukcja Microsoft Windows 10 Mobile opisuje ręczne ustawienia fotografowania, bracketing i parę JPG+DNG. PDF jest dokumentem Microsoft hostowanym przez dostawcę instrukcji. Nie ustalać precyzyjnych limitów czasu/ISO Windows wyłącznie na podstawie recenzji. [Microsoft User Guide, rozdział Camera s.80–84](https://files.customersaas.com/files/Microsoft_Lumia_950_User_manual.pdf).

## Mapa funkcji i dowodu

| Funkcja | Lokalny stan / dowód | Kolejny dowód wymagany do uznania działania |
|---|---|---|
| Tylny JPEG | Zweryfikowany zapis pełnej matrycy 21 MP; Windows 20 MP to marketingowy/useful crop, więc 21 MP nie dowodzi lepszej jakości | Zachować test regresji po każdej zmianie |
| Autofokus i ręczne ostrzenie | HAL `focus-mode-values=fixed`, `manual-focus-modes=off`, `max-num-focus-areas=0`, brak ruchu soczewki | Poprawna inicjalizacja BU24210, rzeczywisty ruch soczewki i wykazana poprawa ostrości blisko/daleko; potem AF callback i tap-to-focus |
| OIS | Brak czynnego sterownika/protokołu inicjalizacji | Stan sprzętowy i porównanie drgań; nie wystarczy flagowanie parametru |
| Przedni aparat | CameraService widzi 1 urządzenie; lokalna identyfikacja Ducati, nie IMX214 | Prawdziwa detekcja drugiej matrycy, prawidłowe tryby SMIA, strumień, realny JPEG i powrót do rear |
| Zdjęcie z lampą | HAL nie deklaruje `flash-mode`; brak `has_flash` | Prawdziwy impuls zsynchronizowany z ekspozycją i zdjęcie jaśniejsze w ciemnym otoczeniu; torch nie jest strobe |
| Filmy 1080p i 4K | HAL ogłasza oba; profile XML 30 fps, H264 17/42 Mb/s, AAC mono 96 kb/s 48 kHz. Dotąd brak próby zapisu | MP4 daje się zakończyć, dekoduje się w całości, ma zmienny obraz/ruch, poprawne wymiary/długość/czas, audio i brak powtarzania jednej klatki |
| Slow motion | HAL `video-hfr-values=120,off`, `hfr-size-values=1280x720`; XML ma 720p120/27 Mb/s | Co najmniej ~120 **różnych** klatek na sekundę czasu rzeczywistego, nie sam kontener 120 fps ani interpolacja |
| Manual ISO/czas/WB/EV | HAL i Snap mają implementację; deklaracje niżej | Działanie zmiany na rzeczywistym obrazie i metadanych EXIF, później powrót do auto |
| RAW / DNG | HAL1 ogłasza packed Bayer10; Snap zapisuje `.raw`, brak DNG w tej ścieżce | Zrzut CFA z rozpoznanym pakowaniem/stride/crop, poprawne metadane kalibracji i prawdziwy DNG otwierany w surowym edytorze |
| HDR, ZSL | Implementacja i bloby są obecne; wyłączono dla baseline sprzed naprawy ABI | Po jednej funkcji: poprawne zdjęcie, powrót preview, brak zawieszenia; porównać co najmniej 3 sceny i ekspozycje |
| CDS / dodatkowe denoise | Implementacja jest, baseline off | Oddzielne próby i porównanie detalu/szumu; nie włączać czterech opcji naraz |
| Stabilizacja cyfrowa video | HAL `video-stabilization-supported=false`, mimo `dis-values=enable,disable` | Obsługa w ISP/blobie i pomiar obrazu; samego `dis=enable` nie uznać za EIS |
| Living Images | Brak równoważnej implementacji w Snap HAL1 | Potrzebna obsługa aplikacji zapisu krótkiego filmu wokół zdjęcia i kompatybilnego pakowania/odtwarzania |
| Rich Capture / Dynamic Flash | Brak algorytmów Microsoft na Androidzie | Osobno można uruchomić HDR, serię ekspozycji, lampę; podobna funkcja nie daje identycznych Windows algorytmów/kalibracji |
| Zoom / wykadrowanie / oversampling | HAL ogłasza 1–4×, rozdzielczości mniejsze od sensora | JPEG dla 1×/2×, weryfikacja rzeczywistego kadru i rozdzielczości; różne skalowanie nie dowodzi algorytmu PureView |
| Fizyczny dwustopniowy spust | Końcowy baseline potwierdza ekranową migawkę, nie fizyczny półspust | Osobna kontrola zdarzeń focus/camera i zachowania AF/podglądu; nie zakładać na podstawie programowego KEYCODE_CAMERA |

## Bezpośredni dowód lokalny: deklaracje HAL

`$PROJECT/archiwum/aparat/camera-bringup/snap-final-clean-boot/camera-open.txt` i `live-logcat.txt` zawierają działający runtime baseline, nie samą intencję źródeł. Ważne: pierwsza sekcja Camera1 API shim zachowuje stare domyślne parametry (np.320×240); rzeczywiste ustawienia Snap są w drugiej sekcji klienta i w `Util: Parameters`.

- `manual-exposure-modes=off,exp-time-priority,iso-priority,user-setting`.
- Czas deklarowany 0.016733–657.770600 **ms**, ISO ciągłe 50–6339, presety ISO100/200/400/800/1600/3200. Nie przenosić Windows ISO12800 do parametrów tylko dlatego, że sensor fizycznie na to pozwalał pod Windows.
- `manual-wb-modes=off,color-temperature,rbgb-gains`, CCT2000–8000K, wzmocnienia1–4; EV -12…12 krokiem1/6EV (±2EV).
- `picture-format-values=jpeg,bayer-qcom-10gbrg,bayer-qcom-10grbg,bayer-qcom-10rggb,bayer-qcom-10bggr,bayer-mipi-10gbrg,bayer-mipi-10grbg,bayer-mipi-10rggb,bayer-mipi-10bggr,yuv422sp`, `raw-size=5344x4016`.
- RAW wymaga ustalenia prawdziwego CFA i obszaru aktywnego. Lista wszystkich CFA to ogólna lista HAL, nie pomiar CFA tej sztuki. Bayer10 MIPI i Qualcomm mają różne pakowanie; nie wybierać losowo i nie przemianowywać `.raw` na `.dng`.
- `hdr-mode-values=hdr-mode-sensor,hdr-mode-multiframe`, `sensor-hdr-values=off,on`, `auto-hdr-supported=true`, `zsl-hdr-supported=true`.
- `video-size-values=3840x2160,1920x1080,1280x720,...`, `video-snapshot-supported=true`, HFR jak wyżej.

## Konkretne ścieżki implementacji Snap/HAL

Wszystkie poniższe ścieżki względem `work/android/`:

- `packages/apps/Snap/src/com/android/camera/PhotoModule.java`: `UpdateManualExposureSettings()` (~4763), `UpdateManualWBSettings()` (~4609), `UpdateManualFocusSettings()` (~4471). Są gotowe dialogi wprowadzania ISO, czasu i temperatury WB; są filtrowane wg capabilities.
- `packages/apps/Snap/src/com/android/camera/CameraSettings.java`: klucze `KEY_MANUAL_EXPOSURE`, `KEY_MANUAL_WB`, `KEY_MANUAL_FOCUS`, `KEY_CONTINUOUS_ISO`, `KEY_EXPOSURE_TIME` i RAW picture-format.
- Ręczne ISO: `iso=manual; continuous-iso=100; exposure-time=0` (prioritet ISO). Ręczny czas: `iso=auto; exposure-time=10` (ms). Pełne: `iso=manual; continuous-iso=100; exposure-time=10`. Najpierw wartości środkowe (10/20/40ms), nie skrajne.
- Ręczny CCT: `whitebalance=manual; manual-wb-type=0; manual-wb-value=5000`. Porównać3200 i6500K, potem `whitebalance=auto` i wyzerować manualne ustawienia analogicznie do `resetManual3ASettings()`.
- `PhotoModule` dla formatu nie-JPEG używa `raw-size`, a `Storage.generateFilepath()` zapisuje `.raw` do `RAW_DIRECTORY`. To kod zrzutu, nie DNG. `RawPictureCallback` sam tylko rejestruje czas callbacka; zapis nie-JPEG odbywa się w głównej ścieżce zdjęcia.
- HAL3 (`QCamera3HWI.cpp`) ma metadane RAW/color matrix/black level, ale bieżący HAL1 pracuje przez Camera1 shim. Ustawienie `persist.camera.HAL3.enabled=1` zmienia urządzenie API; nie jest bezpiecznym sposobem na deklarowanie DNG bez oddzielnego testu i zgodnego ABI wszystkich metadanych.
- `device/msft/talkman/configs/media_profiles.xml` oraz `_V1_0.xml` już zawierają 1080p30,2160p30 i720p120. Dodawanie wpisów XML nie jest potrzebne przed pierwszym testem.

## Znaleziony błąd blokujący część ręcznych czasów

`device/msft/talkman/camera/QCamera2/HAL/QCameraParameters.cpp:setExposureTime(const char*)`, ~6390:

```cpp
int64_t expTimeNs = ((int64_t)expTimeMs)*1000000L;
```

Rzutowanie następuje przed mnożeniem: 0.125ms daje0 (czyli auto),1.5ms daje1ms. Przy deklarowanym min0.016733ms krótkie ekspozycje są tracone. Osobny kandydat `0001-preserve-submillisecond-exposure.patch` przenosi rzutowanie po mnożeniu i odrzuca nieliczbowe/NaN/Inf/ujemne/nadmiarowe dane przed rzutowaniem. **Nie został zastosowany ani zbudowany**; źródła współdzielone pozostają nietknięte. `exposure-conversion-examples.json` pokazuje wartości przed/po; nie jest dowodem sprzętowej ekspozycji. Po zastosowaniu: najpierw build HAL, potem zrzut parametrów+EXIF/obraz dla0.125,1.5 i10ms oraz regresja autoJPEG. Bezpośrednie limity sensora mogą nadal ograniczać faktyczny czas.

## Kolejność prób dla roota (nie wykonano ich w tym audycie)

1. Zachować listę plików DCIM i runtime params. Sprawdzić jeszcze jeden zwykły JPEG. Otworzyć trybvideo i nagrać5–10s1080p30 bezHDR/OIS/EIS, zakończyć i odczytać nowy MP4. Osobno wykryć czy błąd jest w audio/camera/encoder.
2. Powtórzyć4K30. Walidacja ffprobe+pełne dekodowanie; zmiana obrazu w kadrze ważniejsza niż sama zgodność kontenera. Nie pozostawiać nagrywania4K bez ograniczenia czasu/temperatury.
3. EV±1, presetyISO100/800, WB daylight/incandescent; osobne JPEG i porównanie EXIF/histogramu/koloru. Te funkcje nie wymagają inicjalizacji nieznanego AF/OIS.
4. Ręczny czas/ISO/CCT i poprawka ułamka ms po kompilacji. Resetauto i testJPEG przed następną funkcją.
5. HDR multiframe z ZSL off, dopiero potem ZSL on; oba były wyłączone zanim naprawiono główny ABI. Nie uznawać dawnego zawieszenia za aktualny dowód niemożności HDR. Każdy tryb oddzielnie, timeout i automatyczny powrót do sprawdzonego zestawu po błędzie.
6. CDS i denoise osobno, burst osobno; po każdej zmianie 2–3 zdj i przegląd brakujących callbacków.
7. HFR 720p120 (bez dźwięku jeśli wynika z trybu); policzyć faktyczne klatki/czas rzeczywisty i mierzyć unikalność.
8. RAW Bayer: najpierw dump i pomiar stride/rozmiaru/bitów, rozpoznanie CFA i rozwinięcie; DNG dopiero z poprawnymi tagami. Zachować surowy format jako diagnostykę jeśli bez kalibracji.
9. AF/OIS/front/flash w osobnych kontrolowanych etapach z analiza Windows SMIApp/firmware. Lokalne dokumenty wskazują, że zapisOIS_INIT 0x0550 wcześniej wyłączał chip z magistrali. Nie ponawiać tego polecenia bez wyjaśnionych warunków zasilania/bootu/sekwencji; nie wiązać lc898212xd, nie włączać CONFIG_MSM_OIS, nie zgadywaćSID aniGPIO 91/92.

Priorytet praktycznej jakości: AF ma większy wpływ na ostrość niż przywrócenie ozdobnego trybuWindows; OIS jest szczególnie istotny w słabym świetle. Jednocześnie video/manual/HDR mogą dać niezależne funkcje wcześniej, bez ryzykownej inicjalizacji chipu AF/OIS.

Kontrola patcha: `git apply --check` w repozytorium device zakończone powodzeniem; to potwierdza zastosowalność, nie kompilację ani działanie telefonu.
