# E7 · PROCEDURA TESTU lampy Hill "pełna lampa" (właściciel + sesja główna)

Stan: **nic z tego nie zostało wykonane** (etap E7 jest offline). Test świecenia robi właściciel z sesją główną, na własnym egzemplarzu RM-1104.
Kolejność jest wiążąca: do następnego kroku wolno przejść tylko, gdy poprzedni dał opisany wynik. **Pierwsze światło z lampy Hill w ogóle to krok 3 (torch poziom 1)** – E6 nigdy nie był uruchomiony na sprzęcie (E6d tylko czytał NVM).

Katalog etapu: `$WORK/camera-re16-20261211/rear-fix/codex-stages/E7-full-flash`
Pakiet: `deploy/` (deploy.sh, rollback.sh, new/…), obraz `boot-hill-full.img` (= `deploy/new/boot.img`, SHA w `SHA256SUMS`).

## 0. Zasady bezpieczeństwa (czytać przed testem)

| Zabezpieczenie | Wartość domyślna | Gdzie |
|---|---|---|
| `flash_cap_ma_total` (łączny prąd LED, obcina prądy B proporcjonalnie) | **150 mA**; bez ACK twardy max **600 mA** | `/sys/module/msm_flash/parameters/flash_cap_ma_total`, prop `…re16.flashcap` |
| Pełne Windows 2400 mA / torch poziom >2 | tylko prop `…re16.flashack=WINDOWS-2400-ACK` **i** cap; NIE używać do czasu pomiarów termicznych | `hill_win_ack` |
| Watchdog programowy | zawsze: po każdym impulsie `08=03`; `flash_high_timeout_ms=1500`, `hill_torch_timeout_ms=60000` (na próby 5000), budżet E6 800/1600 ms | kernel |
| Budżet baterii Windows, cooldown Windows 420 ms/14,8 s | włączone (`hill_win_batt=1`, `hill_win_therm=1`) | kernel |
| Tabela B musi pasować do NVM odczytanego w tym uruchomieniu | `hill_win_require_nvm=1` | kernel |
| Po wgraniu: żadnych propów | `hillflash=0` → skrypt nic nie robi, kernel `hill_stage=0` (zero zapisów do układu), `hill_win_mode=0` | |
| Po `hillflash=1`: tylko kafelek latarki | `hillstage=1`, `flashmode=0`, torch poziom 1 (jak E6) | `talkman-hill-setup.sh` |

**Awaryjne wyłączenie** (kolejno): `adb shell 'echo 0 > /sys/class/leds/flash-torch/brightness; echo 0 > /sys/module/msm_flash/parameters/hill_win_mode; echo 0 > /sys/module/msm_flash/parameters/hill_stage'` → `adb reboot` → **wyjęcie baterii** (układ Hill nie ma sprzętowego auto-off; po restarcie jądra lampa może dalej świecić, jeśli CCI nie zdążyło zgasić). Pełny rollback: `deploy/rollback.sh`.

**Ogólne kryteria STOP (każdy krok):** światło nie gaśnie po poleceniu OFF/po impulsie; prąd baterii rośnie trwale >100 mA ponad bazę; temperatura baterii +3 °C albo obudowy przy lampie „gorąca”; w dmesg `TALKMAN_HILL_OFF_FAULT`, `oops`, `WARN`, lawina `msm_cci … error`; `TALKMAN_HILL_WIN_DENY reason=…` tam, gdzie oczekiwano światła (zgłosić powód, nie obchodzić); jakikolwiek zapis z `rc<0` w `TALKMAN_HILL_WIN …`.

**Przygotowanie pomiaru (każdy krok ≥3):** drugi telefon w slow-mo 240 fps lub fotodioda przed lampą (dyfuzor/biała kartka 10 cm, nie patrzeć w diody); `adb shell 'while :; do cat /sys/class/power_supply/battery/current_now /sys/class/power_supply/battery/temp; sleep 0.2; done'` do pliku CSV; w osobnych konsolach `adb logcat -s talkman-hill` i `adb shell dmesg -w | grep -E 'TALKMAN_HILL|hill:|msm_cci|msm_flash'`. Impuls 8 ms jest za krótki na pomiar prądu baterii co 0,2 s – do oceny jasności używać wideo/fotodiody; prąd z zasilacza z limitem, jeśli jest.

Props: `P=persist.vendor.camera.talkman.re16`; zastosowanie zmian: `adb shell "setprop $P.<nazwa> <wartość>; setprop $P.hillapply 1"` (skrypt ustawia kolejno stage 0 → NVM → tabela → parametry → stage ostatni i zeruje `hillapply`).

