# F3 · DNG i pomiar workera · 18.12.2026

Praca offline. Kopie sprzed edycji w orig/ ze ścieżkami od work/. Wszystkie krótkie nazwy re16.* mają prefiks persist.vendor.camera.talkman. Wartość domyślna 0.

## 7. E9a · Analyzer GPU

**Przyczyna i dowód.** W R00–R12 E4 mierzył 4,79–7,45 s dla Analyzer. run_pipe_z liczył czas od fork do wait, wyciszał stdout/stderr. Taki pomiar nie rozdzielał kosztu mapowania, uruchomienia silnika i wykonania zadania. Icaros 0x100b7c98 inicjuje silnik z InitializeDevice i InitializeShaders przed odczytem pakietu. Następnie 0x100b8084 zaczyna zadanie, 0x100b899c to Feed, 0x100b9098 rezerwuje wynik.

**Zmiana.** build-direct-analyzer.sh bazuje na generatorze F1b. instrument.py zmienia wyłącznie tymczasowe kopie harnessu i mostu GLES. re16.arcdiag=1 przekazuje CLOCK_MONOTONIC sprzed fork i wybiera wersję pomiarową bez zoomu dla pojedynczego Analyzer. Pozostawia wybór 3A, LSC i wyjścia memfd dotychczasowym propom. Przy 0 brak nowych odczytów zegara, logów i synchronizacji GL, w direct pozostaje sprawdzenie zmiennej środowiska i warunki. Brak dodatkowego glFinish. RE16_ARC_TIME w logu procesu zawiera czasy od start_us do output_us, PID łączy je z worker_ms i copy_us procesu nadrzędnego. E8 v8 ma osobny jpeg_us (fork do zakończenia kodera). W ścieżce bez direct koszt zapisu pliku jest w output_us, kopiowanie do memfd w copy_us. Bez v8 JPEG wykonuje APK. HDR, FnF i zoom nie są objęte pomiarem wewnętrznym.

**Pierwsze przebiegi** w ms, logs/FA1.log i A1.log. F1b, oryginalny ARM, Unicorn, Mesa llvmpipe bez cache, VCOMP=1, bez zrzutów tekstur. Pełne FA 2592×1944 z mapą i A 5344×3744 z pakietem odtworzonym z DNG. Oba rc=0, NV12 identyczny z FA-fixed i A F1b. Kontrola tests/probe.sh rc=1 przed, rc=0 po. Build ARM rc=0.

| Ujęcie | start Pythona do main ARM | PE + CRT | kalibracja do init | init | EGL | compile | link | przygotowanie po init | Feed | reserve | memfd | JPEG host |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| FA | 103,864 | 283,842 | 12,080 | 107,241 | 29,980 | 14,165 | 14,168 | 331,210 | 11147,894 | 0,757 | 1,497 | 44,027 |
| A | 113,495 | 257,623 | 13,390 | 98,863 | 29,039 | 12,446 | 13,732 | 406,077 | 17378,964 | 0,762 | 6,374 | 155,039 |

EGL i sumy 30 kompilacji oraz 22 linkowań z kontrolą statusu są zagnieżdżone w etapach głównych. Nie dodawać ich drugi raz. Start obejmuje importy i odczyt danych hosta. Zapis NV12 używa rzeczywistego pwrite na memfd hosta przez ABI emulatora. JPEG to osobny pomiar rozplotu NV12, rozszerzenia chromy, Pillow q95 4:2:0 i zapisu do kolejnego memfd. **NIE 1:1 z Windows** ani sprzętowym JPEG E8. To czas ścienny w emulacji, bez rozdzielenia GPU i CPU telefonu. Wynik nie uzasadnia oszacowania zysku na Adreno.

**Telefon.** Sceny A i B ze SCENA-TESTOWA.md, AUTO lampy wyłączone, 10 zdjęć każdą kamerą, bez zoomu, takie same propy 3A i LSC, arcdiag 0/1 po restarcie usług. Porównać arcdirect 0/1, E8 v8 osobno, ARC_STAGE, RE16_ARC_TIME, ARC_REQUEST status=0, SHA NV12 tego samego RAW, temperaturę, logcat z PID, czasy migawki, pliku i powrotu wizjera. Zebrać pakiet, mapę i Kurre. Moduły talkman-icarosd i talkman-icaros-direct-analyzer, końcowe SHA poniżej.
### Seria końcowa E9a

measure.sh 10 rc=0. Każde uruchomienie w świeżym procesie. Mediana / p90 w ms, p90 jako 9. obserwacja po sortowaniu.

