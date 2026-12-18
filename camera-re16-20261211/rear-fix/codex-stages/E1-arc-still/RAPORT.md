# E1 · Tylny still ARC

Praca offline. Kopie plików wejściowych są w `orig/`. Przy pierwszej kopii brakowało katalogu docelowego. Stan wejściowy czterech plików HAL i jednej reguły polityki odtworzono, cofając pierwsze zmiany w kopii. Pozostałe pliki skopiowano przed edycją. R00 z 13.12 pokazuje, że już w RAW zmienia się ekspozycja: klatka odniesienia 33,323 ms / ISO 253, finalna 33,252 ms / ISO 139. W. 8848 i 8858 rozdzielają obliczenie Windows AEC od faktycznie wybranej natywnej ścieżki AUTO. ARC dostaje mniej światła jeszcze przed AWB i krzywą tonalną.

## A · Zewnętrzna siatka LSC

Windows w sześciu makernotach przekazuje `ExtLscMatrixExists=True`, 17×13, `ForcedExtLscMatrix=False`. `Icaros:0x101e12c0` zapisuje 4 płaszczyzny, a `0x10103b24` raportuje ich obecność. Archiwalny Analyzer Androida zgłaszał `GridExists=False`. Pomiary 49–60% środka pochodzą z gotowego JPEG R00 i nie izolują LSC od jasności RAW ani obróbki tonalnej.

`persist.vendor.camera.talkman.re16.archallsc=1` (0 domyślnie) zamawia mapę Clarka przy pełnym RAW16 IMX230. HAL nadaje mapę z finalnego metadata przed dostarczeniem CaptureResult. Icarosd przyjmuje mapy wyłącznie od UID kamery, przechowuje osiem ostatnich w RAM i przekazuje 17×13 przez istniejący worker tylko jeśli 64-bitowy timestamp dokładnie pasuje do pakietu aplikacji v1. Brak lub błąd mapy pozostawia zwykły Analyzer. Wersja v7 z siatką aplikacji pozostaje dostępna. **NIE 1:1 z Windows dla źródła gridu**. Clark publikuje swój wynik ISP, Windows używa CResults. Przez datagram dodatki nie blokują wątku wyniku HAL.

Próba A/B z dotychczasowym APK, scena A i kalendarz z R00, tył 4:3 bez zoomu. `arclsc=0`, `archallsc=0/1`, pozostałe ustawienia identyczne. Oczekiwane `RE16_ARC_HAL_LSC … sent=1`, `grid=matched`, `RE16_ARC_LSC input=Camera2 width=17 height=13` i obecna mapa wejściowa w Kurre. Zrzuty opisane na końcu. Moduły do późniejszego testu: `camera.msm8992.so`, `talkman-icarosd`, `talkman-icaros-direct-analyzer` i polityka vendor dla HAL passthrough. Diagnostyka potwierdzi dostarczenie 17×13 z użytym APK i stan Clarka na telefonie.

## B · Ekspozycja tylnego stilla

`qccamcore:0x48cc5c` dla etapu 5 kopiuje możliwości stilla z `+0x228` i ogranicza tryb Auto wartością `+0x2b8`. Replay z tylnym DCC 0006/05 i NVM właściciela odczytał 66 000 µs w tym polu. Wartości 40,006–51,413 ms są zaobserwowanymi czasami EXIF tyłu. Czas 30 ms w tym zbiorze pochodzi z przodu. R00, w. 8848 i 8858, pokazuje rozjazd wyniku solvera 16,006 ms z decyzją route=6. To starszy przebieg gałęzi VF.

`persist.vendor.camera.talkman.re16.arcstill=1` (0 domyślnie, wymaga `persist.camera.talkman.windowsae=2`) dodaje niezależny kontekst solvera dla tyłu z etapem 5. HAL używa świeżej próbki z tej sesji i zgodnym EV dla żądania tylnego pełnego RAW16+BLOB w trybie zdjęcie bez lampy i bez ZSL. Programuje czas, okres klatki z wymaganym marginesem IMX230 i czułość w domenie Clarka. Łatka aplikacji ustawia takie żądanie przy OFF i przy AUTO, kiedy już pominięto precapture, potwierdzono `AE_STATE_CONVERGED` i nie uruchomiono sekwencji lampy. AUTO wymagające błysku, ON i torch zostają w natywnym torze lampy. Nie ma pewnego sygnału przed migawką, który przewidziałby R00 (FLASH_REQUIRED, finalnie brak błysku). **NIE 1:1 z Windows dla przechwytywania i wyboru przy AUTO**. Algorytm AEC jest oryginalny, ale próbka pochodzi ze statystyk Androida. Polecenie HAL nie potwierdza zatrzaśnięcia ekspozycji w sensorze.

