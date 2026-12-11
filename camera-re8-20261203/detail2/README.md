# Lumia 950 RM-1104 · ASF i WNR dla ROM-u v21

[Łata `01-cpp-fit-v21.patch`](patches/01-cpp-fit-v21.patch) dodaje wariant laboratoryjny dla tylnego IMX230 na podstawie dopasowania syntetycznego. Wariant `2` poprawił zgodność MTF50 w modelach natywnego still i standardowego wideo przy wszystkich siedmiu ISO. Model still nadal daje za małą obwódkę, a model `fullres_vf` ma większy błąd MTF50 od wariantu `1` przy ISO 400–3200. Dokładne odwzorowanie sprzętowego CPP i odpowiedzi pikselowej BM3D nadal jest otwarte. Telefon użytkownika jest na v19. Bazą łaty jest aktualne drzewo v20, a docelowym obrazem v21.

| Właściwość | `0` lub brak | `1` | `2` |
| --- | --- | --- | --- |
| `persist.camera.talkman.winasf` | Fabryczny profil Clark | Strojenie re4 | Dopasowane wiersze kerneli i krzywe ASF |
| `persist.camera.talkman.winwnr` | Fabryczny profil Clark | Strojenie re4 | Dopasowany profil Y i współczynniki mieszania WNR |

Każda właściwość działa niezależnie i jest domyślnie wyłączona. Dostawca stosuje ją przy pierwszym `load_chromatix` w procesie `qcamerasvr`. Zmiana trybu wymaga ponownego uruchomienia usługi. Łata zawiera jeden [plik źródłowy](src/android-19/vendor/msft/talkman/talkman_cpp_chromatix.c). Tabele zawierają indeksy i współczynniki do własnych profili Clark. Prywatne binaria, dane kalibracyjne i obrazy Windows służą wyłącznie jako lokalne wejścia narzędzi.

## PROVEN

