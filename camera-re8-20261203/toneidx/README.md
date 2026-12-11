# Lumia 950 RM-1104 · indeks AEC Windows dla gammy i LTM

`persist.camera.talkman.wintoneidx=1` dopuszcza próbkę indeksu z kontrolera Windows w istniejących gałęziach `wingammaauto` i `winltmalgo`. W bieżącym obrazie oba odbiorniki pozostają na proxy Clark także po ustawieniu `1`. Dostępny worker wykonuje AEC NIPS, a indeks potrzebny tym dwóm odbiornikom powstaje w osobnym kontrolerze WinCore. Łata przygotowuje odbiór i sprawdzanie autentycznej próbki. Włączenie tego źródła na telefonie wymaga rzeczywistego producenta.

## PROVEN

### Producent indeksu w WinCore

Wszystkie adresy w tej tabeli dotyczą lokalnego `qccamcore8992.sys`. VA są adresami oryginalnego obrazu PE.

| VA | Offset pliku | Funkcja |
|---|---|---|
| `0x64054C / 0x640F64` | `0x22854C / 0x228F64` | `aec_process_calculate_lux_index` i zapis F32 pod `qc+0x80E0` |
| `0x647048 / 0x647544` | `0x22F048 / 0x22F544` | Wyjście kontrolera. Instrukcje `0x64710C…0x647112` przenoszą F32 do `wynik+0x0C`. |
| `0x544DD6 / 0x545382` | `0x1441D6 / 0x144782` | CAEC czyta `+0x7D4` (wynik z `+0x7C8`), obcina F32 do I32 i publikuje przez slot `+0xA0`. |
| `0x432538 / 0x432528` | `0x31938 / 0x31928` | Setter zapisuje `property+0x0C` i ustawia bit/flagę zmiany `+0x64` przy zmianie liczby całkowitej. Getter w slocie `+0x9C` zwraca I32. |
| `0x52C308 / 0x52C4E0` | `0x12B708 / 0x12B8E0` | Downsampling trzech tablic i wybór bazowej krzywej. |
| `0x526014 / 0x5265C0 / 0x5267F0` | `0x125414 / 0x1259C0 / 0x125BF0` | Siła LTM, banki LUT i geometria. |

Dla zwykłego wejścia z dodatnim celem i co najmniej jedną próbką luma:

```text
mean = max(1, F32(sum_u32(Y[0:n])) / F32(n))
base = ostatni zapis indeksu z klatki <= uint32(statsFrame - lag)
       lub bieżący indeks tabeli ekspozycji
lux = max(0, F32(base) + log10f(F32(defaultTarget) / mean) / 0x1.a4a672p-7f)
published = trunc_i32(lux)
```

