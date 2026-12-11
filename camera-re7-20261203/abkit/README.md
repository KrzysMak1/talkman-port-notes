# Zestaw prób A/B aparatu Lumii 950 RM-1104

Hostowy `ab_kit.py` obsługuje wyłącznie numer `<SERIAL>` i urządzenie `talkman`. Macierz przygotowano dla drzewa ROM v19 i Aparatu 9655, z osobnymi próbami dla funkcji wymagających obrazu laboratoryjnego. Zestaw korzysta z istniejących właściwości i preferencji. W zakres prac wchodzą wyłącznie pliki hosta w tym katalogu. Zmiany ROM-u i APK oraz łatki do aplikowania w drzewie v19 są zbędne. Przełączniki prób działają wyłącznie w jawnie uruchomionej sesji `run`.

## PROVEN

- Testy offline obejmują syntetyczną krawędź o znanej funkcji rozmycia, overshoot, neutralną i zabarwioną szarą kartę, szum, EV, odczyt JPEG, agregację raportu, izolację logu oraz sesję ze sztucznym ADB. Parser AF pochodzi z `windows-ref-tools/af_timing.py`. Katalog nastaw aparatu pochodzi z `windows-ref-tools/android_ab_series.py`.
- W aktualnym kodzie aplikacji `CameraController2.java` emituje `LUMIA_FLASH_STILL` dla świeżego still w ścieżce lampy. `LumiaWindowsArc.java` emituje `RICH_PLAN` po weryfikacji planu oraz osobne markery wyniku fuzji. Parser zapisuje pełne linie decyzji Rich oraz pojedyncze zdarzenia Camera2 w logu próby.
- Dowody dotyczące oryginalnego kodu Windows są w dokumentacji źródłowej. Przykładowo R01 wskazuje WinCore `qccamcore8992.sys` pod `0x526014/0x5265C0/0x5267F0` dla LTM oraz `0x52C308/0x52C4E0` dla gammy. Ustalenia i odtwarzanie pozostają w `camera-re-20261129/r01/{README.md,decode.py,replay.py}`. Zestaw hostowy nie wprowadza nowych twierdzeń o zgodności z Windowsem. Dane i zrzuty pozostają lokalne.

## INFERRED i ryzyka

- Aktywacja właściwości na telefonie, jej konsumpcja przez odpowiednią klatkę i efekt optyczny wymagają sprawdzenia. Porównanie B−A opisuje sparowaną scenę na tym samym telefonie. Deklaracja zgodności obrazu 1:1 wymaga niezależnego pomiaru.
- Camera2 `3` oznacza `FIRED`, a `4` oznacza `PARTIAL` i daje wynik nieustalony. Brak danych daje wynik nieustalony. Bit błysku w EXIF jest raportowany oddzielnie. Fizyczny impuls w still, przedbłysk, jego czas i odstęp zmierz fotodiodą albo szybką kamerą.
- Zdjęcia i klipy telefonu pozostają w `DCIM/LumiaCameraTest`. Zestaw pobiera wyłącznie nowe, zwykłe pliki o rozpoznanym rozszerzeniu i odczekuje co najmniej 4 s stabilnego rozmiaru. Zachowaj wolne miejsce w telefonie. PDAF pobiera też ograniczone zrzuty diagnostyczne o tokenie sesji z `/data/vendor/camera`. Obserwacja PDAF wymaga zgodnego obrazu, a natywne PDAF i ruch soczewki wykonaj dopiero po potwierdzeniu buforów fazy, zgodności klatki i znaku. Przy czarnym wizjerze, błędach CSID, CAMIF, IOMMU lub awarii demona przerwij klawiszem `Ctrl-C`.
- Skrypt przywraca odczytane wartości przez zweryfikowany `setprop`, w tym wartość pustą dla właściwości nieustawionej. Przywraca też XML preferencji bajt w bajt, UID/GID, tryb, kontekst przez `restorecon` i w próbie `temp` poprzedni stan węzła jądra. Aparat po sprzątaniu jest zamknięty. Utrata połączenia, zabicie procesu lub restart telefonu wymagają wznowienia z dziennika. Próby laboratoryjnego sensora i temperatury wymagają odpowiednich składników obrazu startowego. Skrypt nie uruchamia ponownie systemu.
- Obliczenia DNG wymagają opcjonalnego `rawpy` i dotyczą liniowego RGB po demosaikowaniu z WB aparatu. Surowe poziomy CFA, czasowy szum wideo, opóźnienie i crop stabilizacji, zbieżność rampy oraz zgodność faktycznego zapisu sprzętu pozostają pomiarami uzupełniającymi z zachowanych plików. Zmiany trybów, ręczne nastawy i odrębne żądania Camera2 wymagające innego klienta są opisane w planach źródłowych.

