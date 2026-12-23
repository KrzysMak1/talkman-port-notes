# k19-microsd: karta microSD i nazwy na exFAT (23.12)

**Stan 23.12.2026: na telefonie.** 5 z 5 odcięć zasilania karty OK, tryb DDR50 1,8 V zostaje, odczyt 38–44 MB/s (było 22). Reszta raportu opisuje stan sprzed wgrania.

Worktree `$WORK/k19-port/microsd`, gałąź `k19-microsd` od `7d3514828c3`. Commity lokalne, bez pushu. Telefon nie był używany, **nic nie zostało sprawdzone na sprzęcie**.

| Commit | Temat |
|---|---|
| `ce877a717ff` | mmc: sdhci-msm: keep VDD off for 35 ms before powering up again |
| `6669acd53b6` | ARM64: dts: talkman: let the microSD supplies turn off |
| `893bd368710` | mmc: sd: use a slower UHS mode if SDR104 tuning fails |
| `25ab4353f06` | exfat: convert names to UTF-16 with surrogate pairs |
| `ad18c13bc87` | exfat: do not read more than 255 UTF-16 units of a name |

## 1. Przyczyny

**Utrata UHS.** `pm8994_l21` (VDD karty) i `pm8994_l13` (piny) mają `regulator-always-on` w DTB obrazu, więc `regulator_disable` przy BUS_OFF nie wyłącza niczego. Karta zostaje w trybie 1,8 V, przy ponownej inicjalizacji nie zgłasza S18A i wraca jako `sd high-speed` 50 MHz (pomiar: 22 MB/s). Z kodu wynika też, że po takim wybudzeniu BUS_ON ustawia L13 na 2,95 V, czyli karta w trybie 1,8 V dostaje sygnały 2,95 V. To samo psuło power cycle po nieudanym CMD11 i ponawianie inicjalizacji.

**Czy wolno usunąć always-on.** Tak. W końcowym DTB (`talkman-usbc.dtb`) oba regulatory mają tylko dwóch odbiorców: `sdhci@f98a4900` i `tpiu@fc320000` (port śladu na pinach SD; `CONFIG_CORESIGHT` wyłączone, więc się nie podpina). W PEP Windows LDO21 i LDO13 należą tylko do `\_SB.SDC2` i `\_SB.QDSS`.

**Emoji na exFAT.** Przy `iocharset=utf8` (domyślne, tak montuje vold) nazwy szły przez tablicę `nls_utf8`, która kończy się na U+FFFF. Każdy bajt takiego znaku stawał się `_` z flagą `lossy`: tworzenie dawało EINVAL, a wyszukiwanie mogło otworzyć cudzy plik o nazwie z podkreślników. Dodatkowo nazwa dłuższa niż 255 jednostek była przy wyszukiwaniu obcinana i mogła trafić w inny plik.

**Znalezione przy okazji.** Liczba wpisów nazwy pochodzi z karty (do 254), a readdir i wyszukiwanie dopisywały po 15 jednostek do bufora na 258. Uszkodzona lub spreparowana karta przepełniała stos jądra (potwierdzone ASan).

## 2. Poprawki

- **DT w dwóch miejscach:** `make-talkman-hill-dtb.py` (to trafia do obrazu) i `msm8992-mmo-talkman.dts`. Przypięte pliki DTB i cityman bez zmian.
- **`sdhci-msm.c`:** po rzeczywistym wyłączeniu VDD kolejne włączenie następuje nie wcześniej niż po 35 ms (obejmuje probe, BUS_OFF/ON, resume, power_restore, ponowienia). Zasilania always-on (eMMC L20) bez opóźnienia. Powtórzone BUS_ON nie bierze już drugiej referencji regulatora.
- **`sdhci.c`, `sd.c`:** błąd tuningu CMD19 był połykany i karta działała w niestrojonym SDR104. Teraz błąd dochodzi do rdzenia, host traci zdolność SDR104 do restartu i kolejna próba wybiera DDR50/SDR50. Nowa linia w dmesg z trybami karty i hosta.
- **`fs/exfat/nls.c`:** jedna konwersja z parami zastępczymi dla `iocharset=utf8` i opcji `utf8`; limit 255 jednostek UTF-16; błędne UTF-8 odrzucane.
- **`fs/exfat/core_exfat.c`:** najwyżej 17 wpisów nazwy w readdir i wyszukiwaniu.