- `Y` jest tablicą regionalnej luma w kodach przetworzonych przez kontroler pod `qc+0x8144`, `n` jest pod `+0x8E48`, a cel `defaultTarget` jest kodem U8 pod `+0x745`. Średnia i cel mają tę samą skalę. Mianownik ma bity `0x3C525339` (F32 `log10(1.03)`). Korekta o jeden krok odpowiada stosunkowi celu do średniej równemu 1,03. Podwojenie stosunku daje około 23,45 kroku, niezależnie od jednostek fizycznego natężenia światła. `qc+0x10` otrzymuje `trunc_u32(mean + 0.5)`.
- Indeks bieżący `qc+0x7A4` adresuje rekordy tabeli ekspozycji po 8 B pod wskaźnikiem `qc+0x2A4` (odczyt `0x644BBC…0x644BDE`). Rekord zawiera U16 gain Q8 pod `+0` i U32 linii sensora pod `+4`. Przypisanie gain potwierdza mnożnik `1/256` pod `0x644EC0`. Zainicjowanie stanu przy ujemnym indeksie odczytuje nastawę startową z Chromatix.
- `0x648778` (plik `0x230778`) ładuje cel z Chromatix `+0xC07C`, licznik wierszy z `+0x7E2E`, indeks startowy z `+0xC088` i kopiuje rekord wraz z tabelą z `+0x7E2C`. W obu oryginalnych sterownikach sensorów baza pliku Chromatix jest pod `0x502F8`. Replay potwierdza cel 50, 394 wiersze i start 290 w obu. Dane wierszy od `+0x7E38` są identyczne dla obu sensorów Windows. Pierwszy wiersz to (256 Q8, 1 linia), ostatni (12800 Q8, 2116 linii). Porównanie całych 8 B na tym samym indeksie w Clark dało 0/394 dla obu `snapshot`, 250/394 dla tylnego `default_video` i 394/394 dla przedniego `video`. Identyczne wiersze przedniego wideo rozstrzygają zawartość tabeli. Pozostaje odrębna kwestia stanu kontrolera i dopasowania klatki.
- Historia ma 10 wpisów po 16 B. Każdy zaczyna się znacznikiem klatki pod `+0x18+16*i` i indeksem pod `+0x1C+16*i`. Writer `0x6447F4` (plik `0x22C7F4`) bierze znacznik z `+0x8998`, zapisuje także zmianę indeksu i aktualizuje kursor oraz licznik pod `+0xB8/+0xBA`. Inicjalizacja `0x648E9E` (plik `0x230E9E`) ustawia opóźnienie `+0xBC` na 3 klatki. Wyszukiwanie biegnie wstecz od kursora. Porównanie znaczników jest bez znaku i uwzględnia równość. Przy braku dopasowania działa bieżący indeks. Po 13 zapisach oryginalnym writerem replay dla klatki 100 i opóźnienia 3 wybrał indeks z klatki 97.
- Dla LTM CAEC publikuje także pod `0x544E12…0x544E4A` `trunc_i32(gain * 256)` z F32 pod `+0x804`. W gałęzi od `0x545382` analogiczna publikacja bierze gain z `+0x860`. Bieżące ustawienie Q8 odczytuje slot `+0x3C`. Licznik i zbieżność publikuje `0x544F6E…0x544F80` z `CAEC+0x117C/+0x1178`; LTM czyta je przez slot `+0`.
- Bazowa gamma przy `raw+0x4204=0` używa jednej osi indeksu. Do 118 wybiera slot 2, dla 119–156 interpoluje 2→0, dla 157–354 wybiera 0, dla 355–393 interpoluje 0→1, od 394 wybiera 1. Selektor nie ma progów zależnych od kierunku. Retencję w tym torze daje dobór historycznego indeksu AEC i obcięcie do liczby całkowitej. Dla niezerowego `raw+0x4204` istnieje osobna gałąź gain. Temporalna gamma NIPS jest osobnym algorytmem z własną historią, z pierwszeństwem w porcie. Zob. [R01](../../camera-re-20261129/r01/README.md).
- W sprawdzonych rekordach LTM oś gain ma węzły `461/256` i `4096/256`, a oś bezwzględnej różnicy indeksów ma węzły 5 i 20. Siła to `GTS/256 * min(max(0,(16-gain)/(16-461/256)), f_delta)`. `f_delta` wynosi 1 do różnicy 5, maleje liniowo do 0 przy 20 i pozostaje zerem dalej. Gdy poprzedni I32 jest ≤0, `f_delta=1`. Od 20. pozycji licznika i przy braku zbieżności kod miesza 0,1 siły bieżącej z 0,9 poprzedniej. GTS A/B to 256/320. Zmiana siły skaluje MC i SS. SC jest tablicą stałą Windows z offsetu pliku `0x1DC748`.

### Dostępność w Androidzie

`windows_aec/original_aec_engine.h` uruchamia AEC NIPS (`0x488524 → 0x4891B0`) i zwraca `original_AE[116]`, `original_WB[112]` oraz pola transportowe opisane w `aec_protocol.h`.