- **WinCore.** Oryginalny `qccamcore8992.sys` wybiera konfigurację ASF w `0x508B0C` (plik `0x107F0C`), wylicza mnożnik skalera w `0x5085F0` (`0x1079F0`) i pakuje ASF w `0x5091BC` (`0x1085BC`). Model sprawdza po 100 współczynników U10 względem bufora z wcześniejszego etapu kodu. WNR odtwarza `0x506DD4` (`0x1061D4`) i `0x5062C4` (`0x1056C4`). 100 B WNR zgadza się między wejściowymi typami wyjść 1, 2 i 3 dla użytych wektorów. Replay korzysta z bloku sensora od pliku `0x47AA8` i syntetycznych usług dostawcy. Poprzedni replay porównywał 13 896 B kopii konfiguracji i wskazał zwykłą gałąź programowania w Preview, Update, Snapshot i Offline. [Replay](tools/replay_registers.py) · [Dowody re4](../../camera-re4-20261130/detail/README.md)
- **Icaros CPU Sharpen.** Oryginalny preparator `Icaros.dll` `0x1010C8B0` (plik `0x10BCB0`) dostarcza wagi, progi i limit. Wrapper `0x1010C808` (`0x10BC08`) uruchamia obliczenia linii przez `0x1010C9F8` i `0x1010CB2C`. Dwa przebiegi testów porównały łącznie 516 096 równych bajtów luminancji U16 przy 12-bitowym zakresie. Krawędzie i testy losowe używały wejść o szerokości podzielnej przez 16 z jawnym pionowym odbiciem. Wrapper kopiuje dodatkowe `width` bajtów z linii środkowej, co sprawdzono na wzorcu niezerowym. Porównanie dotyczy pikseli Sharpen przed dalszymi operacjami ARC. [Model i harness](tools/icaros_stages.py) · [Test pikseli](evidence/icaros-pixels.log) · [Test krawędzi](evidence/residuals.json)
- **Icaros GPU i konfiguracja NR.** Unicorn uruchamia `0x1015F3CC` (`0x15E7CC`) i przechwytuje pięć stałych Sharpen z `0x10181A5C`. Shadery dwóch przebiegów są w pliku pod `0x2985D8` i `0x298CF8`. Stałe WhiteNoise dla shadera przy `0x296478` pochodzą z `0x10149618` (`0x148A18`). Dodatkowo odtworzono parametry z `0x100CEBC4`, `0x100CEE5C` i `0x100CF448`, odpowiednio z pliku `0xCDFC4`, `0xCE25C` i `0xCE848`. Źródłowe wywołanie konfiguratora BM3D `0x10187016` (`0x186416`) podaje osobny DG ISP. Lokalny test re4 porównał 108 288 B konfiguracji BM3D. W `build/icaros-nr-xrefs.txt` są odwołania do metod `ImplApplySettings` klas CPU BM3D i ChromaNoiseFilter oraz metod GPU ChromaNoiseFilter. [WhiteNoise](evidence/gpu-whitenoise.json) · [ABI argumentów Icaros](../../camera-parity-20261113/gamma/icaros-detail-input-ABI.json)
- **Clark.** Oryginalny `libmmcamera2_cpp_module.so` wykonuje `0x157F0` (ASF), `0x17F34` (WNR), `0x18670` (przygotowanie parametrów), `0x12030` (BF) i `0x1B590` (pakiet 1.8). W ELF adresy tych funkcji odpowiadają ich offsetom pliku. Replay daje 1 976 B pakietu z syntetyczną geometrią, ostrością jednostkową, bez stripów i wywołań sterownika. Dla ASF odczytuje cztery grupy pakowanych taps od `0x650`, LUT od `0x12C/0x22C` i parę S9 od `0x63C`. WNR odczytuje trzy grupy pasm od `0x558+n·0x54`. Zmiana `chromatix` `WNR row+0xB0` zmienia dolne 5 bitów słowa przy `packet+0x568` dla Y. Zmiana `row+0x20` zmienia próg i skalę pierwszego pasma Y. To zakres dowodu programowania. [Replay Clark](tools/replay_registers.py) · [Macierz porównań ARM32](evidence/provider.log)
- **Kompatybilność.** Dla 12 dostawców ARM32 tryb `0` i wartości nieobsługiwane zwracają po 34 892 B identycznych z fabrycznym dawcą. `1` zwraca bajty identyczne z aktualnym v20 przy samym ASF, samym WNR i obu naraz. Porównanie `2` sprawdza niezależność pól i deterministyczne pakiety przy gainach 0,5×, kotwicach, wartościach pośrednich i 90×. Dla `snapshot`, `video` i `fullres_vf` dane z dostawcy ARM32 porównano również bajt w bajt z implementacją Pythona używaną w optymalizacji. [Kompilacja](evidence/native.log) · [Test dostawców](evidence/provider.log) · [Dry-run i porównanie kopii](evidence/patch-check.txt)

## INFERRED