FA 10/10 rc=0, NV12 SHA-256 `a5762e0bbbfeccc93e074c1e6aade38452465aa4505f84467e80b1fe040171d3`.

A 10/10 rc=0, NV12 SHA-256 `44361d0b4e963b16c3ecbc01877b6d1148c57c3858cd98c21d1c57f91e4e82b2`.

| Etap | FA | A |
|---|---:|---:|
| start | 85,677 / 108,917 | 110,992 / 125,899 |
| pe | 256,720 / 260,007 | 256,174 / 260,506 |
| calib | 10,722 / 10,870 | 13,361 / 13,458 |
| init | 96,290 / 97,438 | 98,716 / 101,822 |
| egl | 27,629 / 28,084 | 28,745 / 29,686 |
| compile | 12,460 / 12,932 | 12,546 / 13,061 |
| link | 14,153 / 14,356 | 14,197 / 14,599 |
| setup | 301,802 / 304,325 | 405,805 / 414,456 |
| feed | 11173,340 / 11331,155 | 17378,722 / 17488,537 |
| reserve | 0,766 / 0,784 | 0,771 / 0,786 |
| output | 1,597 / 1,837 | 6,288 / 6,465 |
| jpeg | 43,945 / 45,896 | 158,797 / 160,313 |

## 9. K1 · parametry RAW

**Przyczyna.** HAL tłumaczył SENSOR_SENSITIVITY przez ISO/50. W scene-1217/FA log w. 7353–7775 i dngwin-meta-front.bin dla 1133526440334 ns dają AG/DG 1024/256. Samo ISO 200 nie dowodzi takiego podziału. qccamcore 0x459bd2 oblicza iloczyn Q8 dla 0x449cdc → 0x4db9fc, a 0x44a4fc wybiera inną tabelę czerni przy DG > 256. Pojedynczy ostatni ACK ma tylko czas zakończenia ioctl.

**Zmiana.** Dla re16.dngwin=1 i nowego re16.dngregs=1 obserwator IFACE przekazuje PIX_EPOCH0 (0x08000300) do załadowanej biblioteki ACK. Bez dodatkowych ioctl. Identyfikator urządzenia, generacja, 17/16 wpisów i jednakowe cztery DG z 0x020e–0x0215 wymagane. AG z 0x0204/05, IMX230 zaokrągla 131072/(512−kod), Ducati obcina 65536/(256−kod) tak jak w gain_snapshot. IPC przez 32 sloty dng-pix-{rear,front}.bin z sumą FNV. HAL wymaga równego numeru bufora metadanych i PIX oraz dokładnie epoch_ns = RAW_ts + ET + activeRow_ns. Potwierdzenie Clark 0x17cc8 → 0x1dec2 w camera-parity-20261113/full-plan/isp-frame-events-20261116/integrated/timestamp-provenance.json, m.in. tył frame 7, 60977363039000 = 60977343080614 + 19949480 + 8906 i przód frame 8, 61184622581000 = 61184612564084 + 10001488 + 15428. Numer bufora RAW wynosił w obu 3, nie nadaje się do tego połączenia. Nowa flaga 0x20 w rekordzie DWM1 oznacza źródło rejestrowe. Oba końce wymagają aktualizacji.

**Granica dowodu. NIE 1:1 z Windows.** Kody są dokładnymi wartościami zakończonych zapisów. Zgodność okresu integracji z ET w granicy jednego wiersza i niezmienione AG/DG przez cztery kolejne zdarzenia PIX są zabezpieczeniem heurystycznym. Brak sprzętowego identyfikatora zastosowania rejestrów. Zmiana gainu, brak ciągłości, tryb z przesunięciem integracji, nieznane zegary, błąd transportu lub niedopasowanie pozostawiają jawnie oznaczone obliczenie E5. Nie ma gwarancji pomiaru dla każdej klatki w przejściu AE.

**Testy.** tests/gains.c rc=1 przed dodaniem nagłówka, następnie 0, po dodaniu obu historycznych par także 0. Zastosowano kontrolowane rejestry, sprawdzono zmianę generacji, luki, zły czas, numer, profil, ET, korupcję każdego bajtu. luka28/tests/test_dngwin.py rc=0, 13 ISO Clark, po 26 wektorów i 7 temperatur dla obu sensorów w Unicorn. Pierwsze m rc=1 (socket Soong), Ninja rc=0, 34/34. Moduły libtalkman_sensor_ack.so, libtalkman_windows_gamma.so, camera.msm8992.so oraz zgodny talkman-icaros-dng.

