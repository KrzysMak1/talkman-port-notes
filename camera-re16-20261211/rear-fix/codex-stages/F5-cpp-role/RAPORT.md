# F5 · punkt 12 · specjalne role CPP tylnego IMX230

## Diagnoza i źródło parametrów

Brief wymienia pięć brakujących ról. W drzewie wejściowym P4 już obsługuje wszystkie sześć przez `re16.cppext`. W trybie 1 zostawia progi gainu Clarka, w trybie 2 używa progów Windows. Zwykłe `re16.cpp=1` omija całą szóstkę. Bez cppext obowiązują m.in. `winasf=2` i `winwnr=2` (vendor.prop w. 76–77). Wówczas configure_wnr_fit zmienia tylko profil i blend Y oraz trigger. Brakowało niezależnego przełącznika pięciu ról i bezpośredniej kontroli ich wyniku względem PE.

W `phone/scene-1217/B-bez-nowych/logcat.txt` w. 3114 i 3406 są `TALKMAN_CPP_PROFILE snapshot` oraz `video re16Asf=1 re16Wnr=1`. W tekstowych logach phone nie znalazłem potwierdzenia załadowania pięciu specjalnych dostawców. Ciemna scena sama w sobie nie dowodzi wyboru snapshot_night.

WinCore `0x428dbc–0x428e12` żąda CPP 0x0304. W qccamrearsensor_primarySMIApp8992.sys dyspozytor `0x402138`, tablica `0x402178`, op `0x72` → `0x402540–0x40256a` zwracają wspólne 0x884c B z VA `0x449ca8` (plik +0x47aa8, SHA-256 `c1a677823e8cbdccb9590272239a989f1558807c87111135d6af93c2f338a722`). Nie ma tu pięciu selektorów DCC. CMCD `0x449cdc` zasila VST. Dla CPP źródłem są statyczne krzywe ASF 9×9 (`0x508b0c`) i WNR HW420 (`0x506dd4 → 0x5062c4`). Pary gainu obu tabel odczytane z PE wynoszą 1,4–1,68 / 1,8–2,16 / 2,4–2,88 / 4–4,8 / 8–9,6 / 16–19,2.

## Zmiana i wynik końcowy

W [talkman_cpp_chromatix.c](../../../../android-19/vendor/msft/talkman/talkman_cpp_chromatix.c) `persist.vendor.camera.talkman.re16.cpproles=1` ma pierwszeństwo przed cppext, winasf i winwnr dla poniższych pięciu ról. Brak propa, 0 i każda wartość inna niż dokładne 1 pozostawiają poprzednie zachowanie. Istniejące video_ihdr nadal korzysta z cppext. F5 korzysta z funkcji P1 i danych z talkman_cpp_re16_data.h. Uzupełnia też dwa końcowe pola ASF opisane niżej. Niezależnie wymagane są bajty sterujące 1 pod +0x13f0 i +0x6fbc. Trasy w [XML](../../../../android-19/device/msft/talkman/camera/mot_imx230_chromatix.xml) są już podłączone i identyczne w obu partycjach.

| Rola | Wybór XML | Zmienione bajty ASF / WNR względem dawcy | Różnice poza wierszami względem Windows |
|---|---|---:|---:|
| video_ihdr_4k | 6 Preview, Video | 2769 / 558 | 1080 |
| hfr_120 | 4 Preview, Video, Snapshot, Liveshot | 5205 / 319 | 1080 |
| snapshot_night | SCENE_NIGHT, Snapshot | 3012 / 498 | 1883 |
| liveshot_video_ihdr | 5 Liveshot | 2499 / 519 | 1883 |
| liveshot_video_ihdr_4k | 6 Liveshot | 2718 / 549 | 1080 |

[Przed zmianą](logs/red.log) brak reakcji na prop, 3315 B różnic dla video_ihdr_4k w samym zakresie P4, 3327 B po uwzględnieniu końca ASF. [Po zmianie](logs/green.log) wszystkie pięć zgodne w 6 × 0x9b0 B ASF od +0x13f4 co 0x9b0 i 6 × 0xe0 B WNR od +0x6fc0 co 0xe0, w tym progi, jądra, LUT, limity, Y/Cb/Cr i blend. Ostatnie 8 B każdego wiersza WNR już jest identyczne u wszystkich pięciu dawców. Łącznie 16224 B na rolę 1:1 z Windows. Całe 34892 B zgodne ze wzorcem dawcy z podmienionymi wierszami. Poza nimi 0 zmian względem dawcy. **NIE 1:1 z Windows** dla pełnego bloku i obrazu. Zostają m.in. skala i wybór strumienia Clarka. W WinCore `0x5083ea` pobiera wartość z metody +0x49c. Wartości 0–5 i 9 prowadzą przez `0x50843e → 0x5091bc`. Dla pozostałych `0x50840c–0x508436` wybiera wariant `0x508fbc` według progów 2048×1536 i 4000×3000. [Test gałęzi od 0x5083f0](logs/stream.log) potwierdził ten wybór dla 12 wartości i 6 par wymiarów. Brak dowodu mapowania tych wartości na role XML. Nie przenosiłem tej gałęzi. Test P1 porównuje konsumentów na wspólnym wejściu Windows (200 kombinacji ASF, znany wyjątek LUT przy 0,20 i coring poniżej 0,7, 18 triggerów WNR przy neutralnej skali).