- **Domena obrazu.** Celem ASF dla `snapshot` jest odtworzony CPU Sharpen Icaros na syntetycznej luminancji. Celem dla `video` i `fullres_vf` jest gałąź WinCore ASF z jednostkową ostrością i skalą. Oba cele dostają taki sam sygnał wejściowy jak odpowiadający im model Clark. Icaros GPU Sharpen modeluje sumy 3×3/5×5, miękkie progowanie i klipowanie Lab-L przy próbkach odległych o texel. Różnica CPU–GPU na scenach testowych wynosi do 1,26 kodu w skali 0–255. To porównanie modelu GPU z replayem CPU. Precyzja tekstur, FMA, kolejność i aktywacja wariantów GPU w rzeczywistym trybie aparatu wymagają przechwycenia.
- **Domena CPP.** ASF rozwija ćwiartki do symetrycznych 9×9, zeruje DC przez korektę środka i łączy odpowiedzi kierunkowe. Stosuje zdekodowane LUT, zaokrągla korektę i ogranicza ją clampem. WNR modeluje cztery nieredukowane pasma z filtrem `[1 2 1]/4` o krokach 1/2/4/8, wagą bilateralną i ograniczeniem korekty zależnym od progu. Rozwinięcie kerneli, faza, punkt binarny, odpowiedź LUT, falki i porządek etapów CPP wymagają porównania z buforem sprzętu. Model mierzy oba filtry osobno. TNR, prescaler BF, JPEG, ekran i optyka nie wchodzą do wyniku.
- **Odszumianie still.** Dla `winwnr=2` referencją jest przestrzenny WinCore WNR, także przy profilu `snapshot`. WhiteNoise Icaros ma dodatkowy model shaderowy oparty na kierunkowym sumowaniu par z wagami liczonymi z dalszych próbek. Jego transfer szumu jest osobno w `gpu-whitenoise.json`. Konfiguracja BM3D i odwołania do klas dają punkt wejścia do kolejnego replayu. Brakuje wykonania pikselowego BM3D/ChromaNoiseFilter i danych pośrednich z aktywnych trybów Windows, więc dopasowanie WNR nie obejmuje odpowiedzi tych etapów. [Transfer WhiteNoise](evidence/gpu-whitenoise.json) · [Stan wcześniejszego uruchomienia ARC](../../camera-parity-20261113/full-plan/progress.md)
- **Gain.** Clark czyta AEC `real_gain` przed podziałem. Używa kotwic 1/2/4/8/32/64×, z bazą ISO 50. ISO 800 stanowi próbę interpolacji. W referencji WinCore przyjmuję gain sensora ograniczony do 8×, Unity zoom i indeks ekspozycji 256. Syntetyczny still Icaros ma AG do 8×, założony DG sensora 1× i resztę jako DG ISP. Dla pojedynczego wejścia DG preparatora Sharpen składam DG ISP z DG sensora, zgodnie z wektorami S1. Temperatura 38°C, czas 15 ms, flaga pedestału i złożoność 0 to wejścia do próby. Przypisanie AG/DG do ramki klienta Windows pozostaje do rozstrzygnięcia. Dla ISO 3200 podanie WinCore 64× zamiast 8× zmieniło przykładowe `σwy/σwe` Y z 0,976 na 0,921 i MTF50 z 0,240 na 0,233 cyklu/px. [Wrażliwość na gain](evidence/gain-sensitivity.json)
- **Dopasowanie.** ASF przeszukuje cztery wiersze kerneli z danego Clark, osiem wzmocnień LUT i sześć skal osi LUT. Clamp to ±52. Kandydatów porządkuje błąd pikselowy, po czym ocenia MTF50, dodatni i ujemny pik oraz zasięg halo. WNR przeszukuje dziesięć skal profilu Y i 16 skwantowanych nastaw blend dla każdego pasma, z oryginalnym generatorem rejestrów przy każdej kotwicy. Cb/Cr dziedziczą wartości własnego profilu, a ich pozycje w czasie podążają za nowymi triggerami. Strojenie korzysta z osobnych dawców `snapshot`, `video` i `fullres_vf`, ponieważ `fullres_vf` korzysta z payloadu snapshot i skale `video` dały błędny transfer przy takiej bazie. Rodziny night, liveshot, iHDR, 4K i HFR dziedziczą tabele swojej roli. Pomiar odpowiedzi wykonano na trzech nazwanych profilach. [Parametry](evidence/fit.json) · [Kod dopasowania](tools/fit.py)

## Błąd na osobnych scenach syntetycznych

Każda komórka pokazuje MAE dla `1 → 2`. MTF50 w cyklach na piksel. Overshoot i undershoot w punktach procentowych skoku. Halo to średnia liczba pikseli na wiersz zajętych przez obie obwódki powyżej 0,5% skoku. Krawędzie walidacyjne mają nachylenie 4,5–6,5°, trzy kontrasty i dwie orientacje. WNR Y to błąd `100·σwy/σwe` w punktach procentowych na dwóch płaskich polach z niezależnym losowaniem, przy wejściowym `σ=1,7√gain` i `3,2√gain` w kodach 8-bit. Dane maszynowe zawierają warunek `0`, błędy ze znakiem i transfer Y/Cb/Cr w trzech pasmach widma. [Wszystkie wyniki](evidence/residuals.json)