## Offline

Polecenia od katalogu `work`. Do metryk użyj Pythona 3.10+ z NumPy i Pillow. W tym drzewie są dostępne w `windows-ref-tools/venv`. MP4 wymaga także lokalnych `ffmpeg` i `ffprobe`.

```bash
KIT=camera-re7-20261203/abkit
PY=windows-ref-tools/venv/bin/python
"$PY" -B "$KIT/ab_kit.py" plan
"$PY" -B "$KIT/ab_kit.py" plan af
PYTHONPATH="$KIT" "$PY" -B -m unittest discover -s "$KIT/tests" -v
```

`plan` wypisuje kompletną maszynową macierz właściwości, scen, liczby powtórzeń i restartów. Bazą jest zawsze A z tej samej serii, a A1 tam, gdzie występuje, powtarza A po B. `--case` i `--variant` można powtarzać. Bez filtra skrypt przechodzi przez wszystkie przypadki i warianty wybranego zestawu.

## Sesja po flashowaniu

Wykonaj dopiero po zakończeniu flashowania, pierwszym uruchomieniu Aparatu i odblokowaniu ekranu. Sprawdź wolne miejsce, tryb USB i brak innego klienta aparatu. Użyj ROM-u userdebug i działającego roota ADB. Przygotuj statyw, stałą odległość, jednakowe kadrowanie i temperaturę pracy. Każde naciśnięcie Enter w odpowiedzi na pytanie o folder oznacza, że w UI sprawdzono `DCIM/LumiaCameraTest`, tryb foto/wideo i wybraną kamerę. W trakcie zmieniaj w UI jedynie nastawy potrzebne do sceny.

```bash
KIT=camera-re7-20261203/abkit
PY=windows-ref-tools/venv/bin/python
adb -s <SERIAL> root
adb -s <SERIAL> wait-for-device
adb -s <SERIAL> shell 'getprop ro.product.device; id -u'
adb -s <SERIAL> shell 'test ! -L /sdcard/DCIM && test ! -L /sdcard/DCIM/LumiaCameraTest && mkdir -p /sdcard/DCIM/LumiaCameraTest'
"$PY" -B "$KIT/ab_kit.py" run af --case jasne-0.3m --variant HPF --count 1
"$PY" -B "$KIT/ab_kit.py" run af --case jasne-0.3m --case słabe-2m --variant HPF --variant FRAME --variant WAIT
```

Pierwszy przebieg jest krótką kontrolą zapisu. Następnie dla każdego pomiaru ustaw prezentowane parametry sceny, utrzymaj stabilny wizjer przez co najmniej 2 s, przeostrz zgodnie z instrukcją i wyzwól zapis Enterem. Przy ręcznym CAF/pauzie postępuj według komunikatu i potwierdź dopiero po zakończeniu zapisu. Dla MP4 ustaw wskazaną rozdzielczość i FPS w UI. Wyniki porównuj po potwierdzeniu zgodności tych wartości w `ffprobe`.