## Dwa końcowe pola ASF

[Pierwsza wersja](logs/initial-host.log) zachowywała za P4 ostatnie 8 B wiersza ASF. [Test całego wiersza](logs/red-tail.log) wykazał błąd na HFR. WinCore `0x508ec6` tworzy bazę +0x1d80, a `0x508f20/26` odczytuje +0x1c/+0x20, czyli +0x1d9c/+0x1da0 względem bloku. Dalej `0x5091bc` pakuje pola [0x266/0x267] w Q4. [Próba różnicowa w Unicorn](tests/arm.py) zmienia osobno każdy float z 0 na 0,9375. W obu binariach wynik rośnie z 0 do 15, odpowiednio pod +0xe/+0xf w Windows i +0x28d/+0x28e w stanie Clarka.

PE ma dwa zera we wszystkich sześciu wierszach. F5 ustawia dokładnie te osiem bajtów po dotychczasowym zakresie 0x9a8, za tym samym propem i kontrolą ASF. W video_ihdr_4k, hfr_120 i liveshot_video_ihdr_4k pierwszy float dawcy wynosił 0,9375. Względem cppext=2 zmienia się 12 bajtów w każdej z tych ról. W snapshot_night i liveshot_video_ihdr wynik już był identyczny z cppext=2. Nie rozszerzałem zakresu zapisu w P1/P4 ani na przodzie.

[run-checks.sh](run-checks.sh) i [wynik](logs/verified.log) · rc=0. Test C z prawdziwym .incbin i pthread_once porównuje 16 profili z kopią sprzed F5, w tym brak propa, 0, 1, 2, 10, true, kolizje z dotychczasowymi propami oraz osobne i łączne blokady ASF/WNR. Drugi test uruchamia w Unicorn op 0x72 oraz load_chromatix z 16 wynikowych ELF ARM32 z atrapami importów. Dla każdej nowej roli 9 gainów × 3 skale. Wszystkie 135 stanów ASF od Clarka (0x157f0, pierwsze 0x964 B) identyczne z wynikiem **tego samego Clarka** po podaniu całego bloku Windows. Regresja P4 cppext/frontasf przeszła.

## Build i moduły

[build.sh](build.sh) · lineage_talkman-userdebug, -j12. [Soong](logs/m.log) zwrócił setsockopt EPERM na out/.path_interposer_log. [Ninja](logs/ninja.log) z istniejącego grafu zbudował wszystkich 16 dostawców współdzielących plik C, [powtórka](logs/ninja-final.log) bez zadań. Kopie w orig/ ze ścieżkami od work. Do próby F5 wystarczy pięć bibliotek z vendor/lib w android-19/out/target/product/talkman. Pozostałe przebudowane kontrolnie. [Pełne SHA-256](modules.sha256).

| Moduł | SHA-256, 16 znaków | Próba F5 |
|---|---|---|
| `libchromatix_mot_imx230_cpp_fullres_vf.so` | `7e120c52fddb8a72` | kontrola |
| `libchromatix_mot_imx230_cpp_hfr_120.so` | `22b4eeff9a14be4c` | tak |
| `libchromatix_mot_imx230_cpp_liveshot.so` | `010dd4c22a7e62a0` | kontrola |
| `libchromatix_mot_imx230_cpp_liveshot_video_4k.so` | `40f9d8a827b4c646` | kontrola |
| `libchromatix_mot_imx230_cpp_liveshot_video_ihdr.so` | `182e80f899f6b6a4` | tak |
| `libchromatix_mot_imx230_cpp_liveshot_video_ihdr_4k.so` | `b6695a76472c1753` | tak |
| `libchromatix_mot_imx230_cpp_snapshot.so` | `5f1030572861c1c9` | kontrola |
| `libchromatix_mot_imx230_cpp_snapshot_night.so` | `e51524faf1d96cf5` | tak |
| `libchromatix_mot_imx230_cpp_video.so` | `01a1dc92ce90f793` | kontrola |
| `libchromatix_mot_imx230_cpp_video_4k.so` | `63c9b46934c20f91` | kontrola |
| `libchromatix_mot_imx230_cpp_video_ihdr.so` | `aec8364ae3f46fa3` | kontrola |
| `libchromatix_mot_imx230_cpp_video_ihdr_4k.so` | `1adec794e6401fe5` | tak |
| `libchromatix_ov5693_cpp_liveshot.so` | `dc6cfa77f9cb6199` | kontrola |
| `libchromatix_ov5693_cpp_preview.so` | `6df89a56427d1514` | kontrola |
| `libchromatix_ov5693_cpp_snapshot.so` | `f2fa170eb5e4521b` | kontrola |
| `libchromatix_ov5693_cpp_video.so` | `7089067859708aa7` | kontrola |