Zmiany zachowania exFAT: błędne UTF-8 daje ENOENT przy wyszukiwaniu i EINVAL przy tworzeniu; za długa nazwa daje ENAMETOOLONG przy tworzeniu (było EINVAL); przy ręcznym montowaniu z `-o utf8` nazwa z kropką na końcu daje teraz EINVAL, tak jak przy montowaniu przez vold.

## 3. Windows i wybór DDR50

- SDC2 = ACPI `QCOM2466` -> `sdbus.sys`. Rejestr: `DisableUhsSupport=0`, `DisableHS200Support=0`, `DisableHS400Support=1`.
- PEP (DSDT): wyłączenie slotu to PSTATE 0x17 (LDO21 i LDO13 off, `DELAY 35`); włączenie 0x16 (2,95 V, 800 mA i 22 mA); 0x15 ustawia L13 na 1,85 V; 0x14 to pełny power cycle. Jednostki `DELAY` DSDT nie podaje, przyjąłem ms.
- Napięcie I/O 1,85 V: tak samo w Windows i w Linuksie, bez zmian.
- Zegary SDC2 w PEP: 400 kHz, 25, 50, 100 i 200 MHz.
- `sdbus.sys` bierze SDR50/SDR104/DDR50 z bitów 0-2 CAPABILITIES_1 (jak Linux) i limit prądu z rejestru MAX_CURRENT. Nie znalazłem nadpisania dodającego SDR104.
- **Czy Windows używał SDR104 z tą kartą: nie ustalono** (brak zrzutu rejestrów i logu).
- **Dlaczego DDR50:** Linux bierze SDR104, gdy ma go i kontroler, i karta, a f_max = 200 MHz spełnia warunek >100 MHz. Skoro po zimnym starcie wybrał DDR50, brakuje jednego z dwóch bitów. Którego, powie nowa linia w dmesg. SDR104 nie wymuszam.
- Piny w stanie D0 są identyczne jak w Linuksie. W D3 Windows ściąga CMD/DATA w dół (2 mA), Linux zostawia pull-up: **NIE 1:1 z Windows**, nie zmieniałem.

Pozostałe **NIE 1:1 z Windows**: zejście z SDR104 po błędzie tuningu; pokazywanie samotnego surogatu jako własnej sekwencji 3 bajtów (sposób jak w ntfs-3g; nowych takich nazw utworzyć nie można).

## 4. Trudne karty i systemy plików (bez zmian w kodzie)

- Ponowienia inicjalizacji są (5 z power cycle, 10 dla przełączenia napięcia); dopiero teraz power cycle działa naprawdę.
- Jądro 3.10 nie obniża prędkości po błędach CRC w trakcie pracy, robi tylko reset i power cycle. Nie dodawałem.
- SDSC: standardowy kod upstream. Pojemność 2 TB mieści się w 32 bitach. Żadnych innych kart nie testowano.
- Limit prądu: z rejestru kontrolera, wartość nieznana (będzie w nowej linii dmesg). Przy 0 karta zostaje na domyślnych 200 mA. Nie podnosiłem.
- `CONFIG_MMC_BLOCK_MINORS=32` (31 partycji), MBR i GPT włączone.
- FAT: domyślne `iso8859-1`, ale vold montuje vfat z `utf8`, więc polskie nazwy działają. exFAT po poprawce przyjmuje te same znaki. NTFS przez ntfs-3g.
- f2fs: wyłączone w konfiguracji. Włączenie to osobna decyzja, nie robione.

## 5. Testy i ich wynik

Katalog `$WORK/k19-port/D11-microsd`. "Baza" to drzewo `k19-port/poprawki` na `7d3514828c3`.

