# L1 • Lampa Hill
Codex (L1), 21.12.2026, offline

18:19 — Przy rozpoczęciu brak PLAN i RAPORT. LOCKS bez zajętych plików. Obserwacja właściciela z briefu wskazuje na brak światła mimo 11 zakończonych wywołań. Licznik nie mierzy emisji. Bez dostępu do telefonu i bez commitów.

## 18:21 • Dowody przed zmianą

Trzy zapytania z katalogu projektu są w logs/graphify-out*.log. Graf pełny prowadzi do dekompilacji 00409c8c_hill_program_flash.c. To środek SetFlash 0x409b10, więc parametry ustaliłem z Thumb i Unicorn (ścieżka A, E6c), a nie z sygnatury Ghidry. W phone/lampa-20261221/krok4c-100mA.txt w. 5–9 widać rc=0, 02=02, 05=d9, 07=03, 08=03 i row=67. Ostatni odczyt jest po programowym OFF.

- LumiaDeviceMFT.dll z inputs/windows-user-pipeline, VA 0x1001b3f2 (OnSetFlashMode), 0x1001b57a → import 0x1007f17c Icaros CNips3AAPI::SetFlashMode, 0x10023d52 LumiaFlashNvm, 0x10028444 FlashChromaticityRG. To sterowanie i metadane. Konkretne bajty ustala qccamflash8992.sys, SHA-256 <SHA256>.
- 0x409f44 → 0x408878, 0x4089f4, konstrukcja B 0x409370/0x42c034, 0x42dcfc na preflashu. Migawka E6c z NVM właściciela ma 10 592 × 25, nie 200 wierszy. Plik E7 to lokalne przybliżenie dla sysfs. <UNIT-DATA>. Przy 50/100 mA w obu przypadkach zostaje 01/02 na pierwszym kanale.
- 0x408612–36 używa UMULL z 0x51eb851f (0x408690) i przesuwa górne słowo o 4, czyli dzieli całkowite mA przez 50. Kolumny 1/2/0, B+9c/a0/98 → 02/03/04. Dalej bufor 0x44478a lub budżet 0x40967c, ograniczenia 0x408504. 0x409c3e–74 zapisuje do magazynu 5×licznik, nie na I²C. 0x409c86–a8 daje do 0x405aac surowe bajty 0..24 bez przesunięcia. 0x409cce mnoży sumę przez 50. Bity [7:5] dotyczą torch 0x409a00. To dowód na skalę programu, nie pomiar mA w układzie.
- Pierwsze słowo SetFlash wybiera 05 (0x409cae–ca), 0/1/2 → 19/d9/99. Zwykły dispatcher 0x4053a4 używa 1, high power jest innym argumentem. 0x40924c czyta 09, bit 1 ustawia flagę 1b, bit 3 flagę 1c. 1b uruchamia 0x4086b8 i 08=07 zamiast e7. Port nie odczytuje 09. Nie przenoszę zastępczych prądów przy błędzie.
- 06 do 250 mA włącznie to 0. Wyżej 0/2/4/6 po przekroczeniu 1750/1900/2050 mA OR baza 0x4087dc (main 0, pierwszy preflash przy nibble 4 bez błędu zwykle 58, CustomSetting1 25/26 hex → 60/68). 07 według 0x408474 i 0x408450, dla selektora 1 czas 4..80 ms (high power do 40) +4 ms, poniżej 5 kod 0, dalej min(31, floor((ms−4)/4)+1). Dla 8 ms d9 daje 03, 19/99 w tej próbie 02. 0x409d.. → 0x405b34 → 0x4059c8. Nie ma gwarancji sprzętowego OFF.
- Preflash 0x409480 zawiera osobny pomiar 08=05, 0a=04, 0b=04, 0d=a7. Nie dodaję tych operacji do wyzwalacza main. W profilu Windows bez błędu nie ma poprzedzającego main torch 08=06 z E7. Odtworzenie tej kolejności i odczyt 09 będą sprawdzone niezależnie od emisji.
- hill.c:534 rejestruje flash-torch w probe, hill_stage to parametr int. system/core/init/devices.cpp:165–171 dopasowuje /sys/class/leds przez subsystem i basename. Lokalny out/target/product/talkman/vendor/ueventd.rc z 07.12 nie zawiera reguły dodanej w źródle 17.12. Manifesty W1–W12 jej nie dostarczają. To wyjaśnia startowe 0644. Brak dowodu zmiany właściciela przez samo hillapply lub kopii aktualnego pliku telefonu. Instalator sprawdzi bazę przed zapisem.

## 18:24 • Implementacja i pierwsza weryfikacja

