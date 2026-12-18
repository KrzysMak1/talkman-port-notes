# RE16 P1 · jakość obrazu tylnego IMX230

LineageOS 19.1, MSM8992. Zmiany produkcyjne obejmują `windows_gamma/` oraz wrapper CPP w `android-19/vendor/msft/talkman/`. Zachowałem pliki HAL3 i sprawdziłem SHA-256 `QCamera3HWI.cpp` oraz istniejącej łaty `01-b5-halarc-raw-guard.patch`. Prace wykonane offline, bez ADB, flashowania i commitów.

## P1-G · adapter gamma

**Werdykt.** Adapter przyjmuje teraz jawny bajt deskryptora i przekazuje go wraz z EV do oryginalnego kodu Windows. Dotychczasowy punkt wejścia podaje 0 dla zgodności z workerem. Obie ścieżki live w `windows_awb/original_awb_worker.c` zasilają adapter wyłącznie EV=0. Live EV ≠ 0 wymaga zmiany producenta w objętych zakazem `windows_awb/` i `windows_aec/`.

- `0x48ef86` kopiuje bajt AE z `+0x10` do CResults `+0x1950`, czyli deskryptor `+0x0c`. `0x48bba8` dla `normalized_flag=0` oblicza `powf(2, EV)` i neguje wynik przy EV ≥ 0 oraz zerowym bajcie. Dla `normalized_flag!=0` skala wynosi 1. `0x4b6a62–0x4b6a6a` przelicza LUT przy skali > 1, odczytując `min(255, trunc(i*scale))` z tej samej LUT. Indeksy rosną, więc odczyt trafia w bieżącą lub jeszcze niezmienioną pozycję.
- Test ARM potwierdził identyczne 256 bajtów przy EV 0 dla obu flag, brak przeliczenia dla EV −1 i różne wyjścia dla EV +1. Test hosta sprawdza przeniesienie EV i bajtu do argumentów PE oraz wyzerowanie bajtu podczas powrotu do dotychczasowego wejścia. Poprawkę oczywistego braku pola zostawiłem bez nowego propa. Obecny protokół i ścieżka live dalej przekazują zera. [Łata gamma](01-p1-g-gamma.patch)
- Potrzebna zmiana w następnej rundzie to przekazanie obu wejść z wyniku i ustawień odpowiadających tej samej klatce do workera, z zachowaniem identyfikacji sesji, SOF i wersji ABI. Samo ustawienie Camera2 EV nie dostarcza bajtu deskryptora. Na telefonie w tej rundzie sprawdzić, czy przy EV 0 włączenie `wingamma` nadal daje zwykłą krzywą bez skoku po odświeżeniu sesji. A/B dla niezerowego EV ma sens po podłączeniu producenta. Ryzykiem przy późniejszej integracji jest podwójna kompensacja sceny przez AE i gamma, jeśli źródła EV okażą się różne.

## P1-L · LTM

**Werdykt.** Most pod `persist.vendor.camera.talkman.re16.ltm=1` podmienia wszystkie sześć banków przy istniejących `winltm=1` i `winltmalgo=1`. RE16 domyślnie przyjmuje 0. Dane są podstawiane na czas kopiowania przez natywny writer, a następnie bufory Clarka są odtwarzane. Aktualny bazowy ELF LTM44 potrzebuje osobnej łaty routingu, dostarczonej jako sprawdzona łata offline. Zapisane zdjęcia Q0/Q2 nie rozstrzygają jakości LTM.

| Dane | Windows `0x5265c0` | Bufor Clark | Bank DMI |
|---|---:|---:|---:|
| MC, skalowana krzywa | `cfg+0x06c` | `state+0x050` | `0x20/21` |
| MS, statyczna skala | `cfg+0x16c` | `state+0x150` | `0x22/23` |
| SC, statyczna krzywa | `cfg+0x26c` | `state+0x350` | `0x24/25` |
| SS, skalowana krzywa | `cfg+0x36c` | `state+0x250` | `0x26/27` |
| Maska przestrzenna, 64 słowa | `cfg+0x46c` | `state+0x450` | `0x28/29` |
| Wagi 3×3/1×1, 18 słów | `cfg+0x56c` | `state+0x550` | `0x2a/2b` |