## Krok 1 – wgranie (bez światła)
1. `bash deploy/deploy.sh` (kopia `phone-backup/`, zgodność SHA, `dd` boot na `/dev/block/mmcblk0p37` z kopią starego, reboot). Oczekiwane: `changed: 5`, `ok …`, `ok table`, `boot ok`, `REBOOTED`.
2. Po starcie: `adb shell 'uname -v; ls /sys/module/msm_flash/parameters | grep -E "hill_(stage|win_|nvm)|flash_cap"; cat /sys/module/msm_flash/parameters/hill_stage /sys/module/msm_flash/parameters/hill_win_mode'` → widać `hill_win_*`, `hill_stage=0`, `hill_win_mode=0`; `getprop persist.vendor.camera.talkman.re16.hillflash` puste. Aparat, kafelek latarki i reszta działają jak przed wgraniem (lampa: wciąż stary tor GPIO12 – kafelek NIE świeci przez Hill, bo prop=0).
3. STOP, jeśli system nie startuje (rollback: `fastboot boot` głównego boot.img lub `rollback.sh` z LK2ND) albo brak parametrów `hill_win_*` (uruchomiło się inne jądro).

## Krok 2 – skrypt, NVM, tabela (zero światła)
```
adb shell "setprop $P.hillflash 1"          # uruchamia talkman-hill-setup.sh
adb logcat -d -s talkman-hill | tail -20
adb shell cat /sys/module/msm_flash/parameters/hill_win_status
```
Oczekiwane: `nvm: rc=0 pages=0xf nibble=ok …`, `table loaded from /data/vendor/camera/hill_btable.txt`, `applied: stage=1 mode=0 …`; w statusie `nvm_state=1`, `nvm_crc=<UNIT-DATA>`, `table_nvm=<UNIT-DATA>`, `table_n=200`, `cap_ma=150`, `fired=0`. Brak światła, prąd/temperatura bez zmian. W dmesg `TALKMAN_HILL_NVM_DONE rc=0 pages=0xf nibble=ok standby=ok` i `TALKMAN_HILL_WIN table loaded n=200 nvm=<UNIT-DATA>`. Zrzut NVM porównać z `E6d-hill-nvm/nvm-dumps/hill-nvm-1.bin` (`hill_nvm` param: te same 128 znaków hex).
STOP: `TALKMAN_HILL_NVM_REFUSED`, `table REJECTED`, `nvm_state` ≠ 1, rozbieżność NVM z zapisem E6d, jakiekolwiek światło.

## Krok 3 – kafelek latarki, torch poziom 1 (pierwsze światło Hill)
Zawartość = E6 kroki C, D, E z `E6-hill-flash/PROCEDURA-KROK3.md`, ale przez props.
a) Blokada: `adb shell "setprop $P.hillstage 0; setprop $P.hillapply 1"`; potem `adb shell 'echo 1 > /sys/class/leds/flash-torch/brightness'` → oczekiwane `TALKMAN_HILL_DENY torch stage=0`, BRAK światła.
b) `adb shell "setprop $P.hillstage 1; setprop $P.hillapply 1"`; skrócić auto-off: `adb shell 'echo 5000 > /sys/module/hill/parameters/torch_timeout_ms'`; `adb shell 'echo 1 > /sys/class/leds/flash-torch/brightness; sleep 2; echo 0 > /sys/class/leds/flash-torch/brightness'`. Oczekiwane: `TALKMAN_HILL_TORCH level=1 …`, słabe jednolite światło 3 diod, zgaszenie <100 ms po `echo 0`; **zapisać wzrost prądu baterii = pierwszy pomiar mA dla poziomu 1** (STOP przy >300 mA wzrostu).
c) Watchdog: `echo 1 > …/brightness; sleep 8` → po 5 s `TALKMAN_HILL_OFF reason=torch-timeout`; powtórzyć raz.
d) Kafelek: włączyć latarkę z paska szybkich ustawień (HAL: `QCameraTorch`, brightness wg `…re16.torchlevel`, domyślnie 1), wyłączyć; powtórzyć 3 razy.
e) Seria 10 × (2 s świeci, 5 s przerwy), potem raz 10 s ciągle; temperatura przed/po.
Poziom wyżej (opcjonalnie, po pomiarze z b): `setprop $P.torchmax 2; setprop $P.torchlevel 2; hillapply 1` – poziom >2 wymaga ACK i zgody właściciela.

## Krok 4 – profil Windows-flash: wyzwalacz stołowy (`hill_win_fire`), 50 mA
Cel: czy licznik prądu w trybie `0xE7` w ogóle świeci i czy `08` wraca do `0x03`.
```
adb shell "setprop $P.hillstage 2; setprop $P.flashmode 2; setprop $P.flashcap 50; setprop $P.flashms 8; setprop $P.hillapply 1"
adb shell cat /sys/module/msm_flash/parameters/hill_win_regs          # przed: 08=03
adb shell 'echo 1 > /sys/module/msm_flash/parameters/hill_win_fire'    # JEDEN impuls
adb shell cat /sys/module/msm_flash/parameters/hill_win_regs          # po: 08=03 (standby), 02..04 = liczniki
adb shell dmesg | grep TALKMAN_HILL_WIN | tail -3
```
Oczekiwane: `TALKMAN_HILL_WIN flash c02=.. c03=.. c04=.. total=50mA cap=50mA ms=8 …`, krótki błysk (≈8–20 ms) tylko jednej diody (cel domyślny „0 0” wybiera wiersz z LED ciepłą), `08=03` po impulsie. Powtórzyć 5 razy, odstęp ≥5 s. Zmiana koloru: `echo "100 90" > …/hill_win_target` (zimny: LED reg03), `echo "260 90" > …` (bursztyn: reg04), `echo "0 0" > …` (domyślny).
STOP: brak błysku przy 5 próbach (informacja, nie błąd: semantyka licznika w trybie 0xE7 niezweryfikowana — wtedy ZATRZYMAĆ się, zgłosić `hill_win_regs`), `08` ≠ `03` po impulsie, światło trwa po impulsie, `rc<0`.

