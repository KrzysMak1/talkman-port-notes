# F10 · przegląd architektury aparatu, 19.12.2026

Przejęcie po zebraniu materiałów przez Neona ([notatka](agy-neon.json)), następnie wznowienie po przerwie. Zgodnie z aktualizacją zlecenia wdrożeniem jest już [N5 z poprawkami N5b](../../neon-tuning/N5-worker-zsl/RAPORT.md). F10 ocenia ten stan, oddzielnie od rozpoczętego N6. [Projekt i uwagi do N5](PROJEKT.md). Katalog F10 zablokowany przed pracą, kopia rejestru w `orig/`. Bez zmian kodu telefonu, jądra, APK, N4–N6 ani ich testów. Bez ADB, flashowania i commitów.

## Pkt 24 · stały ARC, rozgrzewanie i zegary

- **Przyczyna.** W [A z 17.12](../../../phone/scene-1217/A-wszystko/logcat.txt) w. 2433 i 7853 są dwa PID workera, 6588 i 6619, 3889 i 3949 ms. To dwa pełne przebiegi Analyzera. Pomiary F3 nie rozstrzygają kosztu samej inicjalizacji na Adreno.
- **Odpowiedź N5b.** `persist.vendor.camera.talkman.re16.arcworker=1` (domyślnie 0) utrzymuje jeden silnik dla pojedynczego Analyzera bez zoomu. Boost nadzoruje rodzic. F10 nic nie włącza. Sprawdziłem manifest 8/8 w out na początku przeglądu, [sumy źródeł](logs/n5b/sources.sha256). Szczegóły cyklu życia i różnic wobec wczesnego opisu N5 w projekcie.
- **Dowód.** [Powtórka N4](logs/n5b/N4.log), Thumb MFT `0x10007a14/0x1000cbcc/0x1000902e`, Icaros `0x100b7c98/0x100b7f4c`. Te same punkty wejścia silnika. **NIE 1:1 z Windows** dla kolejności init, GLES, IPC, limitów i podbicia częstotliwości. Nie ma pomiaru oszczędności na telefonie.
- **Prototyp.** [worker_replay.py](worker_replay.py) korzysta z loadera N5, zmienia pakiet i mapę między zadaniami na jednym silniku. FA → FB → FA oraz A → A, wszystkie pięć NV12 identyczne z niezależnymi wynikami zimnego F1b. W pierwszej próbie uruchomiono część ARC, gdy pozostałe pliki prób były jeszcze w przygotowaniu. Pełny przebieg opisano poniżej.
- **Telefon.** Najpierw kontrola 0/0, potem 1/0, `RE16_ARC_WORKER_READY`, `RE16_ARC_WORKER_JOB`, `RE16_ARC_BOOST`, powrót do stanu bazowego. Kryteria i zrzuty w projekcie. L4 pozostaje odłożone, bez zmiany preferencji.

## Pkt 25 · A1, wybór chwili z historii

