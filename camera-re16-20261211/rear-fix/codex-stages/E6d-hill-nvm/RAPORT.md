# E6d-hill-nvm · odczyt 64 B NVM lampy Hill (kalibracja 3 LED) · Lumia 950 talkman

Wykonawca: Sonnet. Praca offline: bez adb/fastboot/telefonu, bez commitów. Zakres: jądro wariantu Hill (E6) + parametr `hill_nvm_dump`, obraz `boot-hill-nvm.img`, kontrole, procedura dla sesji głównej. Materiał z Windows tylko lokalnie (`LOCAL-ONLY.md`). E6 i E6b nie były zmieniane (kopie w `orig/`); E6c-flash-emu nietknięty.
Praca była przerwana limitem API i wznowiona; stan z dysku zweryfikowany (wszystko poniżej zostało zbudowane i sprawdzone ponownie przed raportem).

## 1. Co dodano
- **`hill_nvm.c`** (nowy plik, osobna jednostka kompilacji linkowana do `msm_flash.o` razem z `msm_flash_hill.o`, tylko przy `TALKMAN_HILL_FLASH=1`; parametry nadal w `/sys/module/msm_flash/parameters/`). Ścieżka: `kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash/hill_nvm.c`.
- Zmiany w istniejących plikach (łatka `patches/01-hill-nvm-dump.patch`, 3 linie usunięte): `msm_flash_hill.c` dwie jednoliniowe zmiany (eksport wskaźnika kontrolera `talkman_hill_ctrl`; liczba linii pliku bez zmian, więc żaden `__LINE__` w `pr_fmt` się nie przesuwa) i `flash/Makefile` (`+hill_nvm.o` w bloku `ifeq TALKMAN_HILL_FLASH`). Domyślny build jądra i ROM-u bez zmian.
- Interfejs (root, `hill_stage` musi być 0):
  - `echo 1 > /sys/module/msm_flash/parameters/hill_nvm_dump` uruchamia odczyt (błąd zwraca kod do `echo`);
  - wynik w dmesg: `TALKMAN_HILL_NVM page=N status=0x.. data=<32 hex>` (4 linie), `TALKMAN_HILL_NVM_DONE rc=.. pages=0x.. nibble=ok|BAD|n/a standby=ok|FAULT|untouched`; pomocnicze: `..._PRE` (rej. 02..08), `..._STBY`, `..._REFUSED`, `..._FAIL`, `..._STBY_FAULT`;
  - dane: `/sys/module/msm_flash/parameters/hill_nvm` (tekst, 128 hex + rc/pages/nibble) oraz `/sys/kernel/debug/talkman_hill_nvm` (binarnie 64 B).
- Sekwencja (ustalona z dekompilacji i dezasemblacji Windows, funkcje 0x408878/0x408944/0x408988/0x405958/0x409f44; sprawdzane automatycznie): dla stron `0x10..0x1f`, `0x20..0x2f`, `0x30..0x3f`, `0x40..0x4f`: `08=0x05`, `0a=start`, `0b=koniec`, `0d=0xA7`, opóźnienie 7000 us, poll rej. `0x0e` (najpierw `(v&7)!=0` = błąd, potem `(v&8)==0` = gotowe; maks. 20 odczytów co 500 us), 16 pojedynczych odczytów rej. `0x10..0x1f`. Każdy dostęp do rejestru: 1 próba + 3 ponowienia co 1000 us (0x4059c8/0x405888). Błąd na dowolnym kroku kończy sekwencję (jak w Windows, które wtedy używa wbudowanego NVM; tu tego nie robimy, zgłaszamy błąd). Na końcu zawsze `08=0x03` (jak 0x409f44, także po błędzie). Nibble `bajt[1]&0xF==4` tylko raportowany.
- Dodatkowe zabezpieczenia tego portu (NIE z Windows, oznaczone w kodzie): tylko zapisy do rejestrów 08, 0a, 0b, 0d (`hill_nvm_wr` odrzuca resztę, w tym 02–07, oraz inne wartości 08/0a/0b/0d); wymagane `hill_stage==0` i ID rej. 0x00 == 0x16 (kod i DT); przed zapisem odczyt (tylko odczyt) 02..08; odmowa, gdy 08&7 to 6/7 (torch/flash) albo gdy rej. 02..04 mają niezerowy poziom w bitach 7:5 (to drugie wyłącznie przez `hill_nvm_force=1`, nigdy tryb torch/flash); `08=0x03` ze skutkiem potwierdzonym odczytem kontrolnym (3 próby); timeouty jak w Windows; mutex kontrolera; CCI podnoszone i zwalniane tylko jeśli nie było już podniesione.