## Krok 5 – drabina prądu łącznego (ten sam wyzwalacz)
Dla każdego progu: ustawić `flashcap`, `hillapply 1`, 5 impulsów po 8 ms (odstęp ≥5 s), zapis: jasność (slow-mo/fotodioda), `current_now` (maks.), temperatura baterii, `hill_win_status` (`last_c`, `last_batt_code`).

| Próg | `flashcap` | Kryterium przejścia do następnego |
|---|---|---|
| 5a | 100 mA | błysk wyraźnie jaśniejszy niż 50 mA, `08=03`, T +<1 °C |
| 5b | **150 mA (domyślny)** | jw.; zapas napięcia: brak restartu/zaniku ekranu |
| 5c | 250 mA | jw.; `last_batt_code` 1 lub 2 (4 = brak historii → Windows obcina do 250) |
| 5d | 400 mA | jw.; STOP przy spadku VPH/zaniku ekranu, T +>2 °C |
| 5e | **600 mA (twardy max bez ACK)** | jw.; dopiero z pomiarem termicznym LED/obudowy |
Powyżej 600 mA **nie wolno** bez osobnej decyzji właściciela po analizie danych z 5a–5e (ACK + cap; do 2400 mA zapad VPH ~15 ms wg hraj9258).
Seria: przy 150 mA 10 impulsów co 1 s, potem co 0,25 s (cooldown Windows ma zablokować po ~24 zdjęciach; E6 po ~800 ms obciążenia: oczekiwane `TALKMAN_HILL_WIN_DENY reason=windows-cooldown|e6-cooldown`) – **to ma być odmowa, nie błysk**.

## Krok 6 – długość impulsu
Przy 150 mA: `flashms` 8 → 20 → 40 → 80 (maks. normalnego trybu Windows). Dla każdej: 3 impulsy, `08=03`, brak ciepła; zapis kodu timera w logu (`07`: 8 ms→0x03, 40→0x0b). Uwaga: timer `07` nie jest wiarygodnym zabezpieczeniem (hraj9258) – gaszenie robi zapis `08=03` po impulsie.

## Krok 7 – ścieżka aparatu (HAL), po 4–6
1. Torch HAL: aparat Open Camera → lampa „Torch” (jak E6 krok G); `hillstage 2`.
2. Strobe HAL (tryby ON/AUTO) świeci torchem (jak do tej pory, poziom z `torchlevel`). Opcje wg propów: `flashauto=1` (AUTO wg wzoru lux_idx, próg `flashauto_thr` 250 = HIPOTEZA), `flashpre=1` (timeout preflashu 1,5·fps+3 klatek), `flashwb=1` (zapis (RG,BG) do `hill_win_target`). Logcat: `TALKMAN_FLASH_AUTO`, `TALKMAN_FLASH_PRE`, `hill_win_target`.
3. Natywny tor (CFG_FLASH_HIGH z mm-camera, o ile Clark zgłosi lampę po `hillflash=1`): `flashmode 2`; log `TALKMAN_HILL_WIN flash …` przy zdjęciu z lampą. Bez synchronizacji: błysk przy `CFG_FLASH_HIGH` (≈300–400 ms przed ekspozycją wg hraj9258 – zdjęcie ciemne). Synchronizacja z klatką: `flashsof 1` (kernel ma teraz haki SOF/capture-request w ISP; do sprawdzenia, że `flash_sof_count` rośnie i błysk wypada w ramce zdjęcia). Dopiero tu: `flashms` ≈ czas ekspozycji + odczyt (≤80).
4. Preflash pulsowy (eksperyment, bit 2): `flashmode 6` (=2+4) – tylko jeśli natywny tor woła `CFG_FLASH_LOW`; domyślnie wyłączone, NIE 1:1 z Windows.
Dane do zebrania: dmesg i logcat z całego kroku, zdjęcia z/bez lampy (scena `SCENA-TESTOWA.md`), temperatura po serii.

## Zbieranie wyników
`dmesg`, `logcat -s talkman-hill QCameraTorch QCamera2HWI`, CSV prądu/temperatury, wideo slow-mo, `hill_win_status` po każdym kroku, wartości `flashcap`/`flashms` oraz SHA obrazu (`SHA256SUMS`). Dane NVM/tabeli właściciela: nie publikować.
