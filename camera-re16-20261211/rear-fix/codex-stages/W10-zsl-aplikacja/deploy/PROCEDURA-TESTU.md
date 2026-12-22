# Próba ZSL dla Opusa · Codex (W10)

## Przygotowanie

1. Po [wdrożeniu](README.md) sprawdzić sumy, etykiety, wersję org.lineageos.lumiacamera 9666, SELinux enforcing, brak nowych AVC, PID i stan qcamerasvr, cameraserver i talkman-icarosd. Zapisać początkowe getprop oraz ustawienia interfejsu. Procedura jest do wykonania na urządzeniu, pomiary offline nie obejmują tego kroku.
2. Statyw, tył, tryb Standard, format JPEG, Camera2, Windows ARC, wspólna sesja (`RE16_STILL_SESSION shared=true raw=true` przy stillfast), 1×, AE i AF auto, lampa i doświetlenie AF wyłączone. Wyłączyć DNG, Rich Capture, Living Images i samowyzwalacz. Nie zmieniać ustawień Analyzera między seriami. Zostawić stabilną konfigurację W9. Powtórzyć na 4:3 i 16:9.
3. Na telefonie w powłoce z uprawnieniami do zmiany właściwości, po zapisaniu stanu wyjściowego, ustalić bazę. Poniższe polecenia są przeznaczone tylko dla Opusa.

```sh
P=persist.vendor.camera.talkman.re16
setprop persist.camera.talkman.windowsarc 1
setprop persist.camera.talkman.sensortemp 1
setprop "$P.arcwin1to1" 1
setprop "$P.arcworker" 1
setprop "$P.zsllagms" 0
setprop "$P.zsl" 1
setprop "$P.zslapp" 0
```

Po zmianie zsl, zslapp lub arcwin1to1 zamknąć aplikację i ponownie uruchomić cameraserver, aby odświeżyć statyczne klucze Camera2. Przy zmianie ustawień startowych demona odświeżyć również talkman-icarosd. Nie uruchamiać dodatkowego dostawcy HAL. Po zmianie przełącznika w Dodatkach zamknąć i otworzyć aplikację. Wartość 1 dla zsl obejmuje tył, 2 dodatkowo przód. Sama informacja W2 `active=0 reason=app-raw-stream(arc-in-app,no-hal-history)` jest oczekiwana dla historii po stronie APK.

## Macierz

| Próba | zsl | zslapp | ZSL (Windows ARC) w Dodatkach | Oczekiwany wynik |
|---|---|---|---|---|
| A | 1 | 0 | włączone | Zwykłe zdjęcie ARC bez próbek W10 |
| B | 1 | 1 | wyłączone | Jak A |
| C | 0 | 1 | włączone | Jak A |
| D | 1 | 1 | włączone | ZSL z tyłu, jeśli dostępna para |
| E | 2 | 1 | włączone | Osobna próba przodu. Przy zsl=1 przód jak A |

W każdej serii odczekać 3 s po uruchomieniu podglądu. Zebrać pełny log z czasem monotonicznym, PID i numerem próby, dmesg, zrzut ustawień, nieprzetworzone pliki JPEG i EXIF. Przemiennie A/D, po 10 zdjęć każdej sceny. Zanotować zimny start oddzielnie. Przy braku podglądu, utracie RAW lub LMK przerwać serię i przywrócić ustawienia.

## Co mierzyć

- Jasna scena ze stoperem o dużych cyfrach i ruchomym obiektem w tym samym kadrze. Drugą kamerą nagrać stoper i palec na migawce albo rejestrować naciśnięcie z synchronizowanym znacznikiem RE16SHUTTER. Odczytać różnicę między wskazaniem na zdjęciu a wskazaniem w chwili spustu, ze znakiem. Powtórzyć w półmroku z ruchem i w ciemności bez lampy. Porównać ostrość i poruszenie. Zachować także scenę A/B z SCENA-TESTOWA.md.
- Osobno zmierzyć spust → czas ekspozycji RAW, spust → ARC_RAW_QUEUED, spust → RE16_STILL_UI_READY i spust → RE16_STILL_FILE_READY. Dla A–C użyć raw_ns z RE16_ARC_WIN1TO1_FRAME i czasu spustu w tej samej domenie. Dla D/E `delta_ns = raw_ns − trigger_ns`, wynik ujemny oznacza klatkę sprzed naciśnięcia. Sprawdzić zgodność ze stoperem, HAL deklaruje UNKNOWN. Stała różnica zegarów, brak historii lub nietypowe opóźnienie po wybudzeniu wymagają osobnego śladu. Raportować medianę, p95, odsetek trafień i wszystkie odrzucenia. Szybszy zapis JPEG nie wynika z samego ZSL.
- Sprawdzić ciąg `RE16_ZSL_APP reason=reserved → queued → bound → applied` dla tego samego frame, zgodność raw_ns z RE16_ARC_WIN1TO1_HAL_FRAME, RE16_ARC_WIN1TO1_FRAME, źródłem gain, RE16_ARC_RAW_LSC lub dopasowaniem HAL oraz brak ARC_FALLBACK. Porównać EXIF ET, ISO po zaokrągleniu LumiaExifIso do 1/3 EV, Flash=0x10, datę, EV i WB. Zachować log temperatury lub historię próbek. Samo reserved nie oznacza użycia klatki.
- Powtórzyć z lampą wymuszoną, AUTO także w ciemności, torch, ręcznym ISO/ET, blokadą AE, 2× i 4×. Oczekiwać flash/manual/ae-lock/zoom lub odrzucenia przy sprawdzaniu wyniku, bez applied. DNG, HDR, seria, wideo i zdjęcie wideo bez historycznego RAW. Porównać sterowanie lampą i zapis DNG z A. Po powrocie do 1× i bez lampy sprawdzić odbudowę historii.
- Pierwsze zdjęcie przed napełnieniem, 20 kolejnych ujęć, szybkie dwa spusty, zmiana kamery, 10 cykli tło/powrót i zamknięcie podczas AF. Dodatkowo lag 50, 100, 200 ms. Po nadpisaniu oczekiwać no-history, bez podstawienia nowszego obrazu. Po sample-lost otworzyć sesję ponownie.
- Zapisać co sekundę VmRSS, PSS, liczbę FD i PID aplikacji, cameraserver, qcamerasvr, talkman-icarosd i workera. Sprawdzić dumpsys meminfo, gralloc/ION, MemAvailable albo estymację W2 z /proc/meminfo, liczbę klatek podglądu, temperaturę i logi lowmemorykiller/lmkd, OOM, BufferQueue, maxImages, błędy strumieni. Porównać przed podglądem, po 30 s, po każdym ujęciu i 30 s po zamknięciu. Dwie gotowe klatki ≈76,3 MiB i jedna przejściowa ≈38,2 MiB na tyle, do tego bufory producenta. Brak monotonicznego narastania po cyklach, brak LMK, brak obcych ID oraz mniejszy bezwzględny błąd czasu wobec A są warunkami dalszych prób. Nie wymuszać ubijania procesów.

Po teście ustawić poprzednie wartości wszystkich propów, przełącznika i ustawień aparatu, odświeżyć usługi i sprawdzić zwykłe zdjęcie. W razie regresji wykonać powrót według README.