| ISO | Profil | MTF50 | Overshoot | Undershoot | Halo | WNR Y |
| ---: | --- | ---: | ---: | ---: | ---: | ---: |
| 50 | `snapshot` | 0.065 → 0.028 | 1.96 → 2.63 | 1.03 → 2.02 | 2.98 → 3.22 | 1.60 → 0.02 |
| 50 | `video` | 0.025 → 0.004 | 2.33 → 0.31 | 1.96 → 0.24 | 1.96 → 0.41 | 3.93 → 1.33 |
| 50 | `fullres_vf` | 0.072 → 0.050 | 5.80 → 5.62 | 3.96 → 4.10 | 4.74 → 4.73 | 1.60 → 0.02 |
| 100 | `snapshot` | 0.058 → 0.017 | 1.75 → 2.31 | 0.66 → 2.20 | 2.46 → 2.90 | 0.95 → 0.04 |
| 100 | `video` | 0.020 → 0.001 | 2.71 → 0.27 | 2.44 → 0.49 | 2.36 → 0.42 | 3.38 → 1.88 |
| 100 | `fullres_vf` | 0.056 → 0.013 | 4.74 → 5.08 | 3.51 → 4.66 | 4.31 → 4.66 | 0.95 → 0.04 |
| 200 | `snapshot` | 0.056 → 0.012 | 1.50 → 1.84 | 0.61 → 1.85 | 1.85 → 2.23 | 1.31 → 0.28 |
| 200 | `video` | 0.012 → 0.004 | 2.13 → 0.78 | 1.72 → 0.51 | 1.78 → 0.31 | 3.35 → 1.27 |
| 200 | `fullres_vf` | 0.053 → 0.011 | 4.33 → 4.42 | 2.95 → 3.88 | 3.40 → 3.65 | 1.31 → 0.28 |
| 400 | `snapshot` | 0.056 → 0.013 | 1.44 → 1.91 | 0.55 → 1.91 | 1.85 → 2.28 | 1.52 → 0.15 |
| 400 | `video` | 0.026 → 0.003 | 2.85 → 0.78 | 2.69 → 0.82 | 2.08 → 0.46 | 3.36 → 1.83 |
| 400 | `fullres_vf` | 0.010 → 0.019 | 4.07 → 4.07 | 3.74 → 3.74 | 2.89 → 2.89 | 1.52 → 0.15 |
| 800 | `snapshot` | 0.055 → 0.016 | 1.27 → 1.96 | 0.47 → 1.93 | 1.76 → 2.26 | 1.24 → 0.09 |
| 800 | `video` | 0.028 → 0.003 | 3.28 → 0.78 | 3.01 → 0.82 | 2.22 → 0.46 | 2.37 → 1.75 |
| 800 | `fullres_vf` | 0.009 → 0.019 | 4.07 → 4.07 | 3.74 → 3.74 | 2.89 → 2.89 | 1.24 → 0.09 |
| 1600 | `snapshot` | 0.056 → 0.013 | 1.07 → 1.58 | 0.30 → 1.58 | 1.00 → 1.44 | 0.78 → 0.07 |
| 1600 | `video` | 0.034 → 0.003 | 3.65 → 0.78 | 3.39 → 0.82 | 2.53 → 0.46 | 1.41 → 1.30 |
| 1600 | `fullres_vf` | 0.015 → 0.019 | 4.07 → 4.07 | 3.74 → 3.74 | 2.89 → 2.89 | 0.78 → 0.07 |
| 3200 | `snapshot` | 0.048 → 0.021 | 0.50 → 1.18 | 0.44 → 1.13 | 0.67 → 1.15 | 0.36 → 0.03 |
| 3200 | `video` | 0.035 → 0.003 | 3.82 → 0.78 | 3.49 → 0.82 | 2.65 → 0.46 | 0.70 → 0.66 |
| 3200 | `fullres_vf` | 0.020 → 0.043 | 4.07 → 4.07 | 3.74 → 3.67 | 2.89 → 2.88 | 0.36 → 0.03 |

