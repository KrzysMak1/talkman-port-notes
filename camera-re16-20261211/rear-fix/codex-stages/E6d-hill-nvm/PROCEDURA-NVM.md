# E6d: odczyt 64 B NVM lampy Hill na telefonie (procedura dla sesji głównej)

Zakres: tylko ODCZYT NVM układu Hill (kalibracja 3 LED), tak jak robi to sterownik Windows. Jądro nie zapisuje rejestrów prądu 02–07 ani niczego do partycji.
Właściciel zgodził się na odczyt. Obraz uruchamiany przez `fastboot boot` (RAM); zwykły restart wraca do głównego jądra.
Katalog: `$WORK/camera-re16-20261211/rear-fix/codex-stages/E6d-hill-nvm`

## 0. Czym jest obraz i co robi
- `boot-hill-nvm.img` = ramdysk, cmdline, offsety głównego `boot.img` + jądro E6 (wariant Hill, `TALKMAN_HILL_FLASH=1`) + nowy parametr. Poza nim zachowanie jak w E6 (hill_stage=0: żadnych zapisów do układu, dopóki ktoś ich nie zażąda).
- Nowe pliki (po starcie, root):
  - `/sys/module/msm_flash/parameters/hill_nvm_dump` (zapis `1` uruchamia odczyt; odczyt pliku niemożliwy)
  - `/sys/module/msm_flash/parameters/hill_nvm` (tekst: `rc=.. pages=0x.. nibble=ok|BAD|n/a data=<128 hex>`)
  - `/sys/kernel/debug/talkman_hill_nvm` (binarnie 64 B; powstaje przy pierwszym uruchomieniu odczytu; wymaga zamontowanego debugfs)
  - `/sys/module/msm_flash/parameters/hill_nvm_force` (domyślnie 0; NIE ruszać bez decyzji, patrz kryteria STOP)
- Co robi odczyt (zgodnie z dekompilacją Windows `qccamflash8992.sys` 0x408878, szczegóły w RAPORT.md): ID rej. 0x00 musi być 0x16; odczyt 02..08 (tylko odczyt); odmowa, gdy układ jest już w trybie torch/flash (08&7 = 6/7) albo rejestry prądu 02..04 mają niezerowy poziom (bity 7:5); potem dla 4 stron: `08=05, 0a=start, 0b=koniec, 0d=A7`, 7 ms, poll rej. 0x0e (maks. 20 x 500 us; bity 2:0 = błąd, bit 3 = zajęty), 16 odczytów rej. 0x10..0x1f; na końcu ZAWSZE `08=03` (3 próby) i odczyt kontrolny. Jedyne zapisywane rejestry: 08, 0a, 0b, 0d.
- Linie w dmesg: `TALKMAN_HILL_NVM_PRE ...`, `TALKMAN_HILL_NVM page=N status=0x.. data=<32 hex>` (4x), `TALKMAN_HILL_NVM_STBY r08=0x03 OK`, `TALKMAN_HILL_NVM_DONE rc=0 pages=0xf nibble=ok standby=ok`. Błędy: `TALKMAN_HILL_NVM_REFUSED reason=...`, `TALKMAN_HILL_NVM_FAIL page=N step=...`, `TALKMAN_HILL_NVM_STBY_FAULT`.

## 1. Przygotowanie (na komputerze)
```
cd $WORK/camera-re16-20261211/rear-fix/codex-stages/E6d-hill-nvm
sha256sum -c SHA256SUMS            # boot-hill-nvm.img: 04553e9f...ac79
mkdir -p nvm-dumps
```
Telefon: bateria > 50 %, aparat/latarka zamknięte. Jeśli system jest uruchomiony: `adb root`, `adb shell stop cameraserver; adb shell stop qcamerasvr` (żeby nic innego nie używało CCI/lampy w trakcie). Zapisać bazowe: `adb shell cat /sys/class/power_supply/battery/{current_now,temp}`.

