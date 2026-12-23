# Kolory ekranu Lumii 950: część nieliniowa potoku Windows (od 22.12)

**Stan 23.12.2026: na telefonie i włączone** (`persist.sys.talkman.colour_win=1`, `talkman_pp` = `1 7`). Kolory nie były mierzone przyrządem. Reszta raportu opisuje stan sprzed wgrania.

## Stan (aktualizowany po każdym kroku)

- [x] 1. Potok Windows (kolejność, dane, tryby) z dowodami
- [x] 2. Różnica dE: tylko PCC vs potok Windows
- [x] 3. Wdrożenie (kod gotowy, domyślnie wyłączone)
- [x] 4. Testy offline (przechodzą)
- [x] 5. Build i paczka `D6-kolory` (gotowe 23.12, NIC nie wgrane)

## Recenzja niezależna 23.12 — stan poprawek

- [x] R1 jądro: bramka partial update i pełna klatka w ścieżce ioctl (łatka
  `D6-kolory/kernel/0001-talkman-mdss-colour-pipeline-with-partial-update.patch`; potwierdzone, bramki są DWIE:
  `pp_enable` i `dyn_pu_state`; `tests/test_kernel.sh`: bez łatki 33 błędy, z łatką 0; obiekty skompilowane)
- [x] R2 zgaszony ekran: jądro (łatka) zapisuje PGC bez miksera jak PCC i IGC; ROM po nieudanym wyłączeniu pisze
  przy następnym włączeniu oba LUT-y od nowa (stary kod pisał sam PCC: odtworzone w `tests/test_pipeline.py`)
- [x] R3 LiveDisplay/sysfs: przy działającym potoku jądro odmawia zapisu `rgb`/`pcc_matrix`/`pcc_format` (-EBUSY);
  stan w `fb0/talkman_pp` ("1 <maska>") i w `dumpsys color_display`; DTM nie pisze już sysfs przy włączaniu
- [x] R4 każdy wyjątek = potok wyłączony i dzisiejsza ścieżka; licznik
  `persist.sys.talkman.colour_win_starts`: po 3 startach system_server, które nie trwały 2 min, potok zablokowany
  (odblokowanie: tryb 0 i ponownie)
- [x] R5 bez `talkman_pp` (stare jądro) zero zapisów; odmowa sterownika = jedna próba włączenia (tylko IGC, PCC nietknięte),
  potem bez kolejnych włączeń do zmiany propa
- [x] R6 uczciwość liczb (tabela w sekcji 4)
- [x] testy, kompilacja, build, paczka (23.12; NIC nie wgrane)

Paczka `deploy/` jest aktualna (sumy w sekcji 5). Sama nic nie włączy bez łatki jądra.

## 1. Potok Windows (`oempanel.sys`)

Metoda: oryginalny sterownik z obrazu MainOS uruchomiony w Unicorn (`D6-kolory/emu/oemcolour.py`), z jego własną
tablicą panelu, `ColorData.bin` i kalibracją DPP tego egzemplarza. Zatrzymany na wywołaniu wysyłającym dane do QCDX
(`FUN_0040f33c`). Zero asercji sterownika. Adresy = VA w `oempanel.sys` (baza 0x400000).

Kolejność w sprzęcie (DSPP): **IGC -> PCC (wielomian) -> PA -> PGC (LUT wyjściowy)**.

| Blok | Skąd dane | Dowód |
|---|---|---|
| IGC 3x256, 12 bit = dokładna krzywa sRGB (EOTF) | ColorData tag 5 | tablica `[64]=210`, `[128]=884`, `[254]=4059`; `FUN_0040d5f4` |
| PCC: c, r, g, b, rg, gb, rb, rr, gg, bb, rgb; Q15 / Q27 / Q39 na 12-bitowym wejściu liniowym | dopasowanie do DPP `linearDispCalProd.bin` (16 pomiarów), a priori ColorData tag 11/12, cel z rejestru | `FUN_0040b640`, `FUN_0040c340`, pakowanie `FUN_004098d4` |
| PA: saturacja `PA-100` (Standard/Cool 0, Vivid +1, saturacja 100 -> +2), kontrast 0 | rejestr `UserSettingColorSaturationPA` | `FUN_00406c84` (0x406d6c: odczyt ctx+0x2044) |
| PGC 3x16 odcinków (x, nachylenie Q12, offset y*128) = odwrotna krzywa panelu | DPP `pureDispCalProd.bin` | `FUN_00406194` tryb 1, `FUN_004059a0`, `FUN_00405b1c` |
| dither / gamut | nieprzekazywane w wywołaniu (wskaźniki zerowe) | argumenty `FUN_0040f33c`: tylko IGC, PCC, PGC, PA |

