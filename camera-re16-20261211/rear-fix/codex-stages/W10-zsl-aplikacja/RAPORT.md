# W10 · ZSL w aplikacji ARC
Codex (W10) · 21.12.2026 · offline

## Rozpoznanie

Nie było PLAN ani RAPORT. Odczytano LOCKS, zakończenie W9 i trzy grafy z katalogu projekt (logs/graph*.txt). Graf pełny prowadzi do archiwalnego kontrolera E1. Zmiany APK na kopii źródeł W7, HAL i demon na W9. Zarezerwowano pliki współdzielone i zrobiono kopie.

W2 §2, X8b-zsl1 w. 871–872 potwierdzają raw_explicit=1 i raw_internal=0. W Y2-worker1.logcat.txt w. 3141 spust 18:37:32.033, 3558 przygotowanie zdjęcia 34.100, 4078 RAW 35.571, 4087 N6 klatka 157. To 3,538 s do logu pomiaru RAW, nie pomiar chwili ekspozycji. Wybór dopiero przy callbacku zdjęcia zgubiłby historię. [Porównanie i wybór B](PLAN.md).

## HAL i demon

Pierwszy test kontraktu na W9 wykazał brak zslAppState (logs/red.log). W10 dodaje klucz wyniku z ID VFE, lag i pełnym polem oraz udostępnia istniejący zslTriggerTime w żądaniach. Zgoda tylko z zsl=1/2, zslapp=1, arcwin1to1=1. Szacowanie W2, poniżej 350 MiB lub przy błędzie lag = −1. Wideo bez zgody. Bez podmiany czasu i numeru bieżącego zdjęcia w Camera2. Prywatne żądanie v10 przekazuje ID VFE jako sequence. Po dopasowaniu N6 v2 wymagane to samo ID, bez błysku. Zamiast późnej bieżącej siatki LSC obliczenie AWB/LSC z wybranego RAW lub mapa HAL po czasie. Pierwszy build z grafu W9 16/16 pod flock, ostrzeżenie nsjail (logs/ninja.log).

## Historia

ZslHistory w kopii APK. tests/history.sh pod flock przeszedł dla braku klatek, duplikatu, remisu, kompensacji, błędnego czasu, nadpisania, 2000 wstawień, ośmiu wykluczeń i licznika zamknięć (szczyt 3, po czyszczeniu 0). To test własności na hoście. Pomiary gralloc i RSS wymagają telefonu.

## APK i pierwsze regresje

W ustawieniach Windows w Dodatkach jest przełącznik „ZSL (Windows ARC)”, lumia_zsl_app=false. Camera2 rozpoznaje zgodę z listy kluczy HAL (UID aplikacji nie musi czytać vendor props). Wspólna sesja Standard z RAW tylko do ARC. Próbki co najmniej 100 ms od siebie, najwyżej jedna w toku. Preview rezerwuje przed AF, ścieżka bez bezpośredniego spustu używa capture-clock. Świeże zdjęcie pozostaje dawcą JPEG i orientacji. W trybie W10 tracimy korzyść z wejścia arc_window na rzecz pełnego RAW w N6. Zysk dotyczy chwili ekspozycji, nie gwarantuje szybszego zapisu.

Brak LifecycleOwner w pierwszej kompilacji javac naprawiono przez dołączenie lokalnych zależności z tests/unit.py. Pierwsze APK 9666 zbudowane przyrostowo W7, podpis sign-apk-re16.py, poprawne v2/v3 i certyfikat właściciela. OK 167 JUnit i osobny test ostrości. tests/regress.sh przeszedł codex-p2, neon-p3, front-colour-start, W9 manager i hal (QUICK=1, zastępcze dane wyjścia skalera, bez oceny jakości). logs/w9-manager.log zawiera 320 zgodności ARM i trzy duplikaty oraz 20 MP po 24 callbackach. logs/w9-hal.log potwierdza historyczne ID i lampę starego toru N6b. Dalsza kontrola dotyczy nowego toru APK.

## Kontrola W10 i paczki

tests/native.py kompiluje rzeczywisty HAL, bramkę v10 oraz arc_bind_frame_v2 z demona i sprawdza pakiet w memfd. Przeszły macierz propów i kamer, próg pamięci, zgodne dane 71/30 ms/ISO 130, błędne ID, czas, ET, ISO, lampa, inna kamera i klient, próbka temperatury 23 zamiast późniejszej 44°C. ASan/UBSan, detect_leaks=0 po błędzie środowiska LSan pod ptrace (logs/lsan.log). Osobne liczniki zamknięć w Javie. Po przeglądzie dodano odcięcie kolejnych próbek po utracie RAW, odrzucanie spóźnionego czasu i zwolnienie miejsca przed zwykłym zdjęciem. W obu zapisach EXIF uzupełniono datę z podsekundami, WB i EV. Ponowny build, JUnit, podpis i apksigner OK.

deploy/ na podstawie W9 z kontrolą SHA 11 zależności, dwóch zmienianych plików vendor i APK W7. Skrypt nie zmienia propów. tests/transport.sh zastępuje transport przed wykonaniem. Pierwsze 14 prób na lokalnych plikach przeszło, w tym obca APK, błąd stop, wznowienie po częściowym mv, odmowa instalacji przy rollback, uszkodzenie kopii i powrót bez new/.

## Weryfikacja końcowa