**Telefon.** Restart HAL i demona, sceny A/B AUTO i ręczne ISO 50, 200, 400, 800 oraz jasne→ciemne. Porównać dngregs 0 i 1 z dngwin=1. Zebrać logcat z RE16_DNG_GAIN source=registers-pix lub iso-fallback, FRAME_META, KERNEL_WRITE_SUCCESS, AVC, oba pliki dng-pix i dngwin-meta, RAW, DNG, JPEG. Sprawdzić czas PIX, pola Q8, tagi 50714 i 51041, poziom zakrytego RAW oraz odsetek dopasowań. Zmiana ekspozycji nie może odziedziczyć poprzedniej pary.

## 10. I5/K2 · DNG przodu

**Przyczyna i dowód.** QCamera3HWI już publikuje rekord camera=1 (FA, slot 2, ts 1133526440334, flags=31, AG/DG 1024/256, BLC 66, neutral 158/128, 128/128, 56/128). Usługa dopuszczała obie kamery, ale worker v5 wymagał 5344, Bayer=2 i profilu tyłu. RawImage.java z E5/E8 przy obecności klucza dngWin omijał v5. Windows Icaros 0x1019d1a8 konfiguruje CDCC/NVM, 0x101e12c0 przyjmuje mapę, a 0x10118d46–0x10118d66 warunkuje użycie LSCA. Główny dowód to para output.dng i output-metadata.kurre z camera-parity-20261113/full-plan/hdr-framework/original-dng-subsecond-fixture-front-20261116 (oryginalny Analyzer, sztuczny RAW 640×480, SHA DNG ff3deb274bfa0ecb). Nie jest to zdjęcie z telefonu Windows.

**Zmiana.** re16.dngfront=1 razem z re16.dngwin=1, persist.camera.talkman.arc_dng=1 po stronie usługi i persist.debug.lumia.arc_dng=1 w APK. Dla tej opcji HAL nie dodaje frontowego klucza kierującego E5/E8 do DngCreator. Zostawia standardowe metadane do powrotu po błędzie. Nie zmieniano APK. Wymagany pakiet 2592×1944 RAW10 w RAW16, Bayer=1, fabryczny DCC Ducati 1388471 B FNV 5ff5ae0d, poprawne NVM przodu i pełny rekord przedniej kamery z tym samym czasem. Bez niego kod 74 i powrót aplikacji do DngCreator. GRBG 01 00 02 01, cztery BlackLevel, wspólne S/O, neutral klatki. Jak w próbce Icaros tylko ColorMatrix1 jednostkowa i illuminant 0. Nie narzucono macierzy tyłu. **NIE 1:1 z Windows** dla całego TIFF, transportu i uznania profilu z próbki za właściwy dla wszystkich scen. Port nadal ma jeden IFD RAW16, bez miniatury Windows.

**Mapa.** Przy re16.frontcolor=1, pojedynczym Analyzer i dopasowanym wejściu F1b usługa bierze z jego Kurre wynik LSCA 33×25. Surowe 17×13 Camera2 nie jest formatem z badanego Windows. Cache ostatniej mapy dng-front-lsc.bin jest wymieniany atomowo, ma timestamp i FNV. Gdy DNG powstaje wcześniej, po podmianie lub uszkodzeniu cache, powstaje plik bez tego tagu. Brak kopiowania mapy innego RAW. Tag 51009 ma 13572 B, cztery GainMap big endian B, Gb, Gr, R o początkach (1,0), (1,1), (0,0), (0,1). Pierwsza próba porównania rc=1 wykryła zamianę B i Gb. Po poprawce identyczne wszystkie bajty wobec oryginalnego kodera dla 640×480. Dla FA-fixed potwierdzono wszystkie 3300 wartości oraz wymiary 2592×1944. Oczekiwany wygląd kolorów wymaga walidacji.

**Testy.** tests/front.sh w przygotowaniu rc=2 (brak nowego nagłówka, następnie skryptu), porównanie rc=1 → 0. Rzeczywisty worker hosta ASan/UBSan, oryginalna para Icaros, FA oraz błędne pola, stare czasy, zła kalibracja, plik skrócony, checksum, bramki 0, brak mapy. Potwierdzono identyczny RAW i wyjściowe S/O, neutral i czerń z rekordu. FA ma registers=0, nie jest pomiarem K1 na sprzęcie. Moduły camera.msm8992.so, talkman-icarosd i talkman-icaros-dng oraz Analyzer F1b/F3.

