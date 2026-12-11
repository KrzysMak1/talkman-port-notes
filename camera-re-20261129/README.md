# Lumia 950 RM-1104 · analiza offline, 29.11.2026

Największe pozostałe różnice toru obrazu to LTM, gamma poza standardowym Auto oraz kontrast między wizjerem i ARC. W tej sesji ustalono offsety wektorów gamma w DCC dla obu aparatów i odtworzono różnicę filtrowania statycznej gamma z oryginalnego kodu ARM. W kopii Aparatu 9648 dodano brakujący ekran panoramy przed startem.

## Pliki

| Plik lub katalog | Zawartość |
|---|---|
| [gap-list.md](gap-list.md) | Priorytety toru obrazu i ekranów §7.4, dowody Windows i Androida, poprawki, ryzyka i test urządzenia. |
| [r01/README.md](r01/README.md) | ABI autotunera, DCC, NIPS, gamma statyczna i czasowa, LTM, ARC i dokładne mapy plików docelowych. |
| [r01/decode.py](r01/decode.py), [r01/replay.py](r01/replay.py) | Dekoder i porównania, wykonanie oryginalnych procedur ARM w Unicorn. |
| [r01/curves.json](r01/curves.json), [r01/curves.csv](r01/curves.csv), [r01/replay.json](r01/replay.json) | Katalog DCC, krzywe, parametry LTM i wyniki emulatora. CSV ma próbki VFE12 i LUT z makernote, pełne tablice U14 i DMI są w JSON. Matplotlib nie był dostępny w badanych lokalnych środowiskach Pythona. |
| [screens-spec-additions.md](screens-spec-additions.md) | Status §7, geometria, kolory, fonty, stany i czasy animacji. |
| [app-src/](app-src/), [app-src.patch](app-src.patch) | Kopia źródeł Open Camera z wersji 9648 i łatka na cztery pliki. Zawiera stan gotowości panoramy i przejścia z XAML. Odstęp strzałki i grubość obrysu dopasowano do zrzutu Windows. Geometria i cykl na telefonie wymagają sprawdzenia. |
| [evidence/README.md](evidence/README.md) | Indeks dowodów. Pliki JSON zawierają węzły XAML, RGB PNG, dane AVC/GOP i offsety makernote. Katalog zawiera też sumy i logi. |
| [tests/test_decode.py](tests/test_decode.py), [tests/java_offline.py](tests/java_offline.py) | Testy dekodera i reprodukowalny uruchamiacz lokalnej kompilacji/testów Javy. |

## Dziesięć najważniejszych luk i poprawki

1. **LTM.** Porównać fabryczne dane A/B na tylnym snapshot i wideo, potem przenieść funkcję siły i dobór SC do ltm44.
2. **Zastępcza gamma i tryby specjalne.** Wprowadzić Windows downsampling i selektor dla właściwych profili. W ścieżce czasowej przypiąć EV, AG/DG i wynik do zastosowanej klatki.
3. **Kontrast i ARC.** Ustalić odbiorcę LUT Y/UV podglądu. Dla zdjęcia porównać wynik ARC z tym samym RAW, ustawieniami i metadanymi klatki.
4. **Odszumianie.** Wyrównać gain ISP/sensora i temperaturę na wejściu ARC. Zmierzyć natywny CPP w wideo i wariancie zapasowym.
5. **Wyostrzanie.** Porównać MTF50 i halo przy serii ISO. Dopasować tabele i interpolację właściwego CPP po pomiarze.
6. **Auto HDR i Rich Capture.** Przekazać stan lampy i statystyki, sprawdzić plan v2 oraz liczbę i ekspozycje rzeczywistych klatek.
7. **Słabe światło.** Dodać i zmierzyć osobny przebieg LLF dla dwóch klatek, z zachowaniem podziału gain i odrzucania ruchu.
8. **AE/AWB.** Sprawdzić przejścia EV/K i AWB_LOCK z numerem klatki oraz faktycznym czasem ekspozycji i rejestrami.
9. **Wideo.** Zweryfikować Main/GOP 28 w sprzętowym koderze. Ustawić docelowy bitrate po pomiarze zwykłego 720p, 4K i slowmo w tej samej scenie.
10. **Stabilizacja.** Zmierzyć OIS/EIS, crop i opóźnienie dla wzorca ruchu, tył/przód, 1080p i 4K.

Pierwszą lukę UI, stan panoramy przed startem, uzupełniono w łatce. Pozostałe ekrany i referencje są w tabeli §7.4. [Lista luk](gap-list.md)

## R01 · udowodnione i nadal otwarte