## 2. Czy 08=0x05 to tryb bez prądu LED? (uzasadnienie, to wnioskowanie, nie pomiar)
1. Wartości `08` zapalające diody wg pomiarów hraj9258 (`hill.c`): `0x06` torch, `0x07` flash (oba z ustawionym bitem 1); `0x03` standby. `0x05` nie zapala ich w tej tabeli (bit 1 zerowy).
2. Windows używa `08=0x05` wyłącznie do poleceń serwisowych: odczyt NVM (0x408878), odczyt statusu/temperatury (0x409480, ta sama sekwencja 0a/0b/0d, wynik z rej. 0x0c) oraz **przy każdym włączeniu** (0x4082ac, wołane z 0x409904 PRZED zapisem `05=0`): odczyty bajtów NVM 0x10/0x11, 0/0, 1/1. Czyli w stanie power-up układu (rej. 05 = 0xCC wg hraj9258), zanim ustawiono jakiekolwiek prądy. Zapalanie lampy przy starcie Windows nie występuje.
3. Rejestr 05 (tryb) nie jest zapisywany (Windows zapisuje `05=0` dopiero po tych odczytach), a rejestry prądu wymagane są jako poziom 0 (bity 7:5); hraj9258 zmierzył, że poziom 0 nie emituje nic nawet w trybie torch.
Brak bezpośredniego dowodu (nie mierzono na sprzęcie), więc procedura ma kryteria STOP (światło, prąd, temperatura) i odczyt jest krótki (~0,1 s).

## 3. Weryfikacja (dowody)
`run-checks.sh` (wynik w `logs/run-checks.out`): **wszystkie sprawdzenia PASS** („ALL E6d CHECKS PASSED”):
- build jądra bez błędów (`logs/kernel-hill.build*.log`, brak ostrzeżeń w nowym kodzie), SHA artefaktów, Image zawiera nowe napisy, `Image.gz-dtb` = gzip(Image) + DTB E6 (ten sam DTB co w E6, SHA `598bd41d…9812`);
- `boot-hill-nvm.img`: ramdysk i nagłówek (cmdline, offsety, os_version) identyczne z głównym `boot.img` (SHA `3a3aafc0…f172` niezmieniony, powtórne pakowanie fabrycznego jądra daje obraz identyczny bajt w bajt), różni się tylko jądro;
- diff względem E6 ograniczony do nowej funkcji: łatka usuwa dokładnie 3 linie (dwie jednoliniowe zmiany + `msm_flash-y`), `orig/` odtwarza się z łatki bajt w bajt i jest równe plikowi z E6; porównanie kodu maszynowego każdej funkcji we wszystkich `flash/*.o` (E6 kontra E6d): identyczne, z wyjątkiem `msm_flash_platform_probe` (+1 instrukcja `str`, +4 B) i przesunięcia offsetu w `.bss` w `msm_flash_config` (nowa zmienna globalna); tablica symboli całego `vmlinux`: dodane tylko `hill_nvm*`, `__param*hill_nvm*`, `talkman_hill_ctrl` i pomocnicze `__func__`/`hx`; zwykły `run-checks.sh` z E6: 23 PASS i jedno FAIL zamierzone („patch 01 reverse-applies”: opisuje stan 3 plików, które E6d zmienił celowo);
- statyczna kontrola: jedno miejsce `i2c_write` (w `hill_nvm_wr`), whitelist `case 0x08/0x0a/0x0b/0x0d`, `default: -EPERM`, wywołania `hill_nvm_wr` tylko `08=05, 0a=first, 0b=last, 0d=a7, 08=03`, brak `dt_setting`/tabel prądu;
- zgodność z Windows (15 punktów, `scripts/check-windows-parity.py` na lokalnej dezasemblacji: zakresy stron, 7000 us, 4x odczyt 16 B, kolejność 4 zapisów, poll 0x0e/20/500 us/kolejność masek, 1+3 ponowienia po 1000 us, `08=3` po odczycie także po błędzie, 0x4082ac przed `05=0`);
- test behawioralny na hoście (`test/run-host-test.sh`): PRAWDZIWY `hill_nvm.c` skompilowany z atrapami jądra i symulowany układ, ASan/UBSan: dokładna lista 17 zapisów, 4x7000 us, 20 pollingów przy wiecznym „zajęty”, błąd bitów statusu, błąd odczytu danych na stronie 2, odmowy (ID, tryb LED, poziomy, stage, zły argument, brak węzła) = **zero zapisów**, niepowodzenie zapisu `08=05`/`08=03` (standby i tak próbowany/zgłaszany), ponowienia I2C, wyczerpujące sprawdzenie whitelisty 256x256 (zapis tylko dla 4 rejestrów i dozwolonych wartości), ani jeden zapis do 02..07 w żadnym scenariuszu. Mutacje kodu (limit pollingu, dodany rejestr, brak standby po błędzie, inne opóźnienie) powodują FAIL testu.
Czego NIE sprawdzono: działania na sprzęcie (nie wolno), zachowania LK2ND, rzeczywistej odpowiedzi układu w stanie power-up.