- `original_WB+0x48` jest `LuxLevelFloat` z AWB. W oryginale `0x4995B4` (plik `0x989B4`) kopiuje go z wyniku AWB `+0x40`. `0x48EFA4` (plik `0x8E3A4`) zaokrągla go przez `+0.5` i obcięcie do pola `CResults+0x1930` (AE20). AWB liczy go z histogramu oraz gain i czasu, z uwzględnieniem przysłony. [Analiza producenta AWB](../../camera-windows-ae-awb-20261107/CONTINUATION.md).
- `original_AE+0x3C` zapisuje `0x48AB12` (plik `0x89F12`) z `[r7]`, w ścieżce NIPS. Flaga `original_AE+0x3A` opisuje zbieżność tej ścieżki. Protokół przekazuje gain i czas NIPS, a żądanie zawiera BG/BHIST i program ekspozycji. W żadnym z tych pól nie jest przekazywany stan tabeli ekspozycji WinCore, jej numeracja, regionalna luma po przetworzeniu przez ten kontroler ani jego historia.
- Różnicę potwierdza replay żądań archiwalnych w `tools/replay.py`: porównuje odpowiedź z workera i obserwuje zapis pól AWB, NIPS i AE20. Osobna próba publikuje indeks przez oryginalną ścieżkę WinCore i odbiera go oryginalnymi getterami w gamma/LTM. [Wyniki replayu](evidence/replay.json).

## INFERRED · warunki wdrożenia

Prawdziwy producent wymaga wejścia i stanu oryginalnego kontrolera Qualcomm WinCore lub ich odtworzenia z udowodnioną zgodnością. BG/BHIST i program sensora to część wejścia. Sam gain lub czas nie identyfikuje wiersza tabeli strojonej według profilu i trybu. Przeliczenie fizycznego luksu AWB na tę oś byłoby dodatkowym przybliżeniem. Nie ma łaty do `windows_aec/`.

Okno 250 ms, porównanie sesji i SOF oraz utrzymanie istniejącego sprawdzenia gain kontrolują dopasowanie po stronie Androida. Różne granice SOF/program/IRQ i fizyczne zastosowanie LUT pozostają do pomiaru. Dopóki mapa klatek nie jest udowodniona, publikacja wartości do odbiorników pozostaje zadaniem integracji producenta. Replay syntetyczny potwierdza zakres instrukcji i danych opisanych wyżej. Obraz optyczny wykracza poza ten dowód.

## Łata i weryfikacja offline

[01-wintoneidx-consumers.patch](patches/01-wintoneidx-consumers.patch) zmienia pięć plików pod `windows_gamma/`. Źródła są w [src](src/). Wartość domyślna `wintoneidx` jest wyłączona. Łata szuka opcjonalnego eksportu `talkman_windows_aec_tone_sample_v1` w już załadowanym `libtalkman_windows_af.so`. Sprawdza profil, sesję, SOF zdarzenia, numer klatki źródła, generację, zakres danych i czas. Przy braku próbki albo jej odrzuceniu wraca do dotychczasowego proxy. Gamma zachowuje pierwszeństwo poprawnej krzywej NIPS, a w gałęzi bazowej jawnego `wingammabase`. LTM zachowuje własną historię proxy również podczas używania Windows. Ważność próbki Windows sprawdza ponownie przy kolejce DMI. Powtórzonej odpowiedzi z tej samej klatki źródłowej nie filtruje drugi raz. Utrata próbki i zmiana generacji rozpoczynają historię Windows od nowa.

Gałęzie re4 wymagają opcjonalnych hooków w Gamma44 i LTM44 oraz odpowiedniego dawcy Chromatix `winltm` dla tyłu. Sumy SHA-256 bieżących prebuiltów odpowiadają wejściom [generatora re4](../../camera-re4-20261130/tone/tools/build_isp_hooks.py). W obrazie testowym użyj wariantów z [re4/build/isp](../../camera-re4-20261130/tone/build/isp/) wraz z mostem z tej łaty. Zakres LTM obejmuje w rozpoznawanych ustawieniach tyłu `snapshot` i `default_video`. Istniejące pliki dostawcy i recepta obrazu są poza zakresem łaty.

```bash
D=camera-re8-20261203/toneidx
bash "$D/tests/native.sh"
patch -p1 --dry-run --fuzz=0 < "$D/patches/01-wintoneidx-consumers.patch"
```