| Zestaw | Sceny i wartości do sprawdzenia | Markery |
| --- | --- | --- |
| `af`, `roi`, `caf`, `posture` | Druk i krawędź 0,3/2 m w dwóch światłach. Start od przeciwnego DAC. Dla ROI twarz, dotyk przy brzegu, 1×/1,5×/2× i obrót. Dla posture cel pomocniczy blisko/daleko, cztery pozycje i OFF → shadow → NIPS → OFF. CAF na 1080p z przejściem blisko/daleko, statyką i pauzą. | `ORIGINAL_AF_BEGIN`, `ORIGINAL_LENS_ACK`, `ORIGINAL_AF_STATE`, `RESTORE_NATIVE`, `ORIGINAL_AF_BF_HPF`, `ORIGINAL_AF_EXTENDED_ROI`, `ORIGINAL_CAF_RUNMODE`, `AF_POSTURE` |
| `pdaf`, `pdaf-bottom` | Wizjer przed zdjęciem. Cele 0,3/5 m, obrót 0/90°, 1×/2×. Najpierw porównaj A z B0/B1 lub B2b. Sprawdź powrót 16:9 → 4:3 → 16:9, rejestrację fazy i BF. | `PDAF_CAPTURE` i pozostałe `PDAF_*`, log jądra, `ORIGINAL_LENS_ACK` |
| `detail-v17`, `sharpeniso`, `cpp` | Ukośna krawędź 3–7°, płaskie pole, faktura. Stały focus/WB/czas, ISO 50–3200, 4:3 i 16:9. Osobno natywny JPEG, ARC i skaler. W CPP ruch, skok światła i 2×. | `TALKMAN_ISO_ASF`, `TALKMAN_CPP_PROFILE`, `TALKMAN_CPP_RESULT`, `ARC_APPLIED`, `ARC_SCALER_RETRY` |
| `flash-v17`, `flashhdr` | Matowy cel 0,5–0,7 m i tło 2 m. OFF/Auto/ON w dwóch światłach, Dynamic Flash z ruchem i bez, Rich Off/Auto/On przy oknie i w ciemności. | `WINFLASH_PRECAPTURE_START`, `LUMIA_FLASH_PRECAPTURE_READY`, `LUMIA_FLASH_STILL`, `FNF_AMBIENT_REQUEST`, `FNF_APPLIED`, `RICH_PLAN`, `HDR_REQUEST`, `HDR_APPLIED`, `LLF_REQUEST`, `LLF_GAIN`, `LLF_APPLIED` |
| `gamma-v17`, `tone`, `colour2` | Okno, klin szarości, pięć kroków światła w obu kierunkach, 3 s na krok, EV 0 i ±1. ColorChecker, skóra i szara karta przy dziennym, ok. 2850 K i mieszanym, tył/przód. | `WINDOWS_BASE_GAMMA_AUTO`, `CONSUMED_ORIGINAL_GAMMA`, `WINDOWS_LTM_DMI`, `WINDOWS_YBOOST_SAT`, `ISP_COLOUR_WRITE`, `ISP_FRAME_EVENT`, `ORIGINAL_AWB_APPLIED` |
| `ois`, `eis`, `avc` | Kratka w 720p30, 1080p30 i 4K. 10 s statycznie, 10 s ±3°/1 Hz, 20 s marszu. Tył/przód. Dla AVC także próba 720p120→30. | `WINDOWS_OIS_RUNMODE`, `WINOIS_HAL`, `WINEIS_CONFIG`, `WINEIS_SYNC`, `WINEIS_WARP`, `AVCEncoderParameters`, strumienie MP4 |
| `lsc`, `temp`, `front`, `gain` | Płaskie pole 2856/4500/6500 K, czarna klatka, RAW+JPEG w dwóch proporcjach. Temperatura przez 3 min. Przód z czasem ok. 8 ms. Gain przy 1/120 s oraz rampa 8→32→64→8×. Kontrola 1/120 s→2 s→1/120 s. | `LSC_GAIN_INPUT`, `TALKMAN_SENSOR_TEMP`, `WIN_FRONT_GAIN`, `WIN_GAIN_SPLIT`, `KERNEL_WRITE_SUCCESS`, `ISP_PROGRAM`, `ORIGINAL_AEC_APPLIED` |