Build Kati+Ninja modułów przeszedł. Do próby: `camera.msm8992.so`, `libtalkman_windows_af.so`, `talkman-stock-awbd`, `talkman-icarosd` i APK z [łatką E1](talkman_camera_app-E1.patch). W scenach A i B testować OFF oraz AUTO osobno przy CONVERGED i FLASH_REQUIRED. Oczekiwane w ścieżce bez błysku: `RE16_REAR_STILL_SOLVER`, `RE16_REAR_STILL_REQUEST_APP`, `RE16_REAR_STILL_REQUEST`, potem `ARC_RAW_SIGNAL` z ekspozycją zgodną z wybraną nastawą w granicach kwantyzacji linii. Podgląd w AUTO może nadal pokazywać route=6. Zebrać także próbki z czasem krótszym niż 30 ms w mocnym świetle, przy automatycznej decyzji solver nie ma dolnego progu 30 ms.

## C · AWB, CCM i ton Analyzera (LUKA 8)

B/G 1,07 w R00–R12 jest powtarzalne, lecz seria nie wskazuje oddzielnie błędu gainów WB, CCM ani ekspozycji RAW. W przebiegu archiwalnym Analyzera są już osobne stashe AWB, CCM, Gamma, Statistics i LSC 33×25. `Icaros:0x10102f42–0x10102f70` czyta `Awb.Enable` i `Lsca.Enable`. `0x10103b76` czyta całkowite `Run3AAndLSCA.GlobalContrastMode` z domyślną wartością 0. `0x10104e9c` raportuje `UseAdaptiveRIControl=(strength != 100)` po obliczeniu sterowania RI z kalibracji oraz statystyk i ekspozycji klatki. To wynik obliczenia Icaros. Flaga w makernote nie jest parametrem, który należy wpisać w zadanie. Windows single ma RunAwb/RunLsca=True, RunAec=False, GlobalContrastMode=0 i w badanej próbie UseAdaptiveRIControl=True.

`persist.vendor.camera.talkman.re16.arcwin3a=1` (0 domyślnie) wybiera oryginalny Analyzer GPU z jawnymi `Awb.Enable=1`, `Lsca.Enable=1` i `Run3AAndLSCA.GlobalContrastMode=0` dla nieprzeskalowanego pojedynczego stilla tyłu. Zapewnia też wejścia ARC, w tym przysłonę 1,90 i odtworzony podział AG/DG/ISP jak w `arcgain`. CCM, krzywę i adaptacyjne RI nadal wylicza Icaros z RAW. **NIE 1:1 z Windows dla wejść i wyników**. ISO/50 i podział gainów są odtwarzane z metadanych Androida, a przy braku sprzętowego FlashPower jednoklatkowy worker podaje 0. Pomiar tej samej sceny jest potrzebny do oceny B/G, krzywej i winiety. Bez włączonego zrzutu Kurre log pokazuje ustawione przełączniki, a nie wartości wyliczonego RI ani krzywej.

Build ARM32 nowego workera z [reprodukowalnego skryptu](build-direct-analyzer.sh) oraz Kati+Ninja zakończony. Do próby: `talkman-icarosd` i `talkman-icaros-direct-analyzer`. W scenach A i C porównać `arcwin3a=0/1` przy tej samej ekspozycji i siatce. Oczekiwane `RE16_ARC_WIN_3A awb=1 lsca=1 contrastMode=0`, WB/CCM, gamma i kontrast w metadanych. Do odseparowania efektu gainów porównać też `arcwin3a=0, arcgain=1`. Zestawić B/G oraz R/G neutralnych pól, obie krawędzie krzywej i naroża przy tym samym oknie i oświetleniu.

## D · EXIF zgodny z klatką RAW

R00 w. 8889 raportuje ISO 139 i 33,252482 ms dla finalnego RAW. JPEG ma ISO 125, tak samo jak pozostałe R01–R12. Stary zapis ARC kopiował parametry kodera natywnego, choć renderował inny bufor. [Odczyt sceny i EXIF](../../scene-fixes/logs/scene-evidence.txt)

[Łatka APK](talkman_camera_app-E1.patch) odrzuca pojedynczy RAW ARC, gdy znacznik obrazu różni się od `SENSOR_TIMESTAMP` jego wyniku. Oba warianty zapisu EXIF ustawiają czas, ShutterSpeedValue w APEX oraz czułość z tego wyniku. Prop niepotrzebny, bo przypisanie parametru innej klatki jest błędem. Czułość pozostaje w domenie Camera2 (nominalna baza 50), a czas w EXIF jest z CaptureResult przed zaokrągleniem do µs w pakiecie. Wieloklatkowe wyniki zachowują zasady dotychczasowe. Kompilacja wszystkich źródeł Java i istniejące testy aplikacji przeszły. Na telefon potrzebny APK z łatką podpisany kluczem właściciela. W scenach A i B porównać `ARC_RAW_QUEUED`, nagłówek pakietu i `ExposureTime`/ `ShutterSpeedValue`/ `ISO` końcowego JPEG. `ARC_RAW_UNMATCHED` oznacza zachowanie natywnego JPEG. Zapis na telefonie pozostaje do sprawdzenia.