- Unicorn wykonał zapis `qc+0x80E0 → CAEC+0x7D4 → property+0x0C` i odebrał wynik oryginalnym getterem. Macierz obejmuje oba sensory, ustalone poziomy, oba blendy, korektę luma, ustawione opóźnienie i zawinięcie kursora historii, brak pasującej historii, progi gain, różnice indeksu i zbieżność. Gamma bazowa zgadza się w 136 porównaniach po 1536 B (208 896 B), a format spakowany przez `0x52C77C` w kolejnych 417 792 B z referencją pakowania R01. LTM zgadza się w 102 słowach F32 siły i 78 336 B MC/SC/SS przy wagach A 1/0,5/0. Osobna próba wykonała geometrię `0x5267F0`. Sprawdzono ponownie 34 referencje gammy bazowej i 432 temporalnej z re4. [Replay](evidence/replay.json).
- Replay AEC NIPS objął cztery archiwalne żądania na sensor. Zgodne jest 8 × 244 B pól odpowiedzi. Żadne z tych wykonań nie weszło do `0x64054C`, `0x647544`, `0x544DD6`, `0x545382` ani `0x432538`. AE20 w każdym przypadku odpowiada zaokrąglonemu polu WB. [Ślady zapisów](evidence/replay.json).
- Skompilowano trzy jednostki C dla ARM32 i uruchomiono testy hostowe walidacji oraz załadowania opcjonalnego eksportu. Test z zamockowanym eksportem obejmuje właściwość pustą, wartość inną niż `1`, brak biblioteki i symbolu, błąd producenta, niedopasowany SOF i poprawny odbiór. Łata przeszła próbę z zerowym fuzzem na bieżącym drzewie. Po nałożeniu na lokalne kopie wszystkie pięć plików zgadza się z `src/`. [Testy](evidence/test-results.txt) · [Próba łaty](evidence/patch-check.txt).

## Próba na telefonie po wgraniu

Poniższe polecenia są planem dla właściciela. W tej sesji wykonano wyłącznie próby offline. Na telefonie wybierz folder **DCIM/LumiaCameraTest** przed otwarciem pierwszej sceny i sprawdź go po zmianie kamery. Wszystkie próbne JPEG i MP4 zapisuj tam. Ustaw statyw, zoom 1×, AE Auto, AWB Auto, EV 0, lampa i Rich wyłączone. Aparat ma zapisywać JPEG bez ARC, żeby osobny tor JPEG nie maskował różnic. Zapisz wersję obrazu i aplikacji oraz SHA-256 aktywnych bibliotek.

```bash
D=camera-re8-20261203/toneidx
PY=windows-ref-tools/venv/bin/python
adb -s <SERIAL> root
adb -s <SERIAL> wait-for-device
adb -s <SERIAL> shell 'getprop ro.product.device; getprop ro.build.fingerprint; id -u'
adb -s <SERIAL> shell 'test ! -L /sdcard/DCIM && test ! -L /sdcard/DCIM/LumiaCameraTest && mkdir -p /sdcard/DCIM/LumiaCameraTest'
adb -s <SERIAL> shell 'sha256sum /vendor/lib/libmmcamera_isp_gamma44.so /vendor/lib/libmmcamera_isp_ltm44.so /vendor/lib/libtalkman_windows_gamma.so /vendor/lib/libtalkman_windows_af.so'
"$PY" -B "$D/tools/ab_toneidx.py" plan tone
"$PY" -B "$D/tools/ab_toneidx.py" run tone --case rampa-0-jpg --variant B --variant A1 --count 1
"$PY" -B "$D/tools/ab_toneidx.py" run tone --case rampa-0-jpg --case rampa-1-jpg \
  --case rampa-0-mp4 --case rampa-1-mp4 --case skok-tyl --variant B --variant A1
"$PY" -B "$D/tools/ab_toneidx.py" run tone --case rampa-0-jpg \
  --variant G137 --variant G374 --variant NOAEC --variant NIPS --variant ACK --count 1
```

