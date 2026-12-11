# Próba A/B na RM-1104

Polecenia są do wykonania w osobnej sesji z telefonem. Warunki A i B to ten sam telefon, to samo oświetlenie, kadr, profil, zoom, ręczne ISO/czas przy porównaniu obróbki, oraz jednakowy czas nagrzewania. W Windows zebrać równoważny materiał referencyjny. Zdjęcia i klipy testowe Androida zapisuj od razu do `DCIM/LumiaCameraTest`. W Aparacie wybierz folder zapisu `LumiaCameraTest` pod DCIM. Przy SAF wskaż utworzony katalog. Zaniechaj wyzwalania zdjęcia, jeśli podgląd ścieżki wskazuje inny katalog.

```bash
adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest
adb shell ls -ld /sdcard/DCIM/LumiaCameraTest
adb shell 'getprop | grep -E "persist.(camera.talkman|debug.lumia)|debug.stagefright.talkmanavc"'
adb shell am force-stop org.lineageos.lumiacamera
adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p org.lineageos.lumiacamera
```

Na hoście, z `work`, przygotuj miejsce na wyniki. Zapisuj tylko tę ścieżkę telefonu. Plik logu z każdej próby zacznij przed otwarciem aparatu, zakończ po ostatnim zapisie.

```bash
D="$PWD/camera-re2-20261129/driver"
mkdir -p "$D/phone"
adb logcat -v threadtime -T 1 TalkmanWindowsAF:I TalkmanWindowsAEC:I \
    TalkmanWindowsGamma:I CameraController2:I LumiaWindowsArc:I \
    TalkmanIcaros:I QCamera3HWI:I ACodec:I MediaCodec:I '*:S' > "$D/phone/ab-A.log"
adb pull /sdcard/DCIM/LumiaCameraTest "$D/phone/"
```

Nazwy A/B, przełączniki, temperaturę, aplikację i hash bibliotek zapisz przy logach. Poniższe `setprop` zakładają dostęp powłoki do danego kontekstu. Odczyt `getprop` po zmianie pozwala odróżnić próbę od uruchomienia bazowego. Do włączenia konfiguracji AF ponownie otwórz kamerę. LTM wymaga nowego procesu czytającego Chromatix, najprościej ponownego uruchomienia systemu przed próbą.

## AF i ostrość optyczna

1. Umocuj telefon. Ustaw drobny tekst i ukośną krawędź 3–7° na 0,30 m, następnie odpowiednio większy wzorzec lub drugą tablicę na 2,0 m. Sprawdź cały kadr przy tym samym ISO/ET, na start lampa OFF i HDR OFF. Przed próbą ręcznie rozostrz w przeciwną stronę. Oświetlenie mocne i osobno słabe, z takim samym położeniem wzorca. Zrób po 10 powtórzeń na wariant i głębokość, na przemian blisko/daleko.
2. A to kod po łatce przy `afhpf=0, afframe=0, af_wait=0`. B1 tylko HPF. B2 tylko bramka BF. B3 tylko dłuższe oczekiwanie w aplikacji. Złóż warianty, które poprawiają wynik, i powtórz porównanie. Przebieg C z `windowscaf=0` pozostawia oryginalny AUTO i daje natywny CAF do porównania. Na końcu powtórz CAF w podglądzie i nagraniu 1080p, z przestawieniem tablic i potem przez 30 s w statyce. Powtórz dotyk w środku i przy krawędzi, twarz i dwa konkurujące obiekty oraz zoom 1,9×. Z logu wyjaśnij przypadki `NATIVE_AF_REQUEST` i `RESTORE_NATIVE`.

```bash
adb shell setprop persist.camera.talkman.windowsaf 1
adb shell setprop persist.camera.talkman.windowscaf 1
adb shell setprop persist.camera.talkman.afdiag 1
adb shell setprop persist.camera.talkman.afhpf 1    # B1
adb shell setprop persist.camera.talkman.afframe 0
adb shell setprop persist.debug.lumia.af_wait 0
adb shell am force-stop org.lineageos.lumiacamera
adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p org.lineageos.lumiacamera
rg 'ORIGINAL_AF_BEGIN|ORIGINAL_AF_STATE|ORIGINAL_LENS_ACK|ORIGINAL_AF_SETTLED|ORIGINAL_AF_BF_HPF|WAIT_ORIGINAL_WINDOW|AF_DIAG_SET|NATIVE_AF_REQUEST|RESTORE_NATIVE' "$D/phone/ab-A.log"
```