## 2. Start z obrazu (bez zapisu partycji)
1. Wejście do LK2ND (zgodnie z README urządzenia): `adb reboot bootloader` jest kłopotliwe (wg README talkmana to może być lk1st, które NIE startuje jądra); pewna droga: wyłączyć telefon i trzymać Volume Down PO logo Windows aż pojawi się czarny ekran LK2ND (`18D1:D00D`). Sprawdzić: `fastboot devices`.
2. `fastboot boot $WORK/camera-re16-20261211/rear-fix/codex-stages/E6d-hill-nvm/boot-hill-nvm.img`
   - prawdziwy start jądra: komenda wraca po kilku-kilkunastu s, ekran startowy Androida; w ciągu ok. 1 min `adb wait-for-device`.
   - OKAY po ~0,5 s i brak startu = lk1st. STOP (nic nie flashować; wrócić do LK2ND). Jeśli w Waszej praktyce potrzebny jest dwustopniowy "warm" ram (README: `oem talkman-warm`), zrobić go jak dotychczas; ta procedura niczego nie zmienia w tym względzie.
3. `adb root; adb wait-for-device`, potem sprawdzenie, że to jest NOWE jądro:
```
adb shell 'uname -a; ls -l /sys/module/msm_flash/parameters/ | grep -E "hill_(stage|identify|nvm)"; cat /sys/module/msm_flash/parameters/hill_stage'
```
Oczekiwane: widać `hill_nvm_dump`, `hill_nvm`, `hill_nvm_force`, `hill_stage` = 0. Brak plików `hill_nvm*` = uruchomiło się inne jądro: STOP.
4. W osobnej konsoli (zalecane): `adb shell dmesg -w | grep -E 'TALKMAN_HILL|hill:|msm_cci|msm_flash'`

## 3. Kroki A i B z PROCEDURA-KROK3.md (bez zmian)
**A.** `adb shell 'cat /sys/module/msm_flash/parameters/hill_stage; ls /sys/class/leds | grep -E "flash|torch"; mount | grep -q debugfs || mount -t debugfs none /sys/kernel/debug; grep -E "gpio-12 " /sys/kernel/debug/gpio'`
Oczekiwane: `hill_stage`=0, jest `flash-torch`, w dmesg `TALKMAN_HILL_BOUND master=0 sid=0x30 stage=0 dt_only=1 id_check=1` i `hill: flash at 8-bit 0x60 on cci master 0`. Brak => STOP.
**B.** 3 razy: `adb shell 'echo 1 > /sys/module/msm_flash/parameters/hill_identify'`; w dmesg `TALKMAN_HILL_ID master=0 addr8=0x60 reg=0x00 read=0x16 expect=0x16 rc=0 MATCH`. NO-ANSWER/MISMATCH => STOP (nie zmieniać adresu, nie ruszać GPIO12).
Nie wykonywać C–G (torch itd.). Nie ruszać `/sys/class/leds/flash-torch/brightness` ani `hill_stage` (musi zostać 0; odczyt NVM przy innym stage odmawia).

## 4. Odczyt NVM
```
adb shell 'cat /sys/class/power_supply/battery/current_now /sys/class/power_supply/battery/temp'     # przed
adb shell 'echo 1 > /sys/module/msm_flash/parameters/hill_nvm_dump'; echo "rc=$?"
adb shell 'dmesg | grep TALKMAN_HILL_NVM | tail -12'
adb shell 'cat /sys/module/msm_flash/parameters/hill_nvm'
adb exec-out 'cat /sys/kernel/debug/talkman_hill_nvm' > $WORK/camera-re16-20261211/rear-fix/codex-stages/E6d-hill-nvm/nvm-dumps/hill-nvm-1.bin; ls -l $WORK/camera-re16-20261211/rear-fix/codex-stages/E6d-hill-nvm/nvm-dumps/hill-nvm-1.bin   # 64 B
adb shell 'cat /sys/class/power_supply/battery/current_now /sys/class/power_supply/battery/temp'     # po
```
Dobry wynik: `echo` bez błędu, 4 linie `TALKMAN_HILL_NVM page=0..3`, `TALKMAN_HILL_NVM_STBY r08=0x03 OK`, `TALKMAN_HILL_NVM_DONE rc=0 pages=0xf nibble=ok standby=ok`, plik 64 B zgodny z `data=` z `hill_nvm`, żadnego światła z lampy, prąd/temperatura bez zmian (odczyt trwa ok. 0,1 s).
`nibble=BAD` (bajt[1]&0xF != 4) = tylko informacja (Windows w takim razie użyłby NVM domyślnego); zapisać wynik, zrobić drugi odczyt i porównać.
Powtarzalność: drugi odczyt (`hill-nvm-2.bin`), `cmp` obu plików powinno być identyczne. Łącznie maks. 3 odczyty w tej sesji. Przy rc != 0: najwyżej JEDEN ponowny odczyt, potem STOP.
Kopię dmesg zapisać: `adb shell dmesg > $WORK/camera-re16-20261211/rear-fix/codex-stages/E6d-hill-nvm/nvm-dumps/dmesg.txt`. Pliki w `nvm-dumps/` to dane egzemplarza: nie publikować.