## 4. Artefakty
| Plik | SHA-256 |
|---|---|
| `boot-hill-nvm.img` | `<SHA256>` |
| `talkman-camera-hill.dtb` (= E6) | `598bd41d7f31f1d21ca2b7a37de476e33fb2e1fc0d8b8a8b7bf3f10f9aa59812` |
Procedura: `PROCEDURA-NVM.md`. Odtworzenie: `scripts/build-kernel.sh hill` (w `build-host/run-ubuntu`), `scripts/pack-variant-boot.sh`, `run-checks.sh`.

## 5. Ryzyka i otwarte kwestie
1. `08=0x05` jako tryb bez prądu LED to wniosek z kodu Windows i pomiarów dawcy, nie pomiar. Osłona: poziom 0 w 02..04 wymagany, krótki odczyt, kryteria STOP.
2. Niezerowy poziom w 02..04 po włączeniu zablokuje odczyt (odmowa z wypisaniem rejestrów); `hill_nvm_force` ominie tylko ten warunek (decyzja właściciela).
3. Odczyt w stanie power-up (rej. 05 = 0xCC) jest wiernym odtworzeniem Windows (0x4082ac), ale na tym egzemplarzu nie był sprawdzony; ewentualny błąd statusu/timeout = zgłosić, nie zmieniać na własną rękę (zapis `05=0` jest poza zakresem tego etapu).
4. Dwa niezależne sterowniki (`msm_flash` i `hill.c` / LED class) piszą do jednego układu bez wspólnego mutexu: w teście nie ruszać `flash-torch` ani `hill_stage`.
5. Opóźnienia to `usleep_range` (nie krótsze niż w Windows), czyli nieco dłuższe; limit 20 pollingów jak w Windows.
6. `fastboot boot`: wg README talkmana `adb reboot bootloader` może dać lk1st (nie startuje jądra); potrzebny LK2ND (Volume Down po logo). Powrót zwykłym restartem; po `adb reboot` zdarzał się czarny ekran (RAPORT-TESTOW 12.12).
7. Zrzut NVM to dane egzemplarza: nie publikować (katalog `nvm-dumps/` w `.gitignore`). Graf `graphify` nie był aktualizowany (zmiany tylko w jądrze, graf źródeł jądra wymaga osobnego przebiegu).

## STAN ETAPU: zakończony (kod, obraz, kontrole, procedura); niewykonany test sprzętowy (decyzja i wykonanie: sesja główna wg `PROCEDURA-NVM.md`).