3. Czas AF to `ORIGINAL_AF_BEGIN` → pierwszy wynik terminalny tej samej sesji (stan 4 lub 5). Osobno podaj medianę i P90 czasu sukcesów, liczbę niepowodzeń, liczbę komend DAC, liczbę cofnięć na pik i opóźnienie od ostatniego ACK do terminalnego wyniku. `RESTORE_NATIVE` zamyka próbę jako fallback. Dla natywnego CAF rejestruj przejścia Camera2 `ACTIVE_SCAN/PASSIVE_SCAN → *_FOCUSED/NOT_FOCUSED_LOCKED`, z numerem klatki i monotonicznym timestampem aplikacji testowej. Oddziel widoczny powrót ostrości i ponowne szukanie na nieruchomym celu od komunikatu o blokadzie. Zapisywaniem tej samej sceny przy ręcznym przejściu przez ostrość zbuduj lokalną krzywą MTF vs DAC w obu kierunkach. Optyczny wynik AF porównaj z maksimum tej krzywej.
4. Z tej samej krawędzi wyznacz MTF50 w cyklach/piksel (przy znormalizowanej rozdzielczości porównania) i overshoot/undershoot jako procent wysokości skoku luminancji. Dla 0,30 m i 2 m podaj też odsetek prób blisko optimum ręcznego. Zweryfikuj poziome i pionowe krawędzie. MTF JPEG identyfikuj razem z RAW/DNG lub ręcznym odniesieniem, ponieważ ASF może podnieść MTF mimo błędu ostrzenia. Dla PDAF potrzebna równoległa rejestracja indeksu BF/FV i danych fazy z jednego trybu sensora. Test temperatury powtórz po rozgrzaniu, ze stałym celem i ekspozycją.
5. Próba sprzętowa HPF. Przy pierwszym zastosowaniu sprawdź log `ORIGINAL_AF_BF_HPF` i generację. W następnym kroku zarejestruj rzeczywistą listę zapisu VFE BF dla obu konfiguracji oraz normalizowany pik FV na wzorcu. `ORIGINAL_AF_BF_HPF` oznacza sformatowanie żądania. Powiązanie zapisu i właściwego BF z fizyczną klatką wymaga logu odbiorcy/VFE.

## Detal, ARC i WNR przy tym samym punkcie ostrości

- Na statywie z ręcznym ustaleniem ostrości powtórz 4:3 i 16:9, 16 MP i 8 MP, 1×, 1,908× i 4×, ISO 50/100/200/400/800/1600/3200 w miarę dostępności. Do krawędzi dołóż gładkie pole szare, tkaninę i cienkie linie. Mierz luminancję, chromę, szum oraz MTF/halo per RAW i per JPEG. Porównuj JPEG z tej samej drogi (natywny, ARC, ARC skaler) i zapisuj czas od wyzwolenia do gotowego pliku. Próbę ASF wykonaj na natywnym JPEG z pominiętą drogą ARC w konfiguracji aplikacji.
- Przełączniki poniżej zmieniaj pojedynczo. `ARC_SCALER_RETRY` oznacza uruchomienie starszej drogi po statusie błędu. `ARC_APPLIED` z `arc_scaler=` i poprawne wymiary wyjścia oznaczają użycie oryginalnego skalera. Sprawdź też powtórny otwór pliku oraz SOF/DQT. Przy `arc_inputs` loguj AG, DG sensora i ISP, ekspozycję, temperaturę i numer RAW.

```bash
adb shell setprop persist.camera.talkman.detail 1
adb shell setprop persist.debug.lumia.arc_window 1
adb shell setprop persist.debug.lumia.arc_zoom 1
adb shell setprop persist.camera.talkman.arc_inputs 1
adb logcat -d -v threadtime | rg 'ARC_APPLIED|ARC_SCALER_RETRY|ARC_FALLBACK|ARC_ZOOM'
```

## Lampa, FnF i Rich Capture

1. Ciemny kąt, szara karta i obiekt około 0,7 m, jasne tło do osobnej próby AUTO bez potrzeby błysku. Zmierz pary OFF/AUTO/ON z tym samym kadrem, następnie FnF i Rich Capture. Pięć prób każdego trybu. Zewnętrzna kamera o wysokim FPS lub fotodioda daje czasy początku i końca przedbłysku i głównego impulsu. Do metadanych dołącz oba identyfikatory klatek, czas/ISO wyniku i odczyt EXIF. Dla FnF odrębnie sprawdź główny RAW i bezbłyskową referencję przed wykonaniem fuzji. Wymiar fizyczny PASS to światło w klatce still oraz jasność szarego pola i brak masowego klipu. Osobno sprawdź czy HAL prawidłowo raportuje światło.
2. Krótko sprawdź anulowanie podczas precapture, obrót i powtórną migawkę po błędzie. Gdy odmowa następuje również w jasnym AUTO, zachowaj log od otwarcia kamery. Ustal, czy w ogóle wysłano START albo była decyzja `CONVERGED` bez lampy. Znacznik `LUMIA_FLASH_PRECAPTURE_READY` potwierdza sekwencję AE aplikacji. Wymaga dopasowania do niezależnego pomiaru LED. Dla FnF bez FIRED tryb próbny powinien dać single ARC z logiem fallback.