[run-checks.sh](run-checks.sh) zakończył się kodem 0, [pełne podsumowanie](logs/final.log). Dodatkowo sprawdzono odtwarzalność zmian przez patch --dry-run -F0 (logs/patch.log). [Łatka APK](opencamera-w10.patch) względem W7, [łatka HAL i usługi](android-w10.patch) względem W9, bez zmian w publish-prep i bez zastąpienia prebuilt w drzewie systemu. Budowa z katalogu etapu kolejno przez `bash build.sh`, `bash build-apk.sh`, `bash scripts/pack.sh`, `bash run-checks.sh`. Oba buildy korzystają z blokady work/.android-build.lock, Ninja dodatkowo z out/.lock. Podpis wyłącznie przez sign-apk-re16.py, [apksigner verify](logs/verify.txt) potwierdził v2/v3 oraz SHA-256 certyfikatu 25b90711c47a4da53101b253406d3757e59f204064d3059db9df0fbb8d3d03c4.

- [Java i ARM](logs/arm-test.log) 150/150 dla rzeczywistej klasy ZslHistory i oryginalnego qccamisp 0x40cb70 w Unicorn, lag 0–500 ms, duplikaty, remisy, przejście przez 2³². [Historia](logs/history.log) zwalnia obrazy po wyparciu, błędnej parze i wyczyszczeniu. APK nie pobiera HardwareBuffer. Odrzucenie celu sprzed początku nadpisanej historii i próg 500 ms są regułami portu.
- [Kontroler](logs/controller-test.log) wykonuje wycięte metody Java z atrapami Camera2, zegara wywołań zwrotnych i zapisu atrybutów. Obie kolejności obraz/wynik, zły czas, błysk, inny tag, wyłączony ZSL, wygaśnięcie, capture-clock, spóźniona próbka i zamknięcia. Wybrana 11, bieżąca 57. Do EXIF przeszły ET 11 ms, ISO 111 przed dotychczasowym zaokrągleniem LumiaExifIso, Flash 16, WB auto i EV 2/6. Nie mierzono pliku z rzeczywistej matrycy. [Test natywny](logs/native-test.log) uzupełnia to o ABI v10 i N6.
- [APK](logs/apk-test.log) poza manifestem, DEX, profilami ART i podpisem ma te same wpisy i zasoby co 9665. Pierwsze porównanie wymagało uwzględnienia trzech plików podpisu META-INF, po sprawdzeniu różnic MANIFEST.MF zawęziłem wyjątek do tych nazw. Domyślne 0 nie dokłada żądań RAW ani transmisji v10. Stara ścieżka używa offerRaw i formatu v1/v7. W HAL nie ogłasza się wtedy nowych kluczy w listach sesji ani zslAppState w wyniku. Sama definicja typu tagu istnieje. W9 jest zachowany. Kontrola równoważności przy 0 obejmuje bramki, kod, 167 JUnit, regresje i pakiet, bez porównania pikseli z telefonu.

## Wynik i ograniczenia

[Wdrożenie](deploy/README.md) wymaga pełnej bazy W9 po restarcie i APK 9665 W7. [Sumy bazowe](deploy/base.sha256), [zależności](deploy/prereq.sha256), [nowe SHA](deploy/new.sha256), [test wycofania](logs/transport.log). Do wdrożenia tylko trzy pliki.

```text
1215c3d4440e5731a9ba74191b929441b0b7d5ccda17e31bd2bb9bd5f5d5f114  vendor/lib/hw/camera.msm8992.so
6b642814745ed8ca6644f6a827bee978916fdac1c5aefa930ee06f71543888df  vendor/bin/talkman-icarosd
2f5a0b8779537bfbfba26f24caeba08cbf3e953e0f094f1188fcade17578893d  Aparat-Lumia-9666-w10.apk
```

**NIE 1:1 z Windows.** Próbki Camera2 co najmniej 100 ms od siebie, najwyżej dwie gotowe pary, dodatkowa próbka w toku, zwolnienie rezerwacji po 10 s i zatrzymanie próbkowania po utracie bufora (1,5 s). Progi pamięci W2 i dopasowanie N6 są zabezpieczeniami portu. W10 nie zastępuje Camera2 PhotoSequence. Wyzwalacz to System.nanoTime przy wejściu do takePicturePressed, bez niego zegar w takePicture. Tag żądania i jego obiekt wiążą rezerwację ze zdjęciem. Przy trafieniu własny ZSL ma pierwszeństwo przed arcstill. AWB i LSC obliczane z historycznego RAW, z alternatywą LSC HAL po czasie. N6 stosuje SOF-ACK, F3 lub podział ISO, a na tyle temperaturę względem czasu RAW przy sensortemp=1. Sysfs bez czasu pozostaje przybliżeniem. Data EXIF zakłada wspólną domenę zegarów. Pozostałe dane niezależne od ekspozycji, m.in. orientacja, pochodzą ze zdjęcia bieżącego. Brak gotowej pary uruchamia zwykły tor, odrzucenie w usłudze pozostawia natywny JPEG. Tylko reason=applied potwierdza użycie wyniku ARC.

[Procedura dla Opusa](deploy/PROCEDURA-TESTU.md) obejmuje stoper, ruch, ciemność, lampę, zoom, RSS i LMK. Domena czasu UNKNOWN, koszt ciągłego rozpakowania RAW, niezawodność próbkowania podczas pracy AF, pamięć gralloc, fizyczne opóźnienie i ewentualna odmowa obniżenia wersji APK pozostają do weryfikacji na telefonie. Nie wykonywano adb, fastboot, zmian jądra, commitów ani publikacji. Katalog grafu w projekt jest tylko do odczytu. Materiały Microsoftu pozostały lokalnie.

Zaktualizowano [luki 8, 25 i 26](../../neon-p3/LUKI.md#w10) i [wiersz W10 w kolejce](../../../KOLEJKA-1do1.md). Ponownie sprawdzono SHA-256 trzech plików paczki i zwolniono osiem blokad W10.

Codex (W10) · 21.12.2026

STAN ETAPU W10: zakończony offline
