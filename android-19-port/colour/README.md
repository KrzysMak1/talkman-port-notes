# Profil kolorów jak w Windows (Lumia 950), 25.11.2026

Właściciel: kolory ekranu, ich ustawienia i profile mają być 1:1 jak w Windows. Dodatki Androida (Światło nocne, dodatkowe przyciemnienie, tryby kolorów) zostają.

## Skąd dane

Wszystko pochodzi z obrazu Windows tego telefonu (`windows-restore-20261030/original-Windows-RM1104-full.img`) i zostaje lokalnie, tylko w tym porcie:

- **aplikacja** `ColorProfile.exe` (`displaysettings.appx`): ekran, teksty pl/en, presety, wzory;
- **rejestr** `HKLM\SOFTWARE\OEM\Nokia\Display\ColorAndLight*` (`windows-display-20261125/regdump.py`);
- **sterownik** `oempanel.sys` i baza `ColorData.bin`: rekord tego panelu (suma 1 310 111 = `ColorCalibrationChecksum`), kotwice Matrix/PA/CIE i maksymalne prymarne panelu;
- **kalibracja fabryczna egzemplarza** z partycji DPP: `MMO/Display/linearDispCalProd.bin` i `pureDispCalProd.bin` (pomiar z 20.10.2015);
- **specyfikacja** (analiza Codexa, tylko odczyt): `windows-display-20261125/lumia-color-spec-codex.md`.

## Co jest dokładnie jak w Windows

- **Ekran:** podgląd z czterema przewijanymi zdjęciami Windows, lista Standardowy / Żywy / Chłodny / Zaawansowany, a dla trybu Zaawansowany suwaki w tej samej kolejności i z tymi samymi podpisami:
  - Temperatura kolorów 0–9000 (Ciepła · Neutralna · Chłodna);
  - Odcień 90–110 (Zielony · Neutralny · Fioletowy);
  - Nasycenie kolorów 0–100 (Naturalne · Żywe).

  Bez przycisku resetu, jak w Windows. Teksty pl i en są z `resources.pri`.
- **Presety:** Standardowy 6500 K / 1 / 25, Żywy 7000 / 1 / 75, Chłodny 8300 / 1 / 50.
- **Wzory:** wielomian punktu bieli z `ColorProfile.exe` (temperatura i odcień), interpolacja Matrix/PA/CIE (zaokrąglenie jak w MSVC), przesunięcie prymarnych w stronę gamutu panelu, macierz nasycenia S(m) z `oempanel.sys`.
- **Macierz liniowa panelu** M = A⁻¹·C·diag(g)·S(m) z pomiarów tego egzemplarza.
  - Model hosta `lumia_colour_model.py` i kod Javy (`LumiaColorProfileController`) dają macierze identyczne z wartościami wyprowadzonymi z Windows: różnica 4,8·10⁻⁹, test PASS.

## Co jest przybliżeniem (do sprawdzenia na telefonie)

- **Część nieliniowa sterownika Windows:** wielomian 11 składników na kanał, tablice LUT/IGC, PA (barwa, nasycenie, jasność). Kolejność tych etapów w sprzęcie nie została w pełni ustalona z kodu, więc ich nie odtwarzam.
- **Normalizacja:** macierz jest skalowana tak, żeby najjaśniejszy kanał bieli wynosił 1, bez przycinania przy pełnej jasności. Sterownik Windows też normalizuje, ale jego dokładnej reguły nie potwierdzono.
- **Przestrzeń, w której działa macierz:** SurfaceFlinger (Skia) nakłada macierz ekranu na wartości zakodowane, nie liniowe. Dlatego macierz jest dopasowana metodą najmniejszych kwadratów do tej przestrzeni (siatka 9³), z warunkiem, że biel wychodzi **dokładnie** jak w kalibracji. Szarości i balans bieli są dokładne, a kolory nasycone przybliżone.

## Gdzie co jest

- **frameworks/base:**
  - `services/core/java/com/android/server/display/color/LumiaColorProfileController.java`;
  - poziom `LEVEL_COLOR_MATRIX_LUMIA_PROFILE = 275` w `DisplayTransformManager` (Światło nocne 100 i dodatkowe przyciemnienie 250 działają razem z profilem);
  - podłączenie w `ColorDisplayService` (setUp/tearDown/dump).
- **Settings:** `LumiaColorProfilePreferenceController` (pozycja „Profil kolorów” w Wyświetlaczu), `LumiaColorProfileFragment`, `LumiaSliderPreference`, `res/xml/lumia_color_profile.xml`, układy, `values{,-pl}/lumia_color_strings.xml`, `drawable-nodpi/lumia_color_preview_1..4.jpg`.
- **Urządzenie:**
  - `init.talkman.rc`, `on post-fs-data`: DPP montowany tylko do odczytu (`vfat ro nosuid nodev noexec`), kopiowanie dwóch plików do `/data/system/lumia/` (0440 system), odmontowanie;
  - SELinux: `talkman_dpp_file`;
  - `system.prop`: `ro.talkman.color_profile=true`.
- **Ustawienia** (Settings.Secure): `lumia_color_profile` 0–3, `lumia_color_temperature` 0–9000, `lumia_color_tint` 90–110, `lumia_color_saturation` 0–100. Domyślnie Standardowy, jak w Windows.

## Sprawdzenie na telefonie

1. Odczyt stanu:

   ```bash
   adb -s <SERIAL> shell dumpsys color_display | grep -A3 "Lumia color profile"
   ```

   Oczekiwane: `calibration: true` i macierz.
2. `ls -l /data/system/lumia/`: dwa pliki o rozmiarach 544 i 1104 B.
3. Porównanie z Windows: te same zdjęcia testowe (szara skala, rampy RGB i kolorów dopełniających, plansza kolorów) przy tej samej jasności, w Windows i w Androidzie, w każdym profilu. Najlepiej z kolorymetrem; zrzut ekranu nie pokazuje zmian macierzy ekranu.
4. Światło nocne i dodatkowe przyciemnienie: każde osobno i razem z każdym profilem.

Jeśli kolory nasycone będą się różnić, następny krok to nieliniowa część sterownika (LUT/PCC w jądrze MDSS albo shader w RenderEngine). Wtedy potrzebne są pomiary.