Tryby (ColorProfile.exe): Standard 6500 K / tint 1 / sat 25, Vivid 7000/1/75, Cool 8300/1/50, Advanced = suwaki.
**IGC i PGC są identyczne we wszystkich trybach** (sprawdzone 9 trybów, w tym skrajne suwaki); zmienia się tylko PCC
(i PA o +1/+2 dla dużej saturacji). `Matrix` 103/105 (Vivid / sat 100) sterownik domnaża do części liniowej PCC (`FUN_00406ff4`).

Warunki jasności: 11 zestawów w `pureDispCalProd.bin`, ale w trybie normalnym (ctx+0xb268 = 0, ustawiany tylko
przez diagnostyczne tryby "Pure/Linear/Verification", `FUN_00405f18`) sterownik zawsze bierze zestaw 0 (pełna jasność).
Ścieżki zależne od otoczenia (Apical/Assertive Display, tryb słoneczny `ctx+0x2055 != 100`) poza zakresem.

Domyślne vs rejestr: cele kolorów `UserSettingColorTarget*` = sRGB + biel 6500 K; `UserSettingWhitePoint 50` = neutralny;
stara ścieżka `UserSettingColorSaturation` nieużywana (`AppVersion 3.0`).

Sprawdzenie, że odczyt formatu jest poprawny (model panelu z pomiarów, cel = sRGB z bielą trybu, dE2000):
potok Windows **średnio 0,62** (szarości 0,29) dla Standard, 0,88 Vivid, 1,40 Cool; biel xy 0,3126/0,3289 przy celu
0,3128/0,3292. Zamieniona kolejność wyrazów kwadratowych daje 1,66, więc układ wyżej jest właściwy.

## 2. Różnica: dziś (tylko PCC 3x3) vs potok Windows

`D6-kolory/emu/model.py`, siatka 18^3, dE2000 względem bieli Windows, tryb Natural (bez "Boosted" 1,1):

| tryb | siatka średnio / p95 / max | szarości średnio / max |
|---|---|---|
| Standard | **5,09** / 10,3 / 15,3 | 3,24 / 5,2 |
| Vivid | 2,66 / 4,5 / 5,7 | 3,06 / 5,2 |
| Cool | 3,70 / 6,9 / 10,5 | 3,35 / 6,8 |

Wynik stabilny dla 4 wariantów modelu panelu (średnia Standard 5,1-5,4). **Różnica jest widoczna, wdrażamy.**
Sam lepszy 3x3 nie wystarczy (najlepszy możliwy: 3,3 średnio, szarości 6,8). IGC + PCC 3x3 + PGC bez wyrazów
wyższych: 0,81; pełny potok = cel.

Model panelu jest heurystyką zbudowaną z pomiarów egzemplarza ("NIE 1:1 z Windows"), służy tylko do liczenia dE.

## 3. Wdrożenie (po recenzji 23.12)

Wyłącznik: `persist.sys.talkman.colour_win` — 0 (domyślnie) = dzisiejsza ścieżka, 1 = jak Windows, 2 = jak Windows,
ale wyraz trzeciego rzędu rozłożony na wyrazy mieszane (NIE 1:1; awaryjnie). Po `setprop` trzeba
`service call activity 1599295570`. Wymaga też `persist.sys.talkman.colour_hw=1` (jest domyślnie).

Zero pracy GPU: IGC + PCC (11 wyrazów) + PGC przez `MSMFB_MDP_PP` na `/dev/graphics/fb0`.
**Wymaga łatki jądra.** Bez niej ROM niczego nie zapisuje (brak węzła `fb0/talkman_pp`) i zostaje dzisiejszy stan.

| Plik | Rola |
|---|---|
| `frameworks/base/.../color/LumiaColourMath.java` (nowy) | obliczenia sterownika w czystej Javie: DPP z telefonu -> rejestry |
| `.../color/LumiaColourPipeline.java` (nowy) | prop, warunki użycia, zapis, wyłączanie, bezpieczniki |
| `.../color/DisplayTransformManager.java` | najpierw ścieżka Windows (w try), inaczej jak dotąd |
| `.../color/LumiaColorProfileController.java` | podaje cel kolorów trybu; stan w `dumpsys color_display` |
| `device/msft/talkman/colour/jni/` (nowy) + `livedisplay/livedisplay.mk` | `liblumiacolour_jni.so` (ioctl) |
| `D6-kolory/kernel/0001-...patch` (`mdss_mdp_overlay.c`, `mdss_mdp_pp.c`) | jądro, patrz niżej |