- tests/windows.py na oryginalnym ARM (logs/windows.log) potwierdził obecność wszystkich 200 kombinacji w LUT i zapis 02–08 dla wszystkich 200 oraz 24 trójek po ograniczeniu przez port. Wprowadzam prądy po capie jako wejście B, Windows sam nie ma takiego capu. Odrębnie wykonałem preflash i main z oryginalnym B, NVM z migawki porównanym bajtowo z E6d i obciążeniem modelowym 500 mA. Wyjście pre/main 18 04 00 d9 58/00 03 e7. Podstawione są peryferia, zegar i usługi jądra. Brak pomiaru sprzętowego.
- tests/l1.c (logs/host-before.log) przed poprawką ujawnił pominięcie 09, raportowanie sukcesu po nieudanym OFF i zaplanowanie serii mimo odmowy pierwszego impulsu. W hill_win.c teraz sprawdzam 09 przed zapisami, odmawiam po błędzie odczytu, po bicie 1 blokuję dalsze błyski do ponownego rozruchu. W logu status09 i prime. Przy błędzie OFF ponawiam blok 3 prób, zwracam błąd, nie zwiększam fired, po trwałym błędzie blokuję dalsze impulsy i nie zwalniam CCI wyzwalacza. Odmowa lub błąd przerywa serię. hill.c ma tylko korektę komentarza. Nie zmieniam NVM, limitów ani mapowania mA. Priming zostaje jak w E7, w teście main wyłączany istniejącym flashprime=0. Zabezpieczenia i heurystyka prime są NIE 1:1 z Windows.
- Test po poprawce przeszedł dla 4 wierszy × 6 ograniczeń, z rzeczywistym parserem i CRC. Symulacja resetuje zatrzask po teście trwałego błędu OFF, zgodnie z osobnymi uruchomieniami. ASan i UBSan, wyłączone wykrywanie wycieków LSAN (ptrace w piaskownicy). Test skryptu wcześniej nie widział chown/restorecon (logs/permissions-before.log), teraz przechodzi mimo dwukrotnego resetu 0644. Prawa naprawia ueventd przy starcie i talkman-hill-setup.sh po konfiguracji przed podniesieniem stage. Nie wymaga nowego propa, to naprawa błędu. Bez tworzenia węzła i zapisu jasności.
- Dwa buildy pod flock. Osobne wyjście Kbuild wariantu Hill wg W7, GCC 4.9, bez zmian .config i Module.symvers względem W7. Ninja bez Soong z out/combined-lineage_talkman.ninja, wykonane 5/5, vendor/ueventd.rc i vendor/bin/talkman-hill-setup.sh. Zob. logs/kernel.log i logs/vendor.log.

## 18:28 • Pakowanie i hipoteza wyzwalania

Kopia ~/Lumia950/kopie/W7-phone-backup-20261220/boot.img jest sprzed W7 (71ff723a…2376d). Odtworzyłem z niej końcówkę po 10 375 168 B i poprzedziłem ją W7 deploy/new/boot.img (a2201607…47eea). SHA całej partycji 35 651 584 B = 9481162f…f7982 zgodny z w7-boot.sha256. Kontrola przepakowania W7 identyczna bajtowo. Ramdysk, nagłówek poza długością jądra, cmdline, kernel.release i DTB Hill zgodne. Osobna paczka vendor wymaga 6 plików W12 i skryptu init W1, bez instalowania HAL, APK ani polityki. Symulacja na plikach i w pamięci przechodzi w obie strony, także po przerwanym zapisie, przy złej bazie, serialu, uszkodzonej kopii i obcej końcówce. Nie uruchamiałem transportu urządzenia.

Dalszy ślad ARM (adresy w osobnych plikach SYS):
- qccamflash8992.sys, sloty Hill dla ID 16 pod 0x444968/74. 0x409904 (zasilanie) dla wejścia 1 zapisuje 05=00 w 0x4099d2, dla 2 robi 08=03 i 05=04 w 0x409952/60. To cykl sesji, nie instrukcja przed każdym main. W 0x408474 tryb normalny z czasem −1 wybiera 80 ms, high power odrzuca −1 i selektor 0. Selektor 2 skraca czas o 4 ms dopiero powyżej 40000 µs. Zapis 06 pod 0x409d26, 07 pod 0x409d4e, 08 pod 0x409d78 i commit 0x409d82.
- qccamrearsensor_primarySMIApp8992.sys z local-resources/extracted/windows-camera-dsp, 0x406124 → 0x40af80 SMIApp_UpdateFlashConfigAndTriggerCciHw, log flashOnTimeUs 0x40b064 i wywołanie ConfigCciHwForFlash 0x40b078 → 0x40b114. Również 0x409d34 (wybrany czas), 0x409d7a i 0x40ab26 (ekspozycja + odczyt). Istnieje odrębna synchronizacja na torze sensora. Sam zapis 08=e7 z hill_win_fire jej nie odtwarza. Możliwy brak wyzwolenia FSTROBE (schemat w flash29/RAPORT), brak rozruchu boost przy prądzie torch 0 albo za krótki/słaby sygnał optyczny. Nie ma dowodu wymaganej polaryzacji ani konieczności FSTROBE dla d9. Nie zmieniam GPIO, sterownika sensora ani bitów prądu na podstawie tych hipotez.

## 18:32 • Kontrola wydania • Codex (L1)