- **Udowodnione w tym materiale** są lokalizacja wektorów AG/DG `0006:0x0F`, odtworzony wybór i downsampling wszystkich 34 statycznych przypadków Windows, konwersja 432 zapisanych próbek temporalnych WB16/VFE12, pakowanie statycznych DMI i działanie funkcji Androida na 36 wejściach. Oryginalne procedury Windows policzyły też siłę LTM, geometrię i LUT w próbach emulatora. Re-dekod 128 JPEG potwierdził wszystkie eksportowane pola gamma i kontrastu z obu makernote. Osiem profili Androida różni się od Windows w danych bazowych gamma. W dziewiątym, `ov5693_video`, surowe próbki są równe, a wyniki filtrowania się różnią.
- **Hipotezy i otwarte kwestie** to aktywna krzywa dla każdej klatki i trybu, konsument kontrastu Y/UV w torze na żywo, działanie LTM po podłączeniu do Androida, wierność wejść ARC i porównanie optyczne. Dane LTM z portu próbnego z 23.11 nie odpowiadają plikom sprawdzonym w aktualnym drzewie. [Analiza i mapowanie](r01/README.md)

## Wyniki sprawdzeń

Python **11/11**. Java **141/141** plus osobny test ostrości. JDK 17 skompilował pełne źródła Javy z kopii przy użyciu istniejących lokalnych zasobów 9648. Próba Gradle 8.13 offline zakończyła się podczas inicjalizacji blokad plików z błędem `Could not determine a usable wildcard IP for this machine`. Brak APK z tej sesji. Łatka przeszła `patch -p1 --dry-run`. Po zastosowaniu na roboczej kopii cztery pliki były bajtowo zgodne z `app-src`.

Ze ścieżki `work` dotychczasowe testy i dowody można odtworzyć poleceniami:

```bash
export PYTHONPATH="$PWD/windows-rear-camera-20261030/pythonlib"
python3 -B camera-re-20261129/r01/decode.py
python3 -B camera-re-20261129/r01/replay.py
python3 -B -m unittest discover -s camera-re-20261129/tests -p 'test_*.py' -v
python3 -B camera-re-20261129/tests/java_offline.py
python3 -B camera-re-20261129/evidence/verify_makernotes.py
python3 -B camera-re-20261129/evidence/extract_ui.py
python3 -B camera-re-20261129/evidence/measure_video.py
```

## Próba, gdy urządzenie będzie dostępne

- **R01.** Nieruchoma karta szarości, klin tonalny i kadr z oknem i ciemnym wnętrzem. Zebrać JPEG+RAW oraz krótki film, całą rozgrzewkę po starcie i skok ekspozycji. Parametry to sensor, tryb, FPS, EV, ISO, ET i temperatura; w diagnostyce klatka statystyk, indeks jasności, AG/DG sensora/ISP, stan lampy, hash zakolejkowanego LUT i numer klatki po zastosowaniu. Porównywać tył/przód, Auto/Pro/flash i tryby 4:3/16:9. Zmierzyć krzywą wyjściową, przepalenia i histerezę po przejściu między światłem i cieniem.
- **ARC, detal i kolor.** Z tej samej sceny i ekspozycji zebrać pary RAW/JPEG, pola szarości, ColorChecker dla trzech źródeł, ukośną krawędź, płaskie pole i obiekt w ruchu. W oddzielnych przebiegach porównać ARC Analyzer, fallback, HDR trzy klatki i LLF dwie klatki. Rejestrować rozdział gain, temperaturę i rzeczywisty plan ekspozycji.
- **Wideo.** Te same ujęcia 720p, 1080p/30, 4K i slowmo. Zmierzyć bitrate samej ścieżki wideo, AVC profil/level, GOP, spadki FPS, kadrowanie i opóźnienie stabilizacji przy powtarzalnym ruchu. Sprawdzić przejście pauza→wznów i wynik stereo.
- **Interfejs.** Zebrać przód i tył w Auto, przełączanie foto/wideo, licznik/pauzę, pięć pokręteł Pro, AF/zoom/timer/Poklatkowe, ustawienia PL/EN i obrót. Priorytet uzupełnienia referencji mają panorama przed startem/w trakcie/stop, FTU, ikona SD, dostęp do zajętej kamery, błąd, przycinanie w Aparacie i powrót z galerii. Porównać położenia i czasy animacji w zrzutach i nagraniach z tej samej konfiguracji.

Analizę i pliki przygotowano offline bez dostępu do urządzenia. Źródła Windows i Androida czytano lokalnie. Oryginalne drzewa oraz dane zdjęć pozostały poza katalogiem zapisów.