ASF still osiągnął mniejszy błąd MTF50 kosztem większej różnicy obwódek. Wideo zmniejszyło wszystkie cztery błędy ASF względem `1`. W `fullres_vf` wypadkowe obwódki pozostają wyraźnie słabsze od modelu WinCore. Część współczynników WNR `video` dochodzi do górnej granicy siatki dopasowania. Weryfikuj zachowanie drobnej faktury i pasm szumu obok MTF50. Zmiana kernela między kotwicami może być widoczna przy rampie AE. Osobno obserwuj skaler, aktywność TNR i zbieżność ekspozycji. Odczyt lub zastosowanie tablicy przy danej wartości właściwości sprawdzaj w logu CPP.

## Odtworzenie offline

```bash
D=camera-re8-20261203/detail2
PY=windows-ref-tools/venv/bin/python
bash "$D/tests/native.sh" --baseline
"$PY" -B "$D/tools/fit.py" fit
"$PY" -B "$D/tools/render_tables.py"
bash "$D/tests/native.sh"
"$PY" -B "$D/tests/check_icaros_pixels.py"
"$PY" -B "$D/tests/check_gpu_noise.py"
"$PY" -B "$D/tools/fit.py" evaluate
"$PY" -B "$D/tests/check_provider.py"
patch -p1 --dry-run --fuzz=0 < "$D/patches/01-cpp-fit-v21.patch"
```

Kompilacja `--baseline` korzysta z aktualnego drzewa v20 przed zastosowaniem łaty. Skrypt używa clang, Bionic i stubów VNDK z drzewa, kompilując pojedyncze źródła. Wyniki w `build/` i `evidence/` powstają lokalnie. Bieżące próby wykonano bez pełnej kompilacji Androida i bez telefonu.

## Próba na telefonie po wgraniu v21

Przygotuj statyw, pojedynczą krawędź ortogonalnie w obu położeniach około 5° względem pionu lub poziomu, drobny druk, tkaninę i dużą matową szarą kartę. Zablokuj WB i ostrość i dla każdego ISO dobierz czas oraz światło dające podobny poziom szarego pola. Utrzymuj te same ustawienia między fazami danego ISO. Wyłącz błysk, HDR, Rich Capture i DNG w głównej serii. Utrzymaj te same ustawienia OIS/EIS, TNR, tonu, gain split i temperatury. Wszystkie pliki próbne zapisuj wyłącznie w `DCIM/LumiaCameraTest`. Sceny wizjera zestaw A/B zapisuje przez `exec-out` bez pliku na telefonie.

```bash
D=camera-re8-20261203/detail2
PY=windows-ref-tools/venv/bin/python
"$PY" -B "$D/tools/phone_ab.py" plan cpp
adb -s <SERIAL> root
adb -s <SERIAL> wait-for-device
adb -s <SERIAL> shell getprop ro.product.device
adb -s <SERIAL> shell 'test ! -L /sdcard/DCIM && test ! -L /sdcard/DCIM/LumiaCameraTest && mkdir -p /sdcard/DCIM/LumiaCameraTest'
"$PY" -B "$D/tools/phone_ab.py" run cpp --case iso50-4x3 --variant BOTH2 --count 1
```

Po potwierdzeniu `talkman`, zapisu i restartu `qcamerasvr` wykonaj pięć zdjęć na komórkę. Wrapper używa istniejącego `ab_kit.py` i dodaje fazy `ASF2` (`2/0`), `WNR2` (`0/2`), `BOTH2` (`2/2`) i `ARC_CPP2`. Oryginalne `ASF`, `WNR`, `BOTH` oznaczają te same kombinacje dla `1`, a `A` i `A1` oznaczają `0/0`. Przy każdej fazie potwierdź tryb, położenie wzorców i folder w UI.

