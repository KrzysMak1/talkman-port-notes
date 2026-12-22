# L1 • Próba optyczna Hill po W12

Codex (L1) • 21.12.2026 • do przeprowadzenia przez właściciela z operatorem w osobnej sesji. W L1 nie wykonywano prób na urządzeniu.

**Nie przechodzić do 100 mA bez potwierdzonego światła przy 50 mA.** W poprzedniej próbie 10 × 50 mA i 1 × 100 mA nie dało widocznego światła. Samo `rc=0`, przyrost `fired` lub końcowe `08=03` nie potwierdzają emisji.

## Warunki i przerwanie

- Telefon chłodny, stabilne zasilanie, aparat zamknięty. Ustawić białą kartkę ok. 10 cm od lampy, obserwować odbicie. Nie patrzeć w diody. Najlepiej fotodioda z oscyloskopem, ewentualnie drugi telefon 240 kl./s ze stałą ekspozycją. Zarejestrować ciemne tło i kontrolę pozytywną latarką na poziomie 1. Próbkowanie baterii co 0,2 s pozwala ocenić powrót do bazy, nie mierzy szczytu 8 ms.
- Przy każdym kroku zapisać czas, temperaturę baterii i obudowy, `current_now`, obraz/przebieg fotodiody, dmesg i logcat (talkman-hill, QCameraTorch, msm_cci, TALKMAN_HILL). Zanotować odczyty statusu przed/po i wszystkie odmowy. Pliki zidentyfikować numerem próby, NVM i tabelę przechowywać lokalnie.
- STOP przy braku zgaszenia, `08` innym niż `03` po impulsie, `OFF_FAULT`, `DENY`, błędzie odczytu/zapisu, `rc<0`, nieoczekiwanym statusie 09, ostrzeżeniach jądra, błędach CCI, zaniku ekranu, grzaniu obudowy, wzroście temperatury baterii ≥3 °C lub trwałym wzroście prądu o >100 mA ponad bazę. Nie próbować usuwać blokady kolejnym błyskiem.
- Awaryjnie wyłączyć latarkę (`brightness=0`), wyzerować `hill_win_mode` i `hill_stage`. Same bramki nie gaszą aktywnego układu. Jeśli świeci dalej, odłączyć zasilanie i bezpiecznie wyjąć baterię zgodnie z E7. Nie polegać na timerze 07. Przy błędzie zapisu partycji obowiązuje [instrukcja wycofania](deploy/README.md).

## 1–3. Start, NVM, prawa

1. Zweryfikować W12 i zapisać stan propów. Przed restartem wymagany stan bezpieczny E7 (stage 1 lub 0, flashmode 0, flashcap 150, bez ACK, bez wymuszenia NVM). Sprawdzić również propy trwałe, ponieważ skrypt startuje z `hillflash=1`. Zainstalować [vendor i boot](deploy/README.md), następnie po restarcie sprawdzić wersję jądra i sumy. Nie wgrywać ponownie tabeli innego egzemplarza.
2. Dalej ścieżki dotyczą powłoki root na telefonie. `P=persist.vendor.camera.talkman.re16`, `M=/sys/module/msm_flash/parameters`, `B=/sys/class/leds/flash-torch/brightness`. Ustawić `$P.hillflash=1`, `hillstage=1`, `flashmode=0`, `torchmax=1`, `torchlevel=1`, `flashreqnvm=1`. Zmiany zastosować przez `setprop "$P.hillapply" 1`. Odczekać do nowego wpisu `applied: stage=1 mode=0` i zniknięcia blokady /dev/talkman-hill-setup.lock. Samo wyzerowanie hillapply następuje wcześniej.
3. Po starcie oraz po dwóch zastosowaniach bez włączania LED sprawdzić `ls -lZ "$B"`, `stat -c '%u:%g:%a' "$B"` i `readlink -f "$B"`. Oczekiwane system:camera 0660 (1000:1006:660), kontekst sysfs_leds. Przy różnicy zebrać też /vendor/ueventd.rc, uevent, kontekst rzeczywistej ścieżki i AVC. Nie robić ręcznego chown. HAL ma widzieć zapisywalny plik i max_brightness >0 (QCameraTorch.cpp:79).
4. Przed uzbrojeniem wymagane `TALKMAN_HILL_NVM_DONE rc=0 pages=0xf nibble=ok standby=ok`, `hill_win_status` z `nvm_state=1 table_n=200`, obiema sumami CRC <UNIT-DATA>, `ack=0`, `hill_win_require_nvm=1`, `hill_win_batt=1`, `hill_win_therm=1`, `hill_nvm_force=0`. Przy odmowie `current-level` (wcześniej po starcie 02–04=50 hex) przerwać, zapisać NVM_PRE i wrócić do analizy E6d. Nie obchodzić odmowy. Nie wykonywać nowego odczytu NVM po zapaleniu latarki w ramach tej próby.
5. Przy stage 1 sprawdzić kafelek trzykrotnie na poziomie 1, zawsze krótko włączyć i wyłączyć, oczekiwać światła i zgaszenia oraz braku „Camera 0 has no flashlight”. Wzrost >300 mA przy poziomie 1 oznacza STOP. Przed błyskiem potwierdzić `brightness=0`, `hill_win_regs` z `08=03`, brak pracy aparatu i zgodność NVM.

