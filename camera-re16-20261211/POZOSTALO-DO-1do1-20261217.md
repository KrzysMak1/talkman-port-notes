# Aparat Lumii 950: co naprawdę zostało do zgodności 1:1 z Windows

Stan na 17.12.2026, wieczór. Zestawienie bazuje na `ROZNICE-APARAT-vs-WINDOWS.md` z 17.12. Uwzględnia prace, które powstały po nim:
- E6b–E7: lampa;
- E8: sprzętowy JPEG, w toku;
- `PLAN-GPU-ARC.md`, który poprawia opis luki A3.

## 0. W skrócie

Na telefonie jest już prawie wszystko, co zrobiliśmy. Największy problem jest inny: **większość poprawek nie była sprawdzona na scenie**. Bez tego nie wiemy, ile z nich działa naprawdę.

| Grupa | Ile pozycji | Co z nimi |
|---|---|---|
| Zrobione i wgrane, ale niesprawdzone | ok. 20 | jeden porządny test w scenie (lampa OFF) zweryfikuje większość |
| Działa, ale NIE 1:1 (heurystyki) | 8 | trzeba zastąpić odtworzeniem Windows |
| Nie zrobione wcale (BRAK) | 9 | do zrobienia |
| Duże zmiany architektury | 4 | zysk głównie w szybkości, nie w obrazie |
| Decyzje właściciela | 6 | czekają na Ciebie |

Szacunek zgodności z Windows: ok. **70–75%** (wcześniej 70%; doszła lampa w kodzie, ale jest nieprzetestowana).

---

## 1. Na telefonie teraz (17.12)

- Moduły E1–E5 (`deploy-1214`) oraz APK 9660 z łatkami aplikacji. Wszystkie propy E1–E5 są włączone.
- **Lampa E7:**
  - jądro z wariantem Hill;
  - biblioteki z propami lampy;
  - tablica prądów z Twojej kalibracji (64 B NVM odczytane 17.12).

  Lampa jest uśpiona (stage 0) i ani razu nie świeciła.
- Szybki test 17.12 nie wykazał awarii. Zapis zdjęcia: tył 12,2 s, przód 6,6 s. Obiektyw był zasłonięty, więc jakości obrazu nie oceniono.
- **Otwarta zagadka z 17.12:** log pokazuje `RE16_SRGB_IOCTL off=000/000/000`, a E5 oczekiwał wartości 7bf. Albo natywny blok jeszcze nie przyszedł, albo poprawka podniesionej czerni (D3) nie działa. Do sprawdzenia w teście.

## 2. Nie zrobione wcale (BRAK) — praca do wykonania

| # | Co | Dlaczego ważne | Trudność |
|---|---|---|---|
| C1 | AWB wewnątrz AEC: u nas `preview_control=1` na sztywno (`windows_aec/aec_live.c:260`), Windows `controls={1,0}` | **błąd po naszej stronie**, wpływa na kolor podglądu | mała |
| E5 | Korekcja martwych pikseli BPC44 (luka 20); dziś jest tylko obserwator | czystość obrazu, zwłaszcza w ciemności | średnia |
| E6 | Clarity (`Icaros:0x10171e48`) w podglądzie | wygląd podglądu | średnia |
| F1 | CPP tył: 5 z 6 ról specjalnych (`video_ihdr_4k`, `hfr_120`, `snapshot_night`, liveshot iHDR ×2) | szum i ostrość w tych trybach | średnia |
| I5/K2 | DNG przodu | RAW z przodu | średnia |
| H2 | OIS: stan nieustalony | stabilizacja | najpierw ustalić |
| — | Red-eye lampy: wzór znany, wartości tuningu nie | lampa | wymaga dalszego RE |
| — | Mieszanka lampy → AWB (Windows przekazuje (RG,BG) lampy do AWB; nasz port AWB nie ma wejścia flash) | kolor zdjęć z lampą | średnia |
| — | Ścieżka natywna lampy: nie wiadomo, czy demon Clark wywoła błysk Hill; jeśli nie, zostaje tryb „latarka jako błysk” | lampa przy zdjęciu | do sprawdzenia na telefonie |

## 3. Zrobione i wgrane, ale niesprawdzone na scenie

Wszystko poniżej zweryfikuje **jeden test w scenie w dzień, z lampą OFF** (z lampą AUTO Windows AE się nie włącza, tak było 13.12):

- **Zdjęcie tyłem:**
  - B1: zdjęcie ciemniejsze od podglądu;
  - B2: winieta / siatka LSC do ARC;
  - B3: osobny solver ekspozycji zdjęcia;
  - B4: AWB/kontrast ARC z oryginalnego Analyzera;
  - B5: EXIF.
- **AEC i AWB:**
  - C2: filtr statystyk przy SensorDG;
  - C3: twarze;
  - D1: AWB tryb 5;
  - D2: histereza LSC / IIR.
- **Kolor:**
  - D3: czerń sRGB, plus zagadka `off=000`;
  - E1: vibrance;
  - E2: LA40 (głównie przód);
  - E4: Tone/Lux Index.
- **AF:**
  - G1: CAF po zdjęciu;
  - G2: AF w wideo po zoomie.
- **Przód:**
  - I1: turkusowy odcień w słabym świetle (potrzebny zrzut RAW);
  - I2: pierwsze klatki podglądu;
  - I4: lustro.