```bash
# Natywny JPEG, oba kadry i wszystkie ISO. Wzorzec obróć o 90° na drugi przebieg.
args=()
for iso in 50 100 200 400 800 1600 3200; do
  args+=(--case "iso$iso-4x3" --case "iso$iso-16x9")
done
"$PY" -B "$D/tools/phone_ab.py" run cpp "${args[@]}" \
  --variant ASF --variant ASF2 --variant WNR --variant WNR2 \
  --variant BOTH --variant BOTH2 --variant A1

# Wizjer, skok światła, zoom i wideo. Trzy filmy na wariant wg macierzy.
"$PY" -B "$D/tools/phone_ab.py" run cpp --case auto --case zoom2 \
  --case film-720p30 --case film-1080p30 --case film-4K30 \
  --variant BOTH --variant BOTH2 --variant A1

# Kontrole ścieżki ARC i przedniej kamery.
"$PY" -B "$D/tools/phone_ab.py" run cpp --case iso400-4x3 \
  --variant ARC --variant ARC_CPP --variant ARC_CPP2
"$PY" -B "$D/tools/phone_ab.py" run cpp --case film-przod --case przod-kontrola \
  --variant BOTH2 --count 1
```

1. W jeszcze jednej scenie Auto ISO wykonaj kroki światła w obu kierunkach z co najmniej 3 s na ustalenie. Dla filmu zapisz 10 s statycznego celu, 10 s rampy światła i 20 s ruchu. Powtórz wizjer przy 1× i 2× oraz zmianie 4:3 ↔ 16:9. Dla 1080p30 i 4K zapisz także JPEG podczas nagrywania, jeżeli UI udostępnia spust. Porównuj klatki w natywnej rozdzielczości z jednakowym cropem. Wizjer analizuj oddzielnie po skalowaniu ekranu.
2. Odczytaj MTF50 i amplitudę obu obwódek z `wyniki.json`. Dla szerokości halo policz po obu stronach krawędzi odcinki powyżej ±0,5% poziomu plateau. Porównaj `σY/σCb/σCr` po usunięciu gradientu, widmo przestrzenne i wariancję między klatkami filmu oraz fakturę. Zestawiaj próbki przy tym samym czasie, ISO EXIF i średniej szarości. Dopiero po sparowaniu z referencją Windows w tej samej scenie można ocenić błąd optyczny. Zapis referencji testowej wymaga tego samego katalogu testowego.
3. W każdym `faza-logcat.txt` potwierdź `TALKMAN_CPP_PROFILE` z `asf=2` lub `wnr=2`, nazwą `fullres_vf`, `snapshot` albo rzeczywiście użytym profilem wideo. `TALKMAN_CPP_RESULT` w HAL v20 jest aktywowany tylko przez wartość `1` jednej z właściwości. W czystych fazach `2` użyj EXIF, `NATIVE_AEC_SOF` lub `ORIGINAL_AEC_APPLIED`, jeśli dostępne, i odczytu ustawień Camera2. `sharpeniso=0` w bazie zestawu wyłącza historyczny mnożnik HAL, który specjalnie rozpoznaje tylko `winasf=1`. Wyłącz `detail=1` na czas próby, bo odcina ASF still. Marker `ARC_APPLIED` ma wystąpić w kontroli ARC i być nieobecny w serii natywnej. Efekt `2` na natywny JPEG nie przesądza o jego wpływie na JPEG ARC.
4. Przy czarnym wizjerze, utracie bufora, błędzie IOMMU lub awarii demona przerwij `Ctrl-C`. Zestaw odtwarza właściwości, preferencje i restartuje usługę na końcu. Jeżeli połączenie zostanie przerwane, po jego odzyskaniu uruchom `restore` z katalogiem sesji wypisanym przez zestaw. Wykonaj krótki `A1` do kontroli regresji odwracalności po fazie `BOTH2`.

```bash
# Opcjonalny ciągły log od startu sesji. SESSION to katalog podany przez zestaw.
adb -s <SERIAL> logcat -b main -b system -b crash -v threadtime -T 1 > "$SESSION/ciagly-logcat.txt"
rg 'LumiaABKit|TALKMAN_CPP_(PROFILE|RESULT)|NATIVE_AEC_SOF|ORIGINAL_AEC_APPLIED|ARC_(APPLIED|FALLBACK|GAIN_DERIVED)|IOMMU|Fatal signal' "$SESSION"
"$PY" -B "$D/tools/phone_ab.py" restore "$SESSION"
```