## 5. Powrót
1. `adb shell 'echo 1 > /sys/module/msm_flash/parameters/hill_identify'` (kontrola, że układ nadal odpowiada, MATCH).
2. `adb reboot` (zwykły restart: partycja boot nie była zmieniana, startuje główne jądro). Jeśli ekran zostaje czarny (zdarzało się po `adb reboot`, zob. RAPORT-TESTOW 12.12): przytrzymać przycisk zasilania/Vol-Down do restartu, w ostateczności wyjąć i włożyć baterię.
3. Sprawdzić: `adb shell ls /sys/module/msm_flash/parameters/ | grep -c hill_nvm` => 0 (główne jądro), `adb shell stat -c %Y /dev/null; uname -v` zgodne z głównym ROM-em.
4. Jeśli zatrzymano cameraserver/qcamerasvr: wrócą po restarcie.

## 6. Kryteria STOP (przerwać, nic dalej nie robić, zebrać dmesg, zgłosić)
- LK2ND/`fastboot boot`: OKAY po ~0,5 s bez startu jądra; telefon nie pojawia się na USB; brak plików `hill_nvm*` po starcie.
- Krok A: brak `TALKMAN_HILL_BOUND` lub brak `flash-torch`. Krok B: choć jeden wynik inny niż MATCH 0x16.
- Jakiekolwiek światło z lampy w dowolnym momencie; prąd baterii rośnie trwale o > 100 mA ponad bazę; temperatura baterii +3 °C; Oops/panic/WARN; lawina błędów `msm_cci`.
- `TALKMAN_HILL_NVM_REFUSED reason=led-mode` (układ już w torch/flash przed odczytem): nie ponawiać, odciąć zasilanie (wyjąć baterię), zgłosić.
- `TALKMAN_HILL_NVM_REFUSED reason=current-level` (rejestry 02..04 mają niezerowy poziom zanim cokolwiek zrobiono; wypisane w linii `..._PRE`): zgłosić wartości; `hill_nvm_force=1` (omija TYLKO ten warunek, nadal żadnego zapisu do 02–07) wolno ustawić wyłącznie po decyzji właściciela.
- `TALKMAN_HILL_NVM_STBY_FAULT` lub `standby=FAULT` (nie udało się potwierdzić `08=0x03`): żadnych dalszych odczytów, sprawdzić, czy lampa nie świeci, zakończyć sesję restartem; jeśli układ nie jest w standby, wyjąć baterię.
- `TALKMAN_HILL_NVM_FAIL` (step=poll-error-bits / poll-timeout / poll-read / data-read / w..) dwa razy z rzędu: STOP; zebrać `..._PRE` i status.
- Odczyt 3. raz z rzędu niezgodny z poprzednimi (dane się zmieniają): nie ufać wynikowi, zgłosić.

## 7. Co przynieść z powrotem
`nvm-dumps/hill-nvm-{1,2}.bin` (64 B), `dmesg.txt`, linie `TALKMAN_HILL_NVM*`, prąd/temperatura przed i po, informacja czy `nibble=ok`, SHA-256 użytego obrazu. Dalsze użycie danych (przeliczenie prądów, E6c) poza zakresem tej procedury.