Wrapper używa hostowego [ab_kit.py](../../camera-re7-20261203/abkit/ab_kit.py). Zapisuje sesje w `toneidx/runs/`. Macierz A/B/A1 ustawia odpowiednio `persist.camera.talkman.wintoneidx` na `0/1/0`; wszystkie pozostałe właściwości w tych fazach są identyczne. Zestaw restartuje `qcamerasvr` między fazami i przywraca właściwości oraz preferencje. Po przerwaniu przywracania użyj `"$PY" -B "$D/tools/ab_toneidx.py" restore "$SESSION"`, gdzie `SESSION` to katalog wypisany przez zestaw. Wideo ustaw w UI na 1080p30 i potwierdź parametry pliku przed porównaniem.

| Próba | Scena i kryterium |
|---|---|
| Rampa obu kamer | Klin szarości, ciemne wnętrze z fakturą, jasne okno. Pięć kroków światła w obu kierunkach, 3 s na krok. W JPEG zrób po jednym ujęciu na ustalonym poziomie, w MP4 nagraj obie rampy w jednym klipie. Szukaj przedziałów 118–157 i 354–394. Przedział poza osiągniętym zakresem oznacz jako nieprzetestowany. Porównaj `DMI_FNV` przy tym samym profilu i indeksie. |
| Skoki tył | Zasłoń okno na 1 s, odsłoń na 3 s. Powtórz 10 razy. Zbierz serię po rozruchu, przy gain w pobliżu 461 i 4096 Q8 oraz przy zbieżności 0 i 1. Porównaj `strength` ze wzorem i historią. Szukaj pompowania po przejściu oraz różnic w czasie ustalenia jasności. |
| Fallback i priorytety | Na bieżącym obrazie oczekuj `indexSource=clark` także w B, przy widocznym `ORIGINAL_AEC_APPLIED`. `NOAEC` sprawdza powrót do natywnej ekspozycji i proxy Clark. `G137/G374` sprawdzają selektor z jawnym indeksem i markerem `WINDOWS_BASE_GAMMA fixtureIndex=…`. W `NIPS` świeży `CONSUMED_ORIGINAL_GAMMA` ma pierwszeństwo. |
| Próby poza zwykłym Auto | Otwórz/zamknij oba wizjery trzy razy, przejdź tył → przód → tył, foto → film → foto. Powtórz przy EV +1 i −1, ręcznym ISO/czasie, zablokowanym AE i LED Auto w słabym świetle. Sprawdź zmianę sesji i utratę próbek. W trybach odrzuconych przez istniejące bramki nie powinno być nowej podmiany. |
| Obraz z przyszłym producentem | W B oczekuj `indexSource=windows` i niezerowego `windowsSourceFrame` dopasowanego do producenta tej samej sesji oraz zatwierdzonego zdarzenia SOF. Po utracie próbki sprawdź `indexSource=clark`, a po zmianie sesji brak użycia starej odpowiedzi. W `ACK` użyj `ISP_FRAME_EVENT` oraz timestampów CaptureResult i jasności po skoku światła. Sama kolejka nie potwierdza zastosowania LUT na fizycznej klatce. |

Ciągły log uruchom przed otwarciem wizjera. Zatrzymaj po ostatniej fazie. Zestaw zapisuje też log każdego przebiegu.

```bash
adb -s <SERIAL> logcat -T 1 -v threadtime -b main -b system -b crash > "$D/logcat-telefon.txt"
rg 'LumiaABKit|WINDOWS_BASE_GAMMA|WINDOWS_LTM_DMI|CONSUMED_ORIGINAL_GAMMA|GAMMA_DECLINED|ORIGINAL_AEC_APPLIED|NATIVE_AEC_SOF|ISP_FRAME_EVENT|Fatal signal|cannot locate symbol' "$D/logcat-telefon.txt"
```

Porównaj mediany EV z tych samych pól szarego klina, rozrzut A/A1 oraz jasność pól w kolejnych klatkach. W B bez producenta różnica optyczna powinna mieścić się w rozrzucie powtórzeń. Brak `WINDOWS_BASE_GAMMA_AUTO` albo `WINDOWS_LTM_DMI` oznacza brak pokrycia danego konsumenta lub profilu. Przy braku obrazu, błędach ISP lub restarcie demona zakończ serię i przywróć ustawienia z dziennika.