## Telefon

Test odłożony. Według [SCENA-TESTOWA.md](../../../SCENA-TESTOWA.md) statyw, zasilanie, bez lampy. Dla każdej pary ta sama geometria, ekspozycja i pozostałe propy, cppext=0, winasf=winwnr=2. Najpierw cpproles=0, potem 1, po każdej zmianie restart procesu kamery ze względu na pthread_once. A z drobnym drukiem i tkaniną dla HFR 120, C z oknem i cieniem dla iHDR 4K oraz zdjęć w trakcie nagrania iHDR zwykłego i 4K, B dla natywnego zdjęcia SCENE_NIGHT bez ARC. Dodatkowo zwykłe wideo, video_ihdr oraz przód jako kontrole.

Przy 1 oczekiwane `TalkmanCPP: TALKMAN_CPP_PROFILE <rola> re16Asf=1 re16Wnr=1 cpproles=1 trigger=windows` dla każdej z pięciu nazw z tabeli. Przy 0 z ustawieniami próby `TALKMAN_CPP_PROFILE <rola> role=… asf=2 wnr=2 trigger=aec_gain`. Zachować logcat od startu, indeks sensora i aktywny strumień, gain/ISO, czas, FPS, YUV/PNG, MP4 i natywne JPEG. Ocenić szum Y/Cb/Cr, ostrość druku, fakturę, halo, płynność oraz powrót do wizjera. Zapis o ładowaniu biblioteki nie potwierdza użycia jej przez konkretną klatkę. Przy braku dostępnego trybu odnotować brak pokrycia. Nie wymuszać trybów matrycy.

## Regresje

[regress.sh](regress.sh) zachowuje kody zakończenia oryginalnych skryptów. Bez zmian w F1–F4. Po uzupełnieniu końca ASF powtórzyłem F5 i cały zestaw COMMON. Po zmianie skryptu zbiorczego ponowiłem również testy wcześniejszych etapów na końcowym drzewie.

- [COMMON](logs/regress-common.log) · codex-p2, neon-p3 i front-colour-start rc=0.
- [Etapy F](logs/regress-prior.log) · F1, F1b i F4 rc=0. [F4](logs/F4-isp-bpc-clarity.log) potwierdził cztery SHA i regułę KGSL.
- [F2](logs/F2-poziom1.log) rc=1 tylko na test-artifacts.py:22, [F3](logs/F3-dng-pomiar.log) rc=1 wyłącznie na SHA libtalkman_windows_gamma.so i camera.msm8992.so. [Kontrola z F4](logs/prior-f4.log) rc=0. Użyłem test-prior.sh z F4 z przekierowaniem logu do F5. Po wyłączeniu z porównania dokładnie jednej reguły KGSL test artefaktów F2 przechodzi. F3 z 4 oryginalnymi SHA i 2 z manifestu F4 przechodzi w całości.
- [E5](logs/E5-la40-color.log) rc=1 w srgb-offsets-test i la40-consumer-test, [powtórka](logs/E5-host.log) rc=0 z adapterem F1b odczytującym własną pamięć w tych dwóch testach. [Pomiar piaskownicy](logs/host-limits.log) potwierdził EPERM dla process_vm_readv.
- [E8](logs/E8.log) rc=1. Identyczne linie FAIL jak w F4. Wzorce icarosd sprzed F3 i polityk sprzed F2/F4 są archiwalne. ASan/UBSan, blokady oraz JUnit 167/167 przeszły. Test komunikacji nie wystartował, 32-bitowy demon kończy się SIGSYS, a bind AF_UNIX zwraca EPERM. Filtr F1b [wykluczył](logs/archives-excluded.log) przed odczytem trzy porównania z rear-fix/deploy-* w E8 i zagnieżdżonym E7 zgodnie z COMMON. [Oddzielnie](logs/baselines.log) potwierdziłem cztery dodane reguły E8 względem lokalnej kopii z telefonu, SHA lokalnego boot.img, ramdisk, parametry i jądro Hill.

## STAN ETAPU: zakończony offline

Punkt 12 wykonany. Domyślnie cpproles=0. Pełna regresja E8 pozostaje niezaliczona. Wybór pięciu ról w sesji i efekt na obrazie wymagają telefonu. Próba trafiła do [Testów odłożonych](../../../KOLEJKA-1do1.md), zaktualizowana [luka 22](../../neon-p3/LUKI.md). Bez ADB, flashowania i commitów.