- Statyczne tablice MS, maski i wag są skopiowane z ROM qccamcore. Windows wybiera wagi przez `shared+0x21104`, a Clark używa w `load_default_tables+0x6e` flagi split pod `state+0x3280`. Most wybiera wagi według topologii Clarka i pozostawia wybór banku ping-pong natywnemu writerowi.
- `0x526014` miesza GTS, dwa progi gainu i dwa progi różnicy indeksu. Zachowałem istniejący blend RE16 oraz limit świeżości 250 ms. Pięć faktycznie wywoływanych obliczeń sprawdził test hosta z różnymi zestawami A/B, a w 112 przypadkach emulacji siła pokryła się bitowo z float32 Windows. Wyjściowy algorytm nadal może użyć przybliżenia indeksu z Clarka przy braku dopasowanej próbki WinCore. Część sprzętowa `0x5267f0/0x5269d4` odpowiadająca za geometrię i programowanie rejestrów pozostaje po stronie Clarka.
- Wymuszenie pełnego zapisu zeruje tymczasowo flagi `state+0x48/+0x4c`. W przeciwnym razie w badanym stanie po klatce 5 Clark kolejkuje tylko MC i SS. `write_lut_to_dmi` zwraca 0 zarówno po sześciu udanych wywołaniach, jak i po błędzie częściowego zapisu. Dotychczasowy log zależny od wyniku nie mógł sygnalizować aktywnej podmiany na tym ELF-ie. Log z nowej wersji oznacza próbę przez `queue=attempted`. Przy powrocie do Clarka pełny restore pozostaje oczekujący do końca sesji, gdy wartość zwrotna nie potwierdza sukcesu. To może podnieść liczbę zapisów po przełączeniu propa w trakcie strumienia. [Łata mostu LTM](02-p1-l-ltm.patch)
- Bazowe `vendor/lib/libmmcamera_isp_ltm44.so` w źródłach i w `out/` ma SHA-256 `0a0072a…308` i nie importuje żadnego hooka LTM. Wygenerowałem osobną binarną łatę z przypiętego dawcy przy użyciu istniejącego generatora RE4. Unicorn potwierdził trzy przejścia Thumb, zachowanie natywnych sekcji i kontynuacje. W zbudowanym `libtalkman_windows_gamma.so` są wszystkie trzy eksporty. Łata jest gotowa do użycia w osobnym overlayu LTM44, a bazowy prebuilt w drzewie zachowałem. [Łata routingu LTM44](02b-p1-l-ltm44-overlay.patch)

**Q0–Q2.** Oba JPEG-i mają 4992×3744, ISO 160, 0,033252 s i f/1,9. Raport odnotował +7 w środku i −4 w rogach. Moje prostokąty kontrolne, środkowe 20% szerokości i wysokości oraz cztery pola 10×10% odsunięte od krawędzi o 5%, dały średnią zmianę Y′ +4,17 w środku i od −4,64 do +0,85 w rogach. W Q2 płaszczyzna ostrości różni się od Q0. Obie sesje mają wpis aplikacji `LumiaWindowsArc: ARC_APPLIED`, po którym kod aplikacji zwraca JPEG z wyjścia ARC z RAW. Wcześniejszy `ARC_FALLBACK` dotyczy osobnej próby HAL. W logach Q0/Q2 brak raportu mostu LTM, a jego stary warunek logowania dodatkowo uniemożliwia wykorzystanie tego braku jako dowodu stanu DMI. Werdykt dla efektu pozostaje **niepotwierdzony**. Brak dowodu parytetu Windows i brak podstaw do przypisania różnicy błędowi sześciu banków. [Pomiary telefonu](../../phone/RAPORT-TESTOW.md)

**Próba na telefonie.** Załadować wariant LTM44 z hookami i przebudowaną bibliotekę gamma w tym samym zestawie, potwierdzić ich wersje i zacząć nową sesję. Porównać tylne VF/wideo oraz zdjęcia JPEG z natywnego toru bez ARC przy tych samych warunkach, DCC i zablokowanej ostrości. Użyć najpierw równomiernej matowej planszy, potem statycznej sceny o dużym kontraście. Zestawić 0/1 dla `re16.ltm`, log `WINDOWS_LTM_DMI`, dane DMI obu połówek i indeks/siłę z tej samej klatki. Powtórzyć po przejściu jasne–ciemne i po streamoff. Porównanie z Windowsem wymaga tego samego pola widzenia, ekspozycji i toru wyjściowego oraz sprawdzenia geometrii split.

## P1-C · CPP ASF / WNR

**Werdykt.** Pod `persist.vendor.camera.talkman.re16.cpp=1` wrapper podaje potwierdzone tablice ASF 9×9 i statyczny profil WNR HW420 Windows dla zwykłych trybów tyłu. Domyślna wartość to 0. Sigma CMCD pozostaje parametrem VST. Dowód z konsumentów wykazuje oddzielną ścieżkę statycznego profilu CPP bez wejścia na tę wartość.