**Partial update (poprawiony opis).** Panel "Duke" ma `qcom,partial-update-enabled`. Jądro na tym panelu
**odrzuca `MSMFB_MDP_PP`** z `-EPERM`: pierwsza bramka (`mdata->pp_enable == MDP_PP_DISABLE`, ustawiana przy starcie
fb0; nikt w userspace nie wysyła `mdp_op_pp_init_cfg`; późniejszy framebuffer bez partial update może ją zdjąć)
odrzuca wszystko, druga (`dyn_pu_state=1`) wszystko poza DISABLE. Wcześniejsza wersja tej paczki z prop 1 nie
mogłaby zadziałać. Dzisiejszy PCC działa, bo sysfs omija ioctl i sam wymusza pełną klatkę.

Łatka:
- przepuszcza przez obie bramki tylko zapisy PCC, IGC i gammy DSPP ekranu głównego (odczyty, HDMI i pozostałe bloki
  jak dotąd);
- po każdym udanym zapisie, także DISABLE, ustawia `talkman_pcc_full_frame` (po zapisie, żeby klatka już
  przygotowywana nie zużyła żądania);
- zapis gammy DSPP działa bez miksera (zgaszony ekran): trafia do pamięci i wchodzi z następną klatką;
- gdy którykolwiek z tych bloków jest włączony przez ioctl, sysfs `rgb`/`pcc_matrix`/`pcc_format` zwraca `-EBUSY`
  (LiveDisplay nie nadpisze wielomianu przy działających LUT-ach);
- nowy węzeł `fb0/talkman_pp`: `"1 <maska>"` (1 PCC, 2 IGC, 4 PGC).

Zachowanie ROM: światło nocne i "Extra dim" = mnożniki kanałów w świetle liniowym (`eotf(g)`); "Boosted" = dodatkowa
saturacja 1,1 (NIE 1:1); inwersja, korekcja kolorów, skala szarości, kalibracja RGB LiveDisplay != 1 = powrót do
ścieżki Androida z wyłączeniem naszych bloków. Kolejność: LUT-y, potem PCC (wyłączanie: PCC, potem LUT-y). Po
wygaszeniu jądro samo przywraca bloki (`mdss_mdp_pp_resume`). Restart `system_server` wyłącza pozostawione bloki.

Bezpieczniki: każdy wyjątek = wyłączenie i ścieżka Androida; odmowa sterownika = jedna próba i cisza do zmiany propa;
`persist.sys.talkman.colour_win_starts`: po 3 kolejnych startach `system_server`, które użyły potoku i nie trwały
2 min, potok jest zablokowany (odblokowanie: tryb 0, `service call`, tryb 1). Panika jądra w pierwszych
milisekundach po zapisie licznika mogłaby go nie utrwalić.

Dane: DPP z telefonu (`/data/system/lumia/`). Priory panelu i ogólna rampa szarości z `ColorData.bin` Windows w
`/vendor/etc/lumia_colour_prior.bin` (`D6-kolory/make_prior.py`); dane Microsoftu nie trafiają do drzewa.

Pominięte: PA saturacja +1 (Vivid) / +2 (sat 100) (NIE 1:1). To, że Windows ma ten potok włączony domyślnie (tryb
Standard po czystej instalacji), jest **prawdopodobne, nie udowodnione**: mamy sterownik i rejestr, nie mamy odczytu
rejestrów ani pomiaru z działającego Windows.

## 4. Testy offline

- `emu/port.py`: przepisany algorytm sterownika (Python). 9 trybów: max różnica rejestrów wobec oryginału:
  liniowe 4 LSB (Q15), 2. rzędu 3, 3. rzędu 1; PGC: x 0, nachylenie 3, offset 1; IGC identyczne.
- `emu/test_port.py`: 4 sztucznie zaburzone kalibracje (inne "egzemplarze") x 3 tryby, sterownik vs port: liniowe <= 8,
  2. rzędu <= 6, PGC <= 3.
- `tests/test_java.py`: kompiluje kod z ROM-u (`LumiaColourMath.java`) na hoście: te same granice co wyżej; krzywa
  po PCC monotoniczna (0 cofnięć, także z nocnym/Boosted/Extra dim); szarości nie odbiegają od Windows (xy <= 0,0001,
  wariant 2: <= 0,0006); rejestry w granicach szerokości.