## 4. Powtórka przy 50 mA i 8 ms

Używać chwilowych parametrów w `$M`, aby nie zapisać stage 2 w persist i nie uruchamiać ponownie odczytu NVM. Właściwości trwałe pozostają na 1/0/150. Poniższe czynności wykonać pojedynczo, z kontrolą odczytu po każdej zmianie.

1. Przy `hill_stage=1` i `hill_win_mode=0` ustawić `flash_cap_ma_total=50`, `hill_win_ms=8`, `hill_win_prime=0` (odpowiednik `re16.flashprime=0`, bez dodatkowego E7 torch 0). Wybrać `hill_win_target` = `0 0` jak 21.12. Nie stosować serii ani AUTO. Włączyć pomiar optyczny.
2. Ustawić `hill_win_mode=2`, na końcu `hill_stage=2`. Sprawdzić odczyt tych parametrów oraz `hill_win_status`, zwłaszcza cap_ma=50 i ack=0. Jeżeli nie są zgodne, rozbroić bez wyzwalania.
3. Wyzwolić **jeden** impuls przez `echo 1 > "$M/hill_win_fire"`. Natychmiast wrócić do `hill_stage=1` i `hill_win_mode=0`. Odczytać `hill_win_regs`, `hill_win_status`, dmesg i przebieg optyczny. Zapis po impulsie powinien dać `02=01 03=00 04=00 05=d9 06=00 07=03 08=03`. W dmesg oczekiwane `TALKMAN_HILL_WIN flash c02=1 c03=0 c04=0 total=50mA cap=50mA ms=8 row=67 target=0,0 batt_code=1 rc=0 status09=00 prime=0` przy normalnym budżecie. Wysłane e7 jest zastępowane przez 03 po ok. 10 ms plus opóźnienie planisty. Bit 1 statusu 09 oznacza blokadę L1 i wymaga wyjaśnienia.
4. Najwyżej 5 pojedynczych prób, co najmniej 5 s przerwy, każdorazowo ponowna kontrola. Jeżeli nie ma powtarzalnej emisji, **STOP przed 5a**. Zachować ślad fotodiody z dodatnią kontrolą. Kolejny pomiar to pasywna obserwacja CCI i FSTROBE na stanowisku serwisowym, jeśli dostępne, względem okna optycznego. Nie wymuszać GPIO. Wariant 19 z poziomem 1 w [7:5] nie ma potwierdzonej równoważności z 50 mA i nie wchodzi do drabiny. Bez kalibracji nie stosować go jako domyślnego błysku.

## 5. Drabina E7 wyłącznie po zaliczeniu 4

Powtórzyć sekwencję kroku 4 dla każdego limitu, zmieniając wyłącznie `flash_cap_ma_total` w stanie rozbrojonym. Pięć pojedynczych prób po 8 ms, odstęp ≥5 s. Zawsze sprawdzić narastanie sygnału, wygaszenie, `08=03`, `last_batt_code`, `last_c`, temperaturę i napięcie. Przy obcięciu przez baterię nie zwiększać limitu w celu kompensacji.

| Krok | Łączny limit | 02/03/04 hex dla row=67 bez redukcji baterii | Dodatkowy warunek |
|---|---:|---|---|
| 5a | 100 mA | <UNIT-DATA> | Wyraźny wzrost względem 50 mA, ΔT <1 °C |
| 5b | 150 mA | <UNIT-DATA> | Brak zapadu napięcia i restartu |
| 5c | 250 mA | <UNIT-DATA> | Kod baterii 1 lub 2, kod 4 oznacza brak historii |
| 5d | 400 mA | <UNIT-DATA> | STOP przy zapadzie VPH lub ΔT ≥2 °C |
| 5e | 600 mA | <UNIT-DATA> | Tylko z pomiarem termicznym LED i obudowy |

Na tym zakończyć. Nie ustawiać ACK. Po próbie przywrócić stage 1, mode 0, cap 150 mA, poprzednie prime, ms i target. Sprawdzić ponownie kafelek i prawa po restarcie. Dalsza synchronizacja zdjęcia w scenie A/B z SCENA-TESTOWA.md wymaga osobnego testu z SOF, RAW, EXIF i przebiegiem optycznym.