- `0x428dbc–0x428e12` żąda bloku CPP od sensora komendą 0x72, przekazując 16-bajtowy rekord z wersją 0x0304 i oczekując 0x884c B. Gałąź primary `0x402540–0x40256a` sprawdza kontrakt rozmiaru i kopiuje z jednego adresu `0x449ca8` bez wyboru po treści rekordu. Emulacja dyspozytora zwróciła blok z offsetu pliku `0x47aa8`. Sterowniki primary, secondary i tertiary zawierają ten sam blok o SHA-256 `c1a67782…a722`. Konsumenci ASF i WNR wchodzą przez ten sam interfejs CPP pobierany w `0x43c27c`. Windows obsługuje też wyjątki na poziomie strumienia, np. `0x508374 → 0x508fbc`, więc jeden blok nie dowodzi identycznego wyjścia dla wszystkich trybów.
- Wykonałem `load_chromatix()` dla 11 różnych ELF Clarka i sprawdziłem 12 ról, wliczając `fullres_vf` z donorem snapshot. Oba ABI mają sześć regionów ASF z gain triggerem pod `+0x13f0`, dwiema liczbami float32 od `+0x13f4`, krokiem `0x9b0` oraz skalami `0,25/12/2` pod `+0x6178/+0x617c/+0x6180`. Clark czyta signed int16 kernel i pakuje go na innym etapie. Porównanie czterech kerneli uwzględnia maski 10/11/12 bitów Windows. Na 200 kombinacjach gain/skala pięć LUT jest bajtowo zgodnych dla badanych skal 0,25–13. Przy 0,20 różnią się próbki LUT siły, ponieważ Clark ekstrapoluje. Przy skali <0,7 Windows dodatkowo nadpisuje jeden 30-bajtowy zestaw tapów i ustawia próg coringu na 10000. Na tych danych oba progi wynoszą 10000 również w pozostałych przypadkach. Tablice wejściowe portu nadal przechodzą przez natywne pakowanie i sterowanie EDGE Clarka.
- WNR ma tryb pod `+0x6fbc`, sześć regionów od `+0x6fc0`, krok `0xe0`, profile Y/Cb/Cr, współdzielone przez chromę parametry blend/scale/softness oraz dodatkowe pola piątego pasma chromy. Dla 18 próbek gainu, z neutralną skalą strumienia, emulacja `0x506dd4 → 0x5062c4` i `cpp_hw_params_update_wnr_params` potwierdziła mapowanie szumu, wag i progów z uwzględnieniem wyjściowej kwantyzacji Windows. Tor Windows ma dodatkowy próg lux, tory HW420/HW422 i skalę strumienia. Łata przekazuje wyłącznie pola wierszy wspólnego HW420 i zachowuje gating, reguły skali Clarka oraz dane wariantów poza tym blokiem.
- `0x449cdc` liczy A/B z tabel temperaturowych CMCD. Ścieżka `0x459b0c` używa `(AG*DG)>>8`. VST `0x47d3c0` przygotowuje rozdzielone gainy, wywołuje `0x449cdc → 0x449c64 → 0x449acc` i przekazuje sigma do własnego strojenia. Sigma wykorzystuje całkowity `isqrt(max(0,A+B)>>15)` oraz dodatkowy mnożnik gain/weight. Zgodność potwierdziły cztery wektory, w tym ujemna suma, oraz osobna emulacja A/B. CPP `0x50666c–0x5066bc` pobiera tablicę z interfejsu Chromatix i przekazuje ją do WNR, bez użycia wyniku VST. Podłączenie CMCD jako dynamicznego źródła CPP wymagałoby nowego, zweryfikowanego mapowania jednostek i wszystkich pasm, próbki AG/DG/temperatury związanej z klatką oraz punktu wejścia odbiorcy. Bez tego podstawienie jednej skalarnej sigma do tablic wielopasmowych byłoby zmianą algorytmu.
- Włączyłem sześć ról `video`, `fullres_vf`, `snapshot`, `liveshot`, `video_4k` i `liveshot_video_4k`. To ograniczenie zakresu przyjąłem ze względu na odmienne strojenie trybów iHDR, HFR i night oraz brak potwierdzenia ich dodatkowych ścieżek Windows. Wiersze są deterministycznie generowane z przypiętego bloku PE. Ról przednich ten wrapper nie obejmuje. Po aktywacji tablice RE16 mają pierwszeństwo przed `winasf` i `winwnr` w tych sześciu modułach. `pthread_once` oznacza, że do A/B trzeba ponownie załadować dostawcę, najpewniej przez restart procesu kamery. [Łata CPP](03-p1-c-cpp.patch)