## Przechwyt i weryfikacja offline

[Procedura A/B na telefonie](PRZECHWYT.md) opisuje zrzut pakietu RAW16, Kurre, wejściowej siatki LSC, podglądu, JPEG i logów oraz porównanie z Windows w scenach A, B i C. Zrzuty są opcjonalne, korzystają z `persist.camera.talkman.arcdump` i `re16.arcdiag`, domyślnie wyłączonych.

- **PASS**, A i C. Host sprawdził dopasowanie pełnego znacznika nanosekundowego, odrzucenie rozbieżności o 1 ns i eksport 884 wartości. Unicorn wykonał oryginalny writer `0x101e12c0` dla wszystkich płaszczyzn, potem zweryfikował typy i wartości trzech nowych wpisów Analyzera. Test transportu z rzeczywistymi poświadczeniami pominął `SO_PASSCRED`, które piaskownica blokuje. Binding datagramu i dostarczenie danych w domenach Androida wymagają próby telefonicznej. [Test HAL LSC](test-hal-lsc.log) · [Test writera](test-icaros-lsc.log) · [Replay E1](test-e1.log)
- **PASS**, B. Oryginalny solver tyłu z DCC/NVM, etap 5, cztery kontrolowane poziomy BG na geometrii nagranego wejścia. Czasy 66,000 / 45,796 / 32,015 / 19,539 ms. To reakcja na poziom wejściowy w replayu. Brak danych BG/BHIST z odpowiadających referencjom Windows ujęć R00, więc nie da się offline wykazać nastawy tej konkretnej sceny. [Replay E1](test-e1.log)
- **PASS**, D. `patch -p1` na kopii źródeł, pełny javac, test ostrości i **163** testy JUnit. Zapis finalnego JPEG na Androidzie do sprawdzenia według procedury. [Log aplikacji](app-tests.log)
- **PASS**, wszystkie trzy wymagane regresje zakończyły się kodem 0. [codex-p2](reg-codex-p2.log) · [neon-p3](reg-neon-p3.log) · [front-colour-start](reg-front-colour-start.log)
- Standardowe `m -j12` przerwał piaskownicowy błąd `setsockopt`. W tym samym kontenerze użyto Kati i Ninja z tym samym lunchem. Zabrakło Pythona 2.7 dla kompilacji polityki, więc w tym przebiegu tymczasowy shim uruchomił helper przez Pythona 3 z plikiem tymczasowym otwartym w trybie tekstowym. Narzędzia polityki Androida wykonały kompilację i weryfikację, także `sepolicy_neverallows`. [Log m](build-m.log) · [Moduły](build-kati-ninja-modules.log) · [Końcowy build](build-final.log) · [Polityka i neverallow](build-policy-precompiled.log)

Pliki do wgrania w późniejszym teście pochodzą z `android-19/out/target/product/talkman/vendor/`.

- `lib/hw/camera.msm8992.so`
- `lib/libtalkman_windows_af.so` i `bin/talkman-stock-awbd` dla AEC
- `bin/talkman-icarosd` i `bin/talkman-icaros-direct-analyzer`
- `etc/selinux/vendor_sepolicy.cil` i `etc/selinux/precompiled_sepolicy` dla datagramu LSC w HAL passthrough
- Do próby zmian aplikacji potrzebny jest APK zbudowany z [łatki E1](talkman_camera_app-E1.patch) i podpisany kluczem właściciela. Łatka jest samodzielna względem drzewa źródłowego `publish-prep/repos/talkman_camera_app`. Zawiera poprawkę EXIF z tej samej ścieżki co runda scene-fixes. Przy łączeniu łatek jej wspólne fragmenty EXIF należy nanieść raz.

## STAN ETAPU: niedokończone

Implementacja próbna, build, regresje i procedura są gotowe. Zostały pomiary na telefonie potwierdzające dostępność siatki z Clarka, rzeczywiste czasy klatek i EXIF oraz zgodność barw, winiety i tonu z Windows. Zachowanie AUTO przy FLASH_REQUIRED bez finalnego błysku, źródło siatki CResults i wiązanie fizycznych gainów z konkretnym RAW nadal pozostają lukami.