- **DNG:** K1, metadane DNG tyłu.
- **Lampa (osobna sesja, z Tobą przy telefonie, procedura `E7-full-flash/PROCEDURA-TESTU.md`):**
  - latarka;
  - pojedyncze błyski od 50 mA w górę;
  - synchronizacja z klatką;
  - AUTO;
  - przedbłysk.

  Odblokowuje też B6 i C4 (AEC z lampą). Pełne prądy Windows (2–2,4 A) dopiero po pomiarach termicznych.

## 4. Działa, ale NIE 1:1 z Windows (heurystyki do wymiany)

| # | Heurystyka | Co by było 1:1 |
|---|---|---|
| B2 | siatka LSC do ARC z ISP Clarka | mapa LSC liczona jak w Windows |
| B4 | CCM, krzywa i RI liczone przez Icaros z RAW | wejścia 3A z tej samej klatki co Windows |
| D3 | cap WB 4096 Q8 i offsety CC40 | cap z możliwości sterownika jak Windows |
| E1 | vibrance liniowo przez SCE40 | pełna krzywa YBoost z maską skóry |
| E2 | LA40 przez plik, bez powiązania z klatką | LUT przypięty do konkretnej klatki |
| I2 | `frontstart`/`rearstart` | licznik klatek Windows (`winstartdrop`, gotowy w E2) zamiast heurystyki |
| K1 | `dngwin`: AG/DG szacowane z ISO | rekord z dokładnymi wartościami klatki |
| — | lampa: wybór wiersza tablicy B (≤220 wpisów, błąd ~1%), próg AUTO 250 jako hipoteza, prąd ograniczony do 150 mA | pełny LUT, potwierdzony próg, prądy Windows po pomiarach |

## 5. Architektura (głównie szybkość, nie wygląd zdjęcia)

| # | Windows | U nas | Stan |
|---|---|---|---|
| A1 | ZSL: zdjęcie = klatka z chwili naciśnięcia | nowe ujęcie RAW | BRAK; inna klatka niż w podglądzie, opóźnienie migawki |
| A2 | stały proces Rich Capture | worker startuje przy każdym zdjęciu | BRAK; zapis 12 s (Windows <1 s, kończy w tle) |
| A3 | ARC na GPU | **też na GPU** (własna warstwa Direct3D 11→GLES, 57 shaderów Microsoftu) | **zgodne co do zasady**, wcześniejszy wpis „BRAK” był błędny. Do zrobienia tylko narzut (plan E9a–E9d w `PLAN-GPU-ARC.md`) |
| A4 | sprzętowy JPEG | programowy w aplikacji | **w toku (E8)** |
| A5 | 3A w procesie aparatu | oryginalny kod Windows w osobnych demonach | z założenia portu; zostaje |
| A6 | szybkie rdzenie | `qcamerasvr` tylko na 3 rdzeniach A53 (luka 35), demon 25–73% CPU, do 49,5 °C | BRAK; zmiana w init + pomiar |
| A7 | cały tuning Microsoftu | baza Motoroli podmieniana fragmentami | CZĘŚCIOWO, suma luk z pkt 2–4 |

## 6. Aplikacja i produkcja

- L2: obciążenie CPU i grzanie. Przyczyna nieustalona (A5, A6).
- L3: propy diagnostyczne nadal włączone. Propozycja wyłączenia jest gotowa: `E4-speed-cpu/production-camera.prop.proposal`.
- L4: Living Images wyłączone przez obciążenie (~130% CPU).
- L5: zestaw domyślnych propów do wybrania po testach.
- L6: zasoby Windows w APK do uporządkowania przed publikacją.
- Instrukcja instalacji ROM-u dla innych musi zawierać odczyt NVM lampy i generowanie tablicy. Instalator jest w E7: `tools/install-hill-table.sh`. Ograniczenie: model widm lampy wymaga własnego pliku `qccamflash8992.sys` użytkownika (z jego Windows) albo gotowego modelu.

## 7. Decyzje właściciela

1. `frontorient=1` jako domyślne (orientacja przodu zgodna z Windows).
2. Zestaw propów produkcyjnych (wyłączenie diagnostyki, `quietpreview=1`).
3. Living Images: włączyć po zmniejszeniu kosztu czy zostawić wyłączone.
4. Stały adb przez Wi-Fi po restarcie.
5. Rozgrzewanie workera ARC przy otwartym aparacie i podbijanie taktowania na czas zdjęcia (plan GPU).
6. Poprawić opis A3 w `ROZNICE-APARAT-vs-WINDOWS.md` i w raporcie stanu.

## 8. Proponowana kolejność

1. **Test w scenie** (dzień, lampa OFF, A/B nowych propów, RAW przodu). To największy zysk wiedzy przy najmniejszym wysiłku: weryfikuje ok. 20 pozycji z pkt 3 i zagadkę `off=000`.
2. **C1** (mała poprawka, błąd po naszej stronie) i **BPC44 (E5)**.
3. **Próby lampy z Tobą** (E7), potem AEC/AWB z lampą (B6, C4, mieszanka → AWB).
4. **E8** (sprzętowy JPEG, w toku) → **E9a** (pomiar czasu workera) → **A6** (rdzenie) → **A2/E9c** (stały worker).
5. Wymiana heurystyk z pkt 4, zaczynając od I2 (licznik Windows już gotowy).
6. Na koniec **A1 (ZSL)**: największa przebudowa.