| Test | Po poprawce | Baza |
|---|---|---|
| `tests/test_dtb.py` | 30 ok, 0 błędów | 15 ok, 15 FAIL |
| `tests/test_logic.py` (vreg, UHS, tuning) | 19 ok, 0 błędów | 9 ok, 10 FAIL |
| `tests/test_exfat_names.py` (ASan, UBSan, fuzz) | 110 ok, 0 błędów | 49 ok, 49 FAIL, potem przerwanie przez ASan |

- `test_dtb.py`: łańcuch hill -> fm -> usbc różni się od bazowego tylko dwiema właściwościami; to samo dla źródła DTS talkmana; cityman bez zmian. Skrypty fm i usbc wzięte z `D4-wspolne/src`.
- `test_exfat_names.py` kompiluje prawdziwe funkcje jądra. Na bazie odtwarza pomiar z telefonu: nazwy japońska i polska przechodzą, emoji nie (przy montowaniu jak vold). Katalog jest modelowany w pamięci, to nie jest test na obrazie exFAT.
- Oba ograniczenia w `core_exfat.c` są potrzebne: bez któregokolwiek ASan zgłasza przepełnienie.
- Kompilacja `drivers/mmc/`, `fs/exfat/`, `dtbs` (`scripts/kernel.sh`, log `build/final.log`): kod 0, bez ostrzeżeń w zmienionych plikach. Pełnego obrazu nie budowałem.
- `checkpatch.pl` z tego drzewa nie działa z obecnym perlem, więc nie był uruchomiony; `git diff --check` czysty.

## 6. Ryzyka

- Nic nie było uruchomione na telefonie.
- Po każdym uśpieniu slotu jest teraz pełna inicjalizacja z CMD11. Przy zimnym starcie to działa; po wybudzeniu niesprawdzone, czasu też nie mierzyłem.
- Karta naprawdę traci zasilanie w bezczynności (jak w Windows). Rdzeń czeka na koniec zapisu przed wyłączeniem.
- Zmiana DT działa tylko z `TALKMAN_HILL_FLASH=1` (tak buduje D4). Bez tej flagi zostaje stary przypięty DTB.
- Plik z samotnym surogatem ma nazwę niebędącą poprawnym UTF-8; jak pokażą go aplikacje Androida, nie sprawdzałem.
- Scalanie: konflikt tylko w `compat/README.md` z `k19-qc` i `k19-usbc` (dopiski na końcu). `k19-dzwiek`, `k19-fm`, `k19-poprawki` czysto.

## 7. Do sprawdzenia na telefonie

1. Zimny start: `dmesg | grep mmc1` ma pokazać `new ultra high speed DDR50` i linię `UHS-I card modes 0x.., host SDR104 x SDR50 x DDR50 x, max current x mA, using mode x` (bit 0x08 = karta ma SDR104; tryb 3 = SDR104, 4 = DDR50). Zapisać ją.
2. Po chwili bezczynności: w `/sys/class/regulator/*/` stan `pm8994_l21` i `pm8994_l13` = `disabled`.
3. Po wybudzeniu: `/sys/kernel/debug/mmc1/ios` nadal DDR50 i 1,80 V (było 3,30 V, 50 MHz); odczyt surowy wyraźnie powyżej 22 MB/s; w dmesg brak błędów CMD11 i CRC.
4. To samo po ciepłym restarcie i po kilku cyklach suspend/resume; kontrola sum plików.
5. exFAT: `mkdir "$(printf '\xf0\x9f\x98\x80') emoji"`, potem `ls`, zmiana nazwy, usunięcie; odczyt karty na komputerze.
6. eMMC i Wi-Fi/BT bez zmian (regresja).

## 8. Do rozważenia później (nie ruszane)

- Piny SD w D3 z pull-down jak w Windows, jeśli po wybudzeniu nadal brakuje S18A.
- exFAT bez rozróżniania wielkości liter: cache nazw nie składa wielkości liter spoza ASCII (tablica `utf8` jest tożsamościowa), więc różnie pisane polskie nazwy dostają osobne wpisy. Stan sprzed zmiany.