- **Dowód.** Powtórzone `qccamavs8992.sys` `0x004ab57c/0x004ab66c`, `0x004abf44/0x004abe68` i `0x004b3e54`. Osiem to ogłaszane maksimum. W MFT `0x10029312–20` zwykła sekwencja bez NokiaVPSBracketing wyłącza wejście RAW. W [T0](../../../phone/T0-base.logcat.txt) w. 6282 różnica bufTs i metaTs wynosi 70,814388 ms dla snapshotu. W. 6984 i 10271 pokazują brak RAW w HAL, po czym sukces aplikacji. To zapis sprzed N5, nie dowód działania ZSL.
- **Odpowiedź N5b.** `persist.vendor.camera.talkman.re16.zsl` domyślnie 0, 1 tył, 2 obie kamery. `re16.zsllagms` 0, zakres 0–500 ms. Historia w HAL, ponowne użycie pamięci i łączenie po ID lub czasie. **NIE 1:1 z Windows** dla pierścienia RAW, momentu wyboru, metadanych, wykluczeń i przypadku równych początkowych znaczników. F10 nie dodaje heurystyki ani zmian do wspólnych wpisów N5 w LUKI.
- **Prototyp.** [zsl_replay.py](zsl_replay.py) porównuje skompilowany nagłówek z ARM `qccamisp8992.sys:0x0040cb70`, 320/320 zgodnych dla rosnących czasów. Pierwszy test z duplikatem [ujawnił różnicę](logs/duplicate-first.log). Potwierdzenie pod `0x0040cbc8–ca/0x0040cc02–0e`. Dwa wektory różne i kontrola zgodna są jawnie sprawdzane w powtórce. [selection.cpp](selection.cpp) uruchamia wycięte bez modyfikacji funkcje rejestracji i wyboru z HAL, ze stałym zegarem i propami, na syntetycznej historii bez dostępu do pikseli. Odtworzone cztery ryzyka opisuje [Uwagi do N5](PROJEKT.md#uwagi-do-n5). Przejście testu oznacza odtworzenie stanu N5b, również jego wad.
- **Telefon.** Oddzielić RAW aplikacji od wewnętrznego RAW HAL. Mierzyć różnicę względem fizycznego spustu, wymagane `RE16_ZSL_SELECTED` oraz `ARC_APPLIED frame=… zsl=1`. Dla błędnego powiązania żądania, lampy lub EXIF wstrzymać dalsze włączanie. Numery modułów i plan niżej.

## Wyniki offline

Z katalogu `work` uruchomiłem `bash camera-re16-20261211/rear-fix/codex-stages/F10-architektura-plan/run-checks.sh`. [Pełny przebieg](logs/checks.log) **rc=0**. Skrypt używa lokalnych bibliotek, oryginalnego ARM w Unicorn (ścieżka A), Mesa llvmpipe bez cache shaderów i referencji A/FA/FB z F1b. Kompilacja próby hosta odbywa się przez `flock $WORK/.android-build.lock`. Próba czyta aktualną implementację HAL i sprawdza konkretne zachowanie N5b. Po zmianie źródła lub ELF przez inny etap porównać sumy przed interpretacją wyniku.

| Seria `--batch` | PE + kalibracja + init [ms] | Kolejne zadania `total_us` przeliczone na ms | `live_bytes` po każdym zadaniu | SHA-256 NV12, początek |
|---|---:|---|---:|---|
| FA → FB → FA | 695,133 | 11515,039 / 11006,497 / 10979,754 | 20 229 148 | `a5762e0bbbfeccc9` / `a5e16411f066e27c` / `a5762e0bbbfeccc9` |
| A → A | 648,559 | 17776,854 / 17322,506 | 22 068 722 | `44361d0b4e963b16` dwukrotnie |

Po zniszczeniu silnika licznik w obu próbach wyniósł 492 B. Próbki są za krótkie na wniosek o braku wycieku. `rss_kb=143360` jest stałą atrapy `/proc/self/status`. `--batch` przekazuje 0 do init także dla przodu, stąd `READY camera=0`. Przód identyfikują jego DCC, NVM, factory, geometria, wejście LSC i wyniki FA/FB. Test z `direct=0`, ISP Q8=256, bez żywej temperatury, rzeczywistych gniazd, nadzoru procesów i zegarów Adreno. Zmierzono ponowne użycie silnika, nie czas Androida. Nie powtarzałem całego pakietu N5b. Jego wyniki E2E i JPEG są opisane oddzielnie przez Neona.

## Regresje

[Wyniki po N5b](logs/n5b/regress.log) i logi według nazw testów w [logs/n5b](logs/n5b/). [Wcześniejszy przebieg](logs/regress.log) sprzed wznowienia pozostawiam osobno. W szczególności F8 wcześniej miał rc=0. Wyników historycznych nie przenoszę na obecne drzewo.

| Testy | rc | Co sprawdzono lub gdzie zatrzymała się próba |
|---|---:|---|
| N4, COMMON (`codex-p2`, `neon-p3`, `front-colour-start`), F1, F1b | 0 | Powtórka oryginalnego ARM, kontrole wspólne i referencje obrazów przeszły. |
| F2, F4 | 1 | F2 `test-artifacts.py:22` porównuje znormalizowane reguły SELinux. F4 `tests/verify.py:22` wymaga dokładnie jednej zmiany względem migawki. N5b dodaje reguły i typy. |
| F3, F5, F6 | 1 | Niezgodne historyczne SHA. F3 daemon, sensor_ack, gamma, HAL. F5 16 bibliotek CPP. F6 awbd i AWB. |
| F7, F8 | 1 | F7 HAL i AF. F8 HAL, AF i daemon. W F8 przeszły m.in. statystyki, dopasowanie czasu, LSC i gain. Direct Analyzer zgodny. |
| F9 | 1 | ARM, OIS i init przeszły. Próba ponownego nałożenia łatki redeye wykryła zmiany już obecne w drzewie. Niczego nie odwracano. |
| E5 zwykły / E5 z `F1b-front-turkus/tests/e5-host.sh` | 1 / 0 | SIGSEGV w srgb i 6 błędów LA40 przy niedostępnym `process_vm_readv`. Adapter F1 użył `/proc/self/mem` tylko dla dwóch programów hosta. |
| E8 | 1 | Starsze SHA i porównania HAL/SELinux/icarosd. Test w. 57 wymaga końca warunku po FRONT_COLOR, teraz dochodzi WORKER. W kodzie w. 660 nadal jest kontrola `from_apps && prop_on(ARC_HWJPEG_PROP)`. Core ASan/UBSan, lock, kompilacja hosta i JUnit 167 przeszły. Brak startu demona E2E, zagnieżdżone E7 również czerwone. |

[Próba środowiska](logs/n5b/sandbox.log) potwierdziła EPERM dla odczytu własnej pamięci przez `process_vm_readv` i obu adresów bind AF_UNIX oraz zakończenie 32-bitowego procesu testowego E8 przez SIGSYS (−31). W E8 użyto `LSAN_OPTIONS=detect_leaks=0` i `BASH_ENV` z [filtrem F1b](../F1b-front-turkus/tests/exclude-archives.sh). [Trzy kontrole](logs/n5b/archives-excluded.log) dotyczące chronionych archiwów pominięto, pozostają niezaliczone. Nie zmieniano asercji ani oczekiwanych skrótów. Nie ma podstaw do uznania całego zestawu za zielony.

## Moduły i przekazanie

Brak zmienionych modułów produkcyjnych F10, więc nie było powodu do budowania Androida ani przygotowania paczki do wgrania. Poniżej identyfikatory sprawdzonego zestawu odniesienia **N5b**, nie lista zmian F10. [Manifest Neona](../../neon-tuning/N5-worker-zsl/modules.sha256) i [wynik kontroli w out](logs/n5b/modules.log), 8/8.

| Plik w vendor | SHA-256, 16 znaków |
|---|---|
| bin/talkman-icaros-worker | `24a467b1ff5edcf9` |
| bin/talkman-icarosd | `d6c2c6ae8fccc6d4` |
| etc/init/talkman-icarosd.rc | `30a697ea1969648b` |
| lib/hw/camera.msm8992.so | `d1d3f195920a5695` |
| etc/init/hw/init.talkman.camera.rc | `51ac17f19700c0de` |
| etc/selinux/vendor_property_contexts | `95a0eb4d294ad231` |
| etc/selinux/vendor_sepolicy.cil | `27f0a00b68f3153e` |
| etc/selinux/precompiled_sepolicy | `ac99e067b45fb5ec` |

[Plan telefonu](PROJEKT.md#plan-telefonu-i-etapy-włączania) obejmuje sceny A/B, test optyczny czasu, propy, oczekiwane logi, pomiary, wykluczenia i powrót do 0/0. Przyjąłem niezależną próbę ZSL z wyłączonym workerem, aby rozdzielić koszty, oraz osobnego klienta JPEG, bo zwykła aplikacja może skonfigurować własny RAW. L4 pozostaje do decyzji właściciela. Testy dopisano do [kolejki](../../../KOLEJKA-1do1.md), zaktualizowano wiersz F10. Poza katalogiem etapu zakres zapisu ograniczono do kolejki i wpisów blokad F10.

## STAN ETAPU: zakończony offline

Projekt i prototyp gotowe. Otwarte są testy urządzenia, ocena ryzyk N5b i niezaliczone kontrole regresji opisane powyżej. Rekomenduję pozostawienie obu wartości domyślnych na 0.