**Telefon.** Sceny B i A, osobne starty usług z dngfront 0/1 i ustawieniami wyżej. Bez zoomu, JPEG+DNG, przed zapisaniem DNG sprawdzić w kolejności logów RE16_ARC_HAL_LSC sent=1, grid=matched camera=1, RE16_DNG_LSC saved=1, DNGWIN_META match=1 source=hal camera=1 opcode=1, ARC_DNG status=0 i DNG_APPLIED. Sprawdzić zgodność raw_ns. Powtórzyć bez renderu lub z brakiem siatki (opcode=0). Zebrać log, DNG, JPEG, dngwin-meta-front.bin, dng-front-lsc.bin, pakiet, Kurre i mapę F1b. Sprawdzić dng_validate -v, CFA, cztery czernie, neutral, mapę, piksele, biel i rogi po wywołaniu.

## STAN ETAPU: zakończony offline

**E9a** · W dodatkowej próbie Mesa dla obu kamer (rc=0) do końca init było 30 kompilacji i 0 linkowań. Wszystkie 22 linkowania nastąpiły później. **K1 częściowo** · HAL może użyć rejestrów bez ISO. Test z kontrolowanym ACK dla czasu FA przeszedł od PIX przez DWM1 do DNG (rc=0). AG/DG 1024/320 dały BlackLevel 64 wobec 66 dla 1024/256 przy identycznym RAW. Fizyczne zastosowanie nastaw wymaga telefonu. **I5/K2** · Zgodność OpcodeList2 potwierdzona dla próbki. Bez dopasowanej mapy przed zapisem DNG tag jest pomijany. Testy sprzętowe są w [kolejce](../../../KOLEJKA-1do1.md).

**Build** · Analyzer ARM rc=0. `m -j12` rc=1 (piaskownica, gniazdo Soong, `setsockopt EPERM`). Ninja z istniejącego grafu rc=0/0/0/0 (34, 15, 20 kroków i kontrola bez zmian). [modules.sha256](modules.sha256) względem `android-19/out/target/product/talkman/`, `sha256sum -c` rc=0, 6/6.

| Moduł | SHA-256 (16 znaków) |
|---|---|
| `vendor/bin/talkman-icarosd` | `1d7d81949d81aea0` |
| `vendor/bin/talkman-icaros-dng` | `a19df8b20a59b0f9` |
| `vendor/bin/talkman-icaros-direct-analyzer` | `100803b4a73a0792` |
| `vendor/lib/libtalkman_sensor_ack.so` | `5af1e2e57681a0bb` |
| `vendor/lib/libtalkman_windows_gamma.so` | `0cdec8699d253537` |
| `vendor/lib/hw/camera.msm8992.so` | `e84a053369c70c9a` |

**Końcowe wyniki run-checks.sh** · Kody skryptów przed uwzględnieniem prób pomocniczych. [F3](logs/F3-verified.log) · [regresje](logs/regress.log) · [E3 i E7](logs/regress-extra.log) · [ograniczenia hosta](logs/host-limits.log).

| Etap | rc | Wynik |
|---|---:|---|
| F3 | 0 | Powtórny replay FA/A, K1, DNG przodu, ASan/UBSan i DNG E5 991/991 |
| F2 | 0 | W tym aktualna polityka SELinux |
| F1 | 0 | OK |
| F1b | 0 | OK |
| E5 | 1 | Tylko piaskownica. `process_vm_readv` na własnym procesie zwraca EPERM. sRGB i LA40 przeszły z adapterem F1b, całe E5 z adapterem rc=0. |
| E7 | 1 | Wyłącznie dwa porównania boot z wyłączonym archiwum. Lokalne SHA, ramdisk, kernel i parametry rc=0. |
| E8 | 1 | Oczekiwane różnice SHA sepolicy po F2 i icarosd po F1b/F3. Ponadto ograniczenia hosta, wyłączone porównanie archiwalne i rc=1 z E7. |
| E3 | 0 | OK |
| codex-p2 | 0 | OK |
| neon-p3 | 0 | OK |
| front-colour-start | 0 | OK |

**E8** · Różnice SHA wynikają ze zmian kodu i polityki. W piaskownicy build hosta rc=0, demon 32-bit kończy się sygnałem SIGSYS (−31), osobna próba bind AF_UNIX zwraca EPERM. Test end-to-end nie doszedł do wymiany danych. Testy logiki i blokady przeszły. Porównania archiwalne E7/E8 zatrzymano przed odczytem (rc=125 pojedynczej kontroli). Lokalna kontrola czterech reguł E8 rc=0. Bez ADB, flashowania i commitów.