Dodatkowe przypadki i kryteria są w plikach wskazanych przez pole `source` polecenia `plan`. Dla długich prób z bardzo gęstą diagnostyką uruchom dodatkowy ciągły log od rozpoczęcia sesji. Zapisuj go we wskazanym przez skrypt katalogu sesji. W logach lokalnych filtruj granice `LumiaABKit: BEGIN/END` z tokenem i numerem próby.

```bash
# SESSION to ścieżka wypisana przez skrypt
adb -s <SERIAL> logcat -v threadtime -b main -b system -b crash -T 1 > "$SESSION/ciagly-logcat.txt"
rg 'LumiaABKit|ORIGINAL_AF_BEGIN|ORIGINAL_LENS_ACK|ORIGINAL_AF_STATE|LUMIA_FLASH_STILL|RICH_PLAN|HDR_|LLF_' "$SESSION"
"$PY" -B "$KIT/ab_kit.py" restore "$SESSION"
```

`restore` uruchom po przerwanym przywracaniu, na tym samym obrazie i z działającym ADB root. `restore.json` zawiera dokładne wartości i stan `pending`. Nowa sesja pozostaje zablokowana, dopóki poprzedni zapis czeka na przywrócenie.

## Odczyt wyników

`runs/<sesja>/wyniki.json` zawiera nastawy, pliki, metryki, zdarzenia i różnice względem A. `raport.md` podaje mediany i różnice dla tej samej sceny, formatu i rozdzielczości, a dla udanych skanów AF także P90. `faza-logcat.txt` obejmuje restart i otwarcie wizjera. Każda próba ma osobny katalog z plikami oraz `logcat.txt`. W razie przepełnienia bufora marker brakującej granicy pojawia się w uwagach.

Ustaw jednolitą szarą kartę w domyślnym ROI x=0,16, y=0,43, szerokość 0,12, wysokość 0,14. Pojedyncza ukośna krawędź powinna przecinać środek ROI x=0,44, y=0,30, szerokość 0,12, wysokość 0,40. Współrzędne liczone są od lewego górnego rogu obrazu po obrocie z EXIF. Zmień prostokąty przez `--grey x,y,w,h` i `--edge x,y,w,h`. Dla sceny bez wzorca podaj `none` dla odpowiedniego pola. Domyślna klatka MP4 pochodzi z 1 s. Wybierz inny czas przez `--video-time`.

- AF liczy czas BEGIN → stan terminalny tej samej generacji oraz ACK ruchów. Stan 4 oznacza sukces, stan 5 niepowodzenie. Przerwania i brak końca skanu są zliczane oddzielnie. Natywny CAF bez markerów NIPS wymaga pomiaru Camera2 z planu źródłowego.
- MTF50 w cyklach/piksel pochodzi z 4× nadpróbkowanej funkcji krawędzi w liniowej luminancji. Overshoot i undershoot są procentami skoku. Wartość pusta oznacza brak przecięcia do Nyquista lub brak wiarygodnej krawędzi. Raport porównuje natywną siatkę pikseli przy zgodnej rozdzielczości.
- Szum przestrzenny to odchylenie po odjęciu płaszczyzny z Y/Cb/Cr w jednostkach 8-bitowych. WB to ΔE00 szarej karty wobec neutralnego Lab o tej samej jasności. EV to `log2(Y liniowe / 0,18)`. Różnica EV opisuje jasność wywołanego obrazu. Czas naświetlania i ISO z EXIF są zapisywane osobno, gdy dostępne.