```bash
adb shell setprop persist.debug.lumia.flash_guard 1
adb shell am force-stop org.lineageos.lumiacamera
adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p org.lineageos.lumiacamera
adb logcat -d -v threadtime | rg 'AIS_LED_TRACE|AIS_LED_STALE_CLEARED|ORIGINAL_AEC_ROUTE|LUMIA_FLASH|ARC_RAW_QUEUED|FNF_(NOFLASH_QUEUED|APPLIED|FALLBACK)'
```

## Ton i LTM

- Okno i ciemne wnętrze, klin szarości, skok z cienia do światła, tył 4:3 i 16:9, przód, foto, film 1080p i kontrolne 4K. Rób serie przy stałym ISO/ET i osobno w Auto po rozgrzewce. Sprawdź ręczną krzywą Camera2 i powrót do Auto. Zapisz czasy i ISO per klatka, a jeśli jest dostępne, wejście NIPS, hash DMI oraz rzeczywisty identyfikator zastosowania. Dla pojedynczej próbki bazowej zestaw indeksy 118, 137, 200, 374, 394. Dla LTM loguj fragment skoku indeksu o 5 i 20 oraz przynajmniej 20 kolejnych klatek.
- Próba gamma przy wyłączonym LTM. Powtórz wariant z `wingamma=1` dla potwierdzenia pierwszeństwa temporalnej i wyłączenia próby bazowej w ręcznym tonemap. Następnie testuj same dane LTM z domyślną gammą. Mierz clipping/kontrast, czas ustalania po ruchu i pompowanie widocznych przejść.

```bash
adb shell setprop persist.camera.talkman.wingamma 0
adb shell setprop persist.camera.talkman.wingammabase 200
adb shell setprop persist.camera.talkman.gammadiag 1
adb logcat -d -v threadtime | rg 'WINDOWS_BASE_GAMMA|CONSUMED_ORIGINAL_GAMMA|NATIVE_GAMMA_META'
adb shell setprop persist.camera.talkman.wingammabase -1
adb shell setprop persist.camera.talkman.winltm 1
```

## Wideo, OIS/EIS oraz temperatury

- Na stałym teście ruchu zapisz bloki 1080p30, zwykłe 720p, 4K oraz 120→30 fps, przy takim samym polu widzenia. Powtórz bez/włączoną stabilizacją w aplikacji. Zapisz odczyt `persist.camera.eis.enable`, `persist.camera.ois.video` i `WINDOWS_OIS_RUNMODE`. Tablica z podziałką na statywie daje procent kadru, a nagranie obrotu o znanej amplitudzie opóźnienie i zmiany crop. Zmierz start, pauza/wznowienie i czas pomiędzy obrazem i krótkim dźwiękiem. Przy 1080p stereo sprawdź oba kanały przez pobudzenie z obu stron.
- Sprawdź `Main@L4`, ciągi B-frames i GOP w gotowym MP4 w obu wariantach, liczbę klatek odrzuconych, bitrate każdej ścieżki i kanały. Próba slowmo ma porównać plik odtwarzany oraz rzeczywiste tempo wejściowe. Dla kalibracji obrazu zmierz czarne pole i płaską tablicę przed/po rozgrzaniu, w tych samych trybach sensora i temperaturach. Gdy jest używana łatka R02, rejestruj odczyt `0x013A`, nieznane wartości i przesunięcie poziomu czerni.

```bash
adb shell setprop debug.stagefright.talkmanavc 1
adb logcat -d -v threadtime | rg 'AVCEncoderParameters|WINDOWS_OIS_RUNMODE|Lumia.*(EIS|OIS)'
ffprobe -v error -show_streams -show_packets -of json "$D/phone/LumiaCameraTest/test-1080p.mp4" > "$D/phone/1080p.json"
ffprobe -v error -select_streams v:0 -show_entries frame=pict_type,key_frame -of csv "$D/phone/LumiaCameraTest/test-1080p.mp4"
```

Przywróć stan z odczytu sprzed prób. Nowe właściwości A/B są wyłączone przez `0` z wyjątkiem `wingammabase` wyłączanego przez `-1`. Wróć do wyjściowego folderu w ustawieniach dopiero po zebraniu plików z `DCIM/LumiaCameraTest`.