- `tests/test_de.py`: dE2000 wobec Windows (średnio, 9 trybów): dziś 2,7-6,2; nowy kod **0,01** (max 0,6);
  wariant 2: 0,08-0,10. Liczone na modelu panelu (heurystyka), nie na zdjęciu ekranu.

- `tests/test_kernel.sh`: funkcje kolorów wycięte dosłownie z `mdss_mdp_overlay.c`/`mdss_mdp_pp.c`, skompilowane na
  hoście. Bez łatki 33 błędy (bramki partial update, zgaszony ekran, sysfs), z łatką 0. Nie modeluje sprzętu.
- `tests/test_pipeline.py`: `LumiaColourPipeline.java` + JNI z ROM-u, `ioctl` podpięte do tych samych funkcji jądra.
  Włączanie/przeliczanie/wyłączanie, zgaszony ekran, restart, licznik startów, wstrzyknięty wyjątek, zły prior; stare
  jądro: zero zapisów; jądro odmawiające: jedna próba, PCC nietknięte. Na poprzedniej wersji klasy (`orig-review/`)
  padają wszystkie 6 grup (m.in. "po zgaszonym ekranie włączone tylko PCC"; w `check_normal` różni się też sama
  kolejność zapisów).
- `DisplayTransformManager` przejrzany, nie testowany.

Niesprawdzone bez telefonu: kolejność słów `rgb_0`/`rgb_1` (wyraz 3. rzędu; Windows trzyma {niskie 32, wysokie 8},
tak przyjęte). Gdyby biel/jasne szarości wyglądały na zepsute przy 1, a dobrze przy 2, to właśnie to.

### Uczciwie o liczbach (`tests/compare_boosted.py`)

dE2000 średnio; dwa modele panelu, oba to heurystyki, nie pomiar. "Cel" = sRGB z prymarnymi, bielą i saturacją
trybu. "Windows" = oryginalny sterownik w emulatorze.

| Model, tryb | Windows vs cel | dziś Natural vs cel | dziś Boosted vs cel | nowy Natural vs cel | nowy Boosted vs cel / vs Windows |
|---|---|---|---|---|---|
| olut, Standard | 0,62 | 4,71 | 4,50 | 0,61 | 2,16 / 1,91 |
| grey quad, Standard | **1,57** | **4,72** | 4,67 | 1,56 | 3,10 / 1,92 |
| grey quad, Vivid | 1,51 | 2,76 | 3,62 | 1,51 | 2,81 / 1,73 |
| grey quad, Cool | 1,77 | 3,65 | 3,71 | 1,77 | 3,08 / 2,02 |

- Na bardziej niezależnym modelu "grey quad" sam Windows jest 2,5 raza dalej od celu niż na modelu "olut" (który
  korzysta z tego samego dopasowania wyjścia co sterownik): wartości "0,6" nie należy traktować jako dokładności
  ekranu. Zysk wobec dziś zostaje (4,7 -> 1,6 w Standard).
- **Domyślny tryb Androida to Boosted**, nie Natural. W nim nowy potok jest od Windows o ok. 1,7-2,0 dE (przez
  dodaną saturację), a to, co użytkownik zobaczy po włączeniu, różni się od dziś o 2,6-4,7 dE. Dla 1:1 z Windows
  trzeba wybrać Natural.

## 5. Build i paczka

23.12 po recenzji. `D6-kolory/build.sh` (`m -j6 services liblumiacolour_jni` pod blokadą): build completed
successfully; `framework.jar` bez zmian od bazy. `pack.sh` składa `deploy/` (8 plików). `kernel/build.sh` (flagi jak
`D4-wspolne`): `mdss_mdp_overlay.o` i `mdss_mdp_pp.o` z łatką kompilują się bez ostrzeżeń; pełnego `Image` ani boot.img
nie budowano.

Sumy (sha256, pierwsze 12 znaków; pełne w `deploy/new.sha256`):

```
  d28b6387c3bf  kernel/0001-talkman-mdss-colour-pipeline-with-partial-update.patch
  7bfadfaba06c  system/framework/services.jar
  67e75ddb1c64  system/framework/services.jar.prof
  d6ba374297f8  system/framework/services.jar.bprof
  e9b07e7034ff  system/framework/oat/arm64/services.art
  a489ee4f6830  system/framework/oat/arm64/services.odex
  49fdf6e83cc7  system/framework/oat/arm64/services.vdex
  76908e8d5adb  system/lib64/liblumiacolour_jni.so
  ede21f126829  vendor/etc/lumia_colour_prior.bin
```