**Próba na telefonie.** Porównać standardowe VF, nagranie 1080p i 4K oraz zdjęcia JPEG z natywnego toru bez ARC. Ustawić tę samą geometrię i ekspozycję w parach 0/1, rejestrując `TALKMAN_CPP_PROFILE … re16Asf=1 re16Wnr=1` i faktyczne ISO. Sprawdzić tablicę ostrości i szare płaskie pole na kilku ISO, zoom 1×/2×, mocne zmniejszanie obrazu oraz EDGE_OFF. Zwrócić uwagę na halo, miękkość i szum chromy. W teście ręcznego AE zachować produktowe `winasf=2`, aby istniejące `sharpeniso` i `detail` nie zmieniły decyzji HAL3. Pełny parytet przy skali <0,7 oraz w iHDR/HFR/night pozostaje osobnym ryzykiem.

## Weryfikacja offline

`bash camera-re16-20261211/rear-fix/codex-p1/tests/run.sh` zakończyło się kodem **0**, w tym 42 próbami wrappera dla wszystkich 12 ról. [Pełne wyjście testów](tests.log)

```text
PASS gamma: explicit EV and descriptor byte, legacy zero and per-frame reset
PASS: LTM C strength matches Windows at the float32 bit level in 112 cases
PASS LTM: blend, six banks, split weights, queue attempt, legacy path and restore
PASS LTM: 16 full six-bank writes, two native banks after frame 5, writer returns 0 on success and partial failure
PASS libmmcamera_isp_ltm44.so native .text/PLT/rodata/unwind and 3 Thumb detours
PASS CPP provider op=0x72, 0x884c bytes; 11 ELF getters, 12 Clark roles
PASS ASF: 200 trigger/scale cases, four masked kernels, LUT byte differences [0, 0, 5120, 0, 0] at scale 0.20; Windows low-scale coring override
PASS WNR: 18 triggers, Windows HW420 vs Clark noise, weights and thresholds
PASS CMCD VST sigma: four fixed-point vectors, including negative A+B
tests exit=0
```

Trzy łaty źródłowe przeszły `git apply --check --reverse` na drzewie roboczym. Osobna łata LTM44 przeszła `git apply --check` na bazowym ELF. Dane DMI i CPP zweryfikowano offline, bez potwierdzenia z urządzenia.

## Kompilacja Android

Polecenie uruchomione przez `build-host/run-ubuntu -C android-19` z `source build/envsetup.sh`, `lunch lineage_talkman-userdebug` i `m -j12` zatrzymało się przed kompilacją. [Pełne wyjście m](build-m.log)

```text
Build sandboxing disabled due to nsjail error.
Failed to listen for path logs: listen unix out/.path_interposer_log: setsockopt: operation not permitted
m exit=1
```

Użyłem istniejącego grafu Soong/Kati w tym samym kontenerze pod blokadą `out/.lock`. Celem było `libtalkman_windows_gamma`, `talkman-stock-awbd` oraz wszystkie 12 wrapperów `libchromatix_mot_imx230_cpp_*`. Po poprawce logowania LTM uruchomiłem ten sam build ponownie. [Pełne wyjście Ninja](build-ninja.log)

```bash
build-host/run-ubuntu -C android-19 /bin/bash -lc '
  flock out/.lock prebuilts/build-tools/linux-x86/bin/ninja \
    -f out/combined-lineage_talkman.ninja -j12 \
    libtalkman_windows_gamma talkman-stock-awbd \
    libchromatix_mot_imx230_cpp_{video,video_4k,video_ihdr,video_ihdr_4k,hfr_120,snapshot,snapshot_night,liveshot,liveshot_video_4k,liveshot_video_ihdr,liveshot_video_ihdr_4k,fullres_vf}
'
```

```text
[72/83] Install: out/target/product/talkman/vendor/lib/libchromatix_mot_imx230_cpp_video_ihdr_4k.so
[77/83] Install: out/target/product/talkman/vendor/lib/libtalkman_windows_gamma.so
[83/83] Install: out/target/product/talkman/vendor/bin/talkman-stock-awbd
Ninja exit=0
[5/6] Install: out/target/product/talkman/vendor/lib/libtalkman_windows_gamma.so
Ninja final exit=0
```
