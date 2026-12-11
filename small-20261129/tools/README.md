# Aparat Lumia 9651 · narzędzia testowe offline

Kopie narzędzi i ich testy są w [windows-ref-tools/](windows-ref-tools/). [Łatkę narzędzi](patches/windows-ref-tools.patch) nakłada się z katalogu `work`, a [łatkę aplikacji](patches/aparat-focus-indicator.patch) z `work/lumia-camera-app/opencamera`, w obu przypadkach z `-p1`. Obie łatki przeszły [`patch -p1 --dry-run`](checks/patches.txt). Łatka aplikacji obejmuje wyłącznie widok i stan wskaźnika ostrości oraz test jednostkowy.

## Preferencje serii A/B

- `lumia_<cam>_rich_capture=on` ustawia natywne `preference_photo_mode_hdr`. `auto` wybiera tryb standardowy z automatyczną decyzją Windows ARC, a `off` wybiera tryb standardowy z wyłączonym Rich Capture. `lumia_<cam>_hdr` przyjmujemy jako alias przełącznika. Włączenie HDR lub automatycznego Rich Capture ustawia Camera2 i Windows ARC oraz zapisuje `lumia_rich_capture` jako boolean.
- Proporcje i rozdzielczość zapisujemy w katalogu i jako `camera_resolution_<cam>` w formacie `szerokość wysokość`. `LumiaControls.onCameraOpen` oblicza ten rozmiar dla Camera1. W Camera2 rozmiar zapisuje ekran ustawień Windows, a odczytuje go `MyApplicationInterface`. Skrypt odtwarza wybór największego JPEG o zadanej proporcji i w limicie rozdzielczości. Korzysta z zapisanych `lumia_caps_<cam>` lub z list rozmiarów talkmana. Dla wymuszonego HDR uwzględnia też limit 18 MP aplikacji, żeby zachować proporcję. Tylne próby S1 z nazwą „16mp” i „8mp-dng” żądają odpowiednio JPEG 5344×3008 i JPEG 3840×2160 z DNG.
- `lumia_<cam>_flash` i `flash_value_<cam>` dostają tę samą wartość `flash_off`, `flash_auto`, `flash_on` lub `flash_torch`. W próbie Dynamic Flash skrypt zapisuje również wybór w katalogu i globalny boolean `lumia_dynamic_flash`.
- `lumia_<cam>_format` mapuje `jpeg`, `jpeg-dng` oraz `dng` na `preference_raw_no`, `preference_raw_yes` oraz `preference_raw_only`. RAW wybiera Camera2. JPEG wybiera Camera2 przy włączonym ARC, zgodnie z `LumiaControls.onSelection`.

Mapowanie opiera się na `CameraPageOverlay`, `WinSettingsActivity`, `WinSettingsModel`, `LumiaControls`, `LumiaWindowsArc` i `assets/lumia_features.json` w źródłach 9651. Listy rozmiarów porównano z archiwalnymi `lumia_caps_<cam>` w `camera-12l-20261129/flash-exp/prefs-before-1795963661.xml` i lokalnym zrzutem charakterystyk Camera2 w `camera-parity-20261113/full-plan/phone-after-break-20261114.txt`. Sprawdzono wynikowy XML oraz `--dry-run` planów S1 i final. Ustawienia zweryfikowano offline, bez uruchamiania serii na telefonie.

## Skany AF

`af_timing.py` czyta zapisany logcat w formacie `threadtime`. Czas mierzy od `ORIGINAL_AF_BEGIN` do `ORIGINAL_AF_STATE` ze stanem 4 lub 5. Liczy `ORIGINAL_LENS_ACK` występujące w tym przedziale. ACK ustawienia pozycji startowej drugiego skanu poprzedza `BEGIN` mimo tej samej sygnatury czasu. Przy urwanym skanie wynik końcowy i czas są puste, a DAC to ostatnia dostępna pozycja. Domyślnie skrypt drukuje tabelę i JSON. Opcja `--json PLIK` zapisuje JSON oddzielnie.

| Start | ACK | Końcowy DAC | Stan | Czas [ms] | Ostatni ACK / stan [klatka] |
| --- | ---: | ---: | ---: | ---: | --- |
| 11-29 15:49:01.703 | 24 | 1265 | 4 | 3482 | 63 / 63 |
| 11-29 15:49:07.884 | 37 | 1371 | 5 | 3776 | 186 / 189 |

Wyniki dla `camera-12l-20261129/flash-exp/logcat.txt` są zgodne z `camera-re2-20261129/driver/AF.md`. [Tabela](checks/af-timing.txt), [JSON](checks/af-timing.json).

## Zrzuty ekranu i wskaźnik ostrości

- `ui_compare.py` wykrył pasek Windows o wysokości 192 px (od y=2368) w `wp_ss_20261120_0015.png` i pasek gestów Androida o wysokości 56 px (od y=2504) w `android-auto-9651b.png`. Android wymaga rozpoznania środkowej pastylki i czarnego tła paska. Gdy czarne tło paska zlewa się z dużym czarnym obszarem aplikacji, skrypt przyjmuje zmierzony dla talkmana wymiar 56 px przy szerokości 1440 px. `--android-bar 56 --windows-bar 192` dało identyczny raport jak automatyka. Obie opcje przyjmują wysokość w pikselach, a wartość 0 zachowuje cały obraz. [Raport](checks/ui-compare.json), [lokalna nakładka](checks/ui-overlay.png).
- `InnerCircle` w `FocusIndicator.xaml` ma 12×12 epx, biały obrys 1 epx, promień narożników 3 epx i przezroczyste wypełnienie. Android rysował już ten kształt podczas szukania ostrości. Łatka używa tej samej geometrii po zakończeniu skanu. W trakcie szukania znacznik pulsuje zgodnie z dotychczasową animacją. Test Javy sprawdza geometrię z XAML oraz przejście od pulsowania do stałego krycia.

## Weryfikacja

- Python 3 z Pillow, 19 zaliczonych testów jednostkowych. [Wyniki](checks/python-tests.txt).
- JDK 17 i lokalna platforma Android 36. Skompilowano źródła aplikacji z nałożoną łatką, zaliczono 148 testów JUnit oraz osobny test metryki ostrości. [Wyniki](checks/java-offline.txt).
- Kompilację Javy wykonano w tymczasowej kopii pod `tools/checks/`, z istniejącym `R.jar` i lokalnymi zależnościami, według procedury z `camera-re2-20261129/ui/tests/java_offline.py`. Geometrię i animację sprawdzono jednostkowo. Wygląd łatki na urządzeniu pozostaje niezweryfikowany.

Polecenia do odtworzenia testów i raportów z katalogu `work`:

```sh
tools=small-20261129/tools
python3 -B -m unittest discover -s "$tools/windows-ref-tools/tests" -v
python3 "$tools/tests/java_offline.py"
python3 "$tools/windows-ref-tools/af_timing.py" camera-12l-20261129/flash-exp/logcat.txt \
  --json "$tools/checks/af-timing.json"
python3 "$tools/windows-ref-tools/ui_compare.py" \
  ../outputs/windows-ref-session/screens/wp_ss_20261120_0015.png \
  small-20261129/inputs/android-auto-9651b.png "$tools/checks/ui-overlay.png"
patch -p1 --dry-run < "$tools/patches/windows-ref-tools.patch"
patch -p1 --dry-run -d lumia-camera-app/opencamera < "$tools/patches/aparat-focus-indicator.patch"
```