**Wniosek.** Nie ma podstaw do przesunięcia licznika w lewo. `hill_win_core.h:442` już kodował profil main 1/d9 prawidłowo. Dokładne są bajty dla danego prądu. Pełny wybór widmowy, przebieg czasowy, warunki wyzwolenia i emisja fizyczna pozostają otwarte. W dmesg-krok4.txt w. 19–28 jest dziesięć zapisów 50 mA, krok4.txt w. 2–22 pokazuje końcowe standby i fired, latarka-poziomy.txt w. 1–5 pokazuje 20 20 20 19 00 00 06. Wnioski o świetle pochodzą z obserwacji właściciela, nie z liczników.

Oczekiwane bajty 02/03/04 w hex, łagodna historia baterii, bez ACK. Pozostałe 05–08 dla wszystkich pól tabeli to d9 00 03 e7, po impulsie osobny zapis 08=03. Oryginał dostaje tę samą trójkę po capie jako wejście w mA. Sam podział reszt przy ograniczaniu sumy to rozwiązanie portu.

| Wiersz od 0 | 50 | 100 | 150 | 250 | 400 | 600 mA |
|---|---|---|---|---|---|---|
| <UNIT-DATA> |
| <UNIT-DATA> |
| <UNIT-DATA> |
| <UNIT-DATA> |
| <UNIT-DATA> |

Wiersz 63 (<UNIT-DATA>) ma dokładnie trójkę z ARM dla braku celu na tym egzemplarzu. Wiersz 67 wybiera dotychczasowe `hw_pick(0,0)` ze skróconej tabeli. Nie zaszyłem numeru wiersza ani kalibracji właściciela w jądrze. Miarodajna powtórka 50 mA zachowuje cel 0 0. Nie wdrażam eksperymentu z 19 i [7:5] bez przelicznika mA. Dla tej próby bezpieczniejsza kontrola to już sprawdzona latarka poziomu 1 i pasywny pomiar, następnie jeden main 50 mA z prime=0. Bez emisji nie przechodzić do 5a. Zob. [procedura i warunki STOP](PROCEDURA-TESTU.md).

### Pliki i odtwarzanie

| Artefakt | SHA-256 |
|---|---|
| [boot.img](deploy/boot/new/boot.img) | `<SHA>` |
| Pełna partycja po L1 | `760ca02782312984767830b5874ea46564bd85ae0199775fe53ba9c80228a907` |
| [vendor/ueventd.rc](deploy/vendor/new/vendor/ueventd.rc) | `bcf5449c2f823a63218bd65efe4c8f0deb75dc5886afad73da78b8644e8a8b9c` |
| [vendor/bin/talkman-hill-setup.sh](deploy/vendor/new/vendor/bin/talkman-hill-setup.sh) | `1d29f206a83c9ccae0d15e9a76a9a5abd7ff673ce881b9c4cdd4de8394fd91b6` |

- [Instalacja i wycofanie](deploy/README.md), oddzielne katalogi, wspólny transfer.py i prereq.sha256. W przeglądzie wykryłem różnicę między grupą 2000 dla binariów W1 (deploy.sh:93) a grupą 0 dla nowych binariów W12. Test najpierw odtworzył nieuzasadnioną odmowę (logs/transport-w1-before.log). Teraz obie rozpoznane grupy dla skryptu są obsłużone i zachowywane również przy rollbacku. To inny plik niż brightness, który wymaga 1000:1006 i 0660.
- Skrypty w katalogu L1 kolejno `bash build-kernel.sh`, `bash build-vendor.sh`, `bash package.sh`, `bash run-checks.sh`. Każdy zajmuje .android-build.lock. Wariant jądra ma własny Kbuild z W7, vendor buduje Ninja z grafu. Kontrola obrazu i sum w logs/pack.log. Ostrzeżenia kompilacji starszego jądra poza Hill oraz nieużywane parametry w teście NVM nie blokują budowania. Zmiany źródłowe w android-l1.patch, kopie w orig/. Tylko hill.c i hill_win.c w drzewie jądra są nowsze niż obraz W7.
- Wszystkie materiały Windows, NVM, migawki, tabele, wyniki dekompilacji i egzemplarzowe wektory testów pozostają lokalne. Do deploy/ trafiają wyłącznie obraz, dwa pliki vendor, manifesty, skrypty i instrukcja. Nie wykonywałem poleceń na telefonie, adb ani fastboot. Bez commitów.

## 18:33 • Wynik końcowy

[Pełna kontrola](logs/final.log) zakończyła się kodem 0 po zmianie LUKI i poprawce grupy W1. ARM 200/200 i 30/30, host 5 × 6, przejściowy i trwały błąd OFF, odmowy 09, preflash, 690 wektorów baterii bez rozbieżności, testy NVM, HAL, praw oraz transportu lokalnego w obie strony. Regresje codex-p2, neon-p3 i front-colour-start przeszły. SHA256SUMS 16/16, kontrola odwracalności łatki na sucho OK. Wpisy L1 w LUKI i KOLEJKA-1do1, blokady L1 zwolnione. Stan fizyczny lampy i praw po restarcie wymaga pomiaru na telefonie.

STAN ETAPU L1: zakończony offline