```
cd work/k19-port/D6-kolory/deploy
LUMIA=<serial> ./deploy.sh check     # tylko porównanie sum, nic nie zapisuje
LUMIA=<serial> ./deploy.sh           # potem restart telefonu
LUMIA=<serial> ./rollback.sh         # powrót, potem restart
```

`tests/test_deploy.sh` (fałszywy adb na katalogu): check nic nie zmienia, deploy, powtórny deploy, rollback do bazy
co do bajtu, odmowa przy obcej wersji pliku: OK. Baza = pliki z out/ sprzed pierwszego budowania; stan telefonu do
potwierdzenia.

## Co ma obejrzeć właściciel

0. **Najpierw jądro z łatką** `D6-kolory/kernel/0001-...patch` (nakłada się na `D4-wspolne/src` i na drzewo android-19;
   obrazu startowego tu nie pakowano: łatkę trzeba włączyć do następnej paczki jądra). `adb shell cat
   /sys/class/graphics/fb0/talkman_pp` ma dać `1 0`. Bez tego krok 2 nic nie zmieni.
1. Po wgraniu `deploy/` i restarcie nic nie powinno się zmienić (domyślnie wyłączone).
2. `adb root; adb shell setprop persist.sys.talkman.colour_win 1; adb shell service call activity 1599295570`
3. `adb shell dumpsys color_display | grep "Windows pipeline"` ma dać `mode=1 active=true kernel='1 7'`.
4. Biel, rampa szarości, skóra, ciemne cienie (w trybie koloru Natural = 1:1). Oczekiwane wg modelu: półtony
   wyraźnie jaśniejsze niż dziś i mniej zabarwione. Gdy biel lub jasne szarości są zepsute przy 1, a dobre przy 2:
   odwrotna kolejność słów wyrazu 3. rzędu.
5. Czy po włączeniu, zmianie trybu i świetle nocnym **nie zostają prostokąty w starych kolorach** i czy nic nie
   miga; Standard/Vivid/Cool/Advanced i suwaki; Extra dim; inwersja i korekcja kolorów (dzisiejszy wygląd).
6. Wygaszenie i wybudzenie; włączenie i wyłączenie prop przy zgaszonym ekranie.
7. Wyłączenie: `setprop persist.sys.talkman.colour_win 0` + to samo `service call`.

## Ryzyka

- Nic nie sprawdzone na sprzęcie: IGC/PGC przez ioctl, konwencja `rgb_0`/`rgb_1`, pełna klatka przy dual DSI,
  wybudzenie. Qualcomm wyłącza PP przy partial update; omijamy to tylko dla trzech bloków liczonych na piksel.
- Przy przełączaniu (LUT-y i PCC to osobne zapisy) klatka może trafić między nie: jeden mignięty obraz przy
  włączaniu/wyłączaniu; następna jest pełna i poprawna.
- dE liczone na modelu panelu, nie zmierzone (patrz sekcja o liczbach).
- Nie publikować: `D6-kolory/emu/inputs/`, `deploy/new/vendor/etc/lumia_colour_prior.bin`.
  `publish-prep/private_build.py` nie zabiera `k19-port` (sprawdzone 23.12).
- Instalacja ROM od zera nie ma priora: `make_prior.py` z `ColorData.bin` z telefonu i dopisanie do instrukcji
  instalacji (niezrobione).

## Dziennik

- 22.12: przeczytane: specyfikacja `windows-display-20261125/lumia-color-spec-codex.md`, `android-19-port/colour/README.md`,
  `glance/README.md`, `w10m-emulator-20261214/README.md`. `LOCKS.md`: `work/camera-re16-20261211/rear-fix/LOCKS.md`.
- 22.12: emulacja sterownika działa dla wszystkich trybów; kroki 1-2 zakończone.
- Ustalenie o jądrze: `MSMFB_MDP_PP` (PCC z wyrazami 2/3 rzędu, IGC, PGC) działa bez zmiany jądra: panel bez partial
  update (`pp_enable` = włączone), stan przywracany po wygaszeniu (`mdss_mdp_pp_resume`), SELinux permissive.
- 22.12: port algorytmu (PCC + PGC) zgodny z oryginałem; kod Java + JNI napisany, testy przechodzą; blokady w
  LOCKS.md wpisane na czas pracy.
- 23.12: test potoku (Java + JNI) i skryptów wgrywania; poprawka częściowego odświeżania; build i paczka; blokady D6
  w LOCKS.md zdjęte.
- 23.12 po recenzji: łatka jądra, bezpieczniki w ROM, testy jądra i potoku, przebudowa i paczka; blokady D6 zdjęte.
