# L2 • Błysk Hill wyzwalany przez sensor (procedura właściciela)

Sonnet (L2) • 22.12.2026, po recenzji • nic z tego nie wykonano na urządzeniu.

**Nie przechodzić do 100 mA bez potwierdzonego światła przy 50 mA.** `rc=0`, `fired` i końcowe `08=03` nie dowodzą emisji. Dowodem jest tylko obserwacja odbicia (lepiej: fotodioda albo film 240 kl./s).

## Warunki i STOP

- Telefon chłodny, bateria naładowana. Biała kartka ok. 10 cm od lampy, patrzeć na odbicie, nie w diody.
- Przy każdej próbie zapisać: numer, czas, temperaturę baterii, `dmesg | grep TALKMAN_HILL`, logcat (`talkman-hill`, `TALKMAN_HILL_SMIA`, `avc`), `hill_win_status`, `hill_win_regs`.
- STOP gdy: lampa nie gaśnie, `08` inne niż `03` po próbie, `OFF_FAULT`, `status09` z bitem 1, błędy CCI lub ostrzeżenia jądra, zamrożenie podglądu, restart, grzanie, wzrost temperatury baterii ≥3 °C. Nie próbować usuwać blokady kolejnym błyskiem.
- STOP także gdy w dmesg pojawi się `TALKMAN_HILL_OFF reason=guard` (zadziałał zapasowy OFF) albo `gave up` / `still armed`.

## Awaryjne gaszenie (w tej kolejności)

1. `echo 0 > $B`. Poza latarką zleca nową rundę `08=03` z toru sensora, także po zamknięciu aparatu.
2. Zamknąć aplikację aparatu (`RELEASE` też ponawia OFF).
3. `cat $M/hill_win_regs`, wymagane `08=03`.
4. **Dopiero po potwierdzonym `08=03`**: `echo 0 > $M/hill_win_mode`, `echo 1 > $M/hill_stage`. Nie ustawiać `hill_stage=0` przed OFF: to bramka zapisów, nie wyłącznik, i niczego nie gasi.
   **Wyjątek: test „prime” starym `hill_win_fire` (tor L1).** Ten tor nie ma zapasowego OFF i samo `echo 0 > $B` niczego nie wyśle. Po nieudanym OFF: `echo 1 > $M/hill_stage; echo 1 > $B; echo 0 > $B` (latarka na chwilę się zaświeci), potem krok 3.
5. Jeżeli dalej świeci albo `hill_win_regs` nie daje `08=03`: wyłączyć telefon i wyjąć baterię.

Sterownik sam uzbraja zapasowy OFF (500 ms) przed `08=e7`; po błędach I2C ponawia 30 razy co 100 ms, potem co 1 s (razem ok. minuty) i wypisuje `gave up`. `brightness=0`, `hill_sensor_arm=0`, każde `INIT/LOW/OFF/RELEASE` i wybudzenie zaczynają nową rundę. Przed uśpieniem i wyłączeniem sterownik próbuje zgasić Hill i anuluje oczekujący strzał.

Skróty (powłoka root): `P=persist.vendor.camera.talkman.re16`, `M=/sys/module/msm_flash/parameters`, `B=/sys/class/leds/flash-torch/brightness`, `A=/sys/class/leds/flash-torch/hill_sensor_arm`.

## 0. Wymagania wstępne

Wykonane kroki 1–3 z [procedury L1](../L1-lampa-blysk/PROCEDURA-TESTU.md) (NVM `nvm_state=1`, `table_n=200`, CRC zgodne, prawa latarki). Wdrożone [L2](deploy/README.md) i restart.

## 1. Kontrola latarką (bez toru sensora)

`$P.flashesensor=0`, `hillflash=1`, `hillstage=1`, `flashmode=0`, `torchmax=1`, następnie `setprop $P.hillapply 1`. Poczekać na wpis `applied:`. Kafelek latarki: krótko włączyć i wyłączyć, ma świecić i zgasnąć. Bez tego STOP.

## 2. Włączenie toru L2 (jeszcze bez błysku)

1. `$P.flashsof=0`, `$P.flashcap=50`, `$P.flashesensor=1`, `setprop $P.hillapply 1`.
2. Oczekiwane: `cat $M/hill_win_sensor` = `1`, `stat -c '%U:%G:%a' $A` = `system:camera:220`, `ls -lZ $A` (oczekiwany kontekst `sysfs_leds`; przy `sysfs` zapisać linie `avc`, SELinux jest teraz permissive), `hill_stage=1`.
3. Latarka musi być zgaszona (`brightness=0`). Przy włączonej latarce tor sensora odmawia (`-EBUSY`).
4. W tym trybie stary wyzwalacz `hill_win_fire` i podsystemowe `CFG_FLASH_LOW` bez bitu 2 są celowo odrzucane.

## 3. Jeden błysk 50 mA ze stołu przy otwartym podglądzie

1. Otworzyć aparat (tył, tryb zdjęć, sam podgląd, flesz w aplikacji OFF). Ciemne otoczenie ułatwia obserwację.
2. Po kolei: `echo 50 > $M/flash_cap_ma_total`, `echo 8 > $M/hill_win_ms`, `echo 2 > $M/hill_win_mode`, `echo 2 > $M/hill_stage`. Sprawdzić `cat $M/flash_load_budget_ms` = `800` (przy `0` tor sensora odmawia).
3. Tuż przed strzałem `cat $M/hill_win_status` **musi** pokazać `cap_ma=50` i `ack=0`; inaczej STOP. Tor sensora i tak nie przekracza 600 mA, także przy ACK.
4. **Raz:** `echo 1 > $M/hill_win_fire_sensor; echo rc=$?`. Powłoka pokaże przy każdym błędzie tylko `rc=1`; właściwy kod czytać z linii dmesg `bench ... rc=`. Brak tej linii oznacza brak otwartej sesji aparatu (`-19`).
5. Od razu `cat $M/hill_win_regs` (`08=03`) i dmesg; dopiero potem `echo 0 > $M/hill_win_mode`, `echo 1 > $M/hill_stage`. Bez `08=03` patrz „Awaryjne gaszenie”.

Oczekiwane linie dmesg (kolejność):

```
TALKMAN_HILL_SMIA caps=1 clock=1800 div=4 width=48000 us=8000
TALKMAN_HILL_SMIA hold frames=3 ms=<ok. 70..200>
TALKMAN_HILL_SMIA strobe_status=<00 albo 01>
TALKMAN_HILL_WIN flash c02=1 c03=0 c04=0 total=50mA cap=50mA ms=8 ... rc=0 status09=00 prime=0
TALKMAN_HILL_SMIA bench session=<n> rc=0
```

`caps` może być też 3. `strobe_status` to tylko diagnostyka (wg nazw CCS bit 0 = strob przesunięty na później).

| Objaw | Znaczenie | Dalej |
|---|---|---|
| `rc=-19` bez linii `caps=` | brak sesji tylnego sensora albo sensor nie strumieniuje | otworzyć podgląd, powtórzyć raz |
| `caps=0` / `caps=... rc<0` | IMX230 nie zgłasza strobu SMIA | STOP, gałąź SMIA nie ma zastosowania |
| `clock=` inne niż `1800`/`99a`, `rc=-22` | nieznany zegar | STOP, zapisać wartość |
| `rc=-1` bez linii `DENY` | bramka toru sensora: `hill_stage`, `hill_win_mode`, `require_nvm`, `batt`, `therm` albo `flash_load_budget_ms<=0` | sprawdzić parametry, nie obchodzić |
| `rc=-110` | brak SOF z ISP | STOP, zapisać `flash_sof_count` przed i po |
| `DENY reason=...` | bramka (NVM, bateria, cooldown) | usunąć przyczynę, nie obchodzić |
| `hold frames=0 ms=250` | SOF ustały w trakcie | STOP, zapisać log |
| `rc=0`, brak światła | patrz „Hipotezy” | najwyżej 5 prób co ≥10 s, potem STOP przed 5a |

Podgląd może na ułamek sekundy przestać aktualizować ekspozycję (sterownik trzyma mutex sensora przez 3 klatki). To oczekiwane.

## 4. Jeden błysk z aplikacji aparatu

Dopiero po udanym kroku 3. Ustawienia jak w 3.2 (`cap 50`, `mode 2`, `stage 2`), `flashsof` nadal 0; przed zdjęciem znów wymagane `cap_ma=50 ack=0`. W aplikacji tył, flesz ON, pojedyncze zdjęcie (bez serii, HDR i nocnego składania), potem `08=03` w `hill_win_regs` i dopiero `mode 0`, `stage 1`.

Oczekiwane: logcat `TALKMAN_HILL_SMIA mode=... arm_rc=0`, dmesg jak w kroku 3 (bez linii `bench`). `arm_rc<0` oznacza odmowę, zdjęcie powstaje bez lampy i bez zastępczej latarki.

**Ten krok sprawdza tylko, czy aparat wyzwala błysk.** Przy `flashsof=0` błysk następuje przed żądaniem zdjęcia, a ZSL może zapisać klatkę sprzed błysku. Ciemne zdjęcie nie jest tu porażką.

### 4b. Opcjonalnie: powiązanie z klatką (`flashsof=1`)

Hipoteza. `echo 1 > $M/flash_sof_sync`, jedno zdjęcie z fleszem. Sukces: `TALKMAN_HILL_SMIA capture session=.. phase=3 rc=0`, światło i oświetlone zdjęcie. `phase=1 rc=-110` oznacza, że HAL1 nie wysyła żądań klatek do ISP (błysku nie będzie, to bezpieczne). Wrócić do `flash_sof_sync=0`.

## 5. Drabina E7 (tylko po powtarzalnym świetle w kroku 3)

Jak krok 3, zmienia się tylko `flash_cap_ma_total` (w stanie rozbrojonym); przed każdą próbą `hill_win_status` z oczekiwanym `cap_ma` i `ack=0`. Po 5 pojedynczych prób, przerwa ≥10 s (L2 liczy do cooldownu całe okno 254 ms).

| Krok | Limit | 02/03/04 (row=67, bez redukcji baterii) | Warunek |
|---|---:|---|---|
| 5a | 100 mA | 02 00 00 | wyraźnie jaśniej niż 50 mA, ΔT <1 °C |
| 5b | 150 mA | 03 00 00 | brak zapadu napięcia i restartu |
| 5c | 250 mA | 04 01 00 | kod baterii 1 lub 2 |
| 5d | 400 mA | 07 01 00 | STOP przy zapadzie VPH lub ΔT ≥2 °C |
| 5e | 600 mA | 0b 01 00 | tylko z pomiarem termicznym LED i obudowy |

Nie ustawiać ACK, nie ruszać `hill_nvm_force`.

## Hipotezy do rozstrzygnięcia pomiarem

| Hipoteza | Pomiar |
|---|---|
| **Brak światła, bo tor sensora nie robi „prime”** (zapis trybu latarki przed `08=e7`; wyłączony w `hill_win.c` ok. w. 404, `prime = !sensor && ...`). Wg wcześniejszego pomiaru opisanego w komentarzu `msm_flash_hill.c` tryb flash uruchamiany wprost z czuwania nie startował (przetwornica indukcyjna); w kodzie Windows prime nie ma | `rc=0`, `caps=1`, brak światła w kroku 3, a ten sam prąd ze stołu L1 (`flashesensor=0`, `hill_win_prime=1`, `hill_win_fire`) świeci. Wtedy potrzebna zmiana kodu i nowa paczka, nie obejście propem |
| Hill świeci dopiero na sygnał FSTROBE z sensora | światło w kroku 3, a w L1 (sam `08=e7`) brak. Fotodioda: długość błysku ≈ `hill_win_ms` |
| Hill świeci od samego `08=e7`, a w L1 był za krótki, żeby go zauważyć | błysk wyraźnie dłuższy niż `hill_win_ms` (do ok. 200 ms) |
| Licznik kodu `07` nie startuje przed strobem | światło mimo że strob przychodzi dziesiątki ms po uzbrojeniu |
| Wyjście strobu IMX230 jest podłączone do FSTROBE | brak światła przy `rc=0` i `caps=1` nie rozstrzyga, potrzebny oscyloskop na FSTROBE |
| Szerokość strobu = `hill_win_ms` wystarcza | przy rolling shutter możliwy pas na zdjęciu; Windows liczy długość z ekspozycji i odczytu |

## Po próbie

`$P.flashesensor=0`, `flashsof=0`, `hillstage=1`, `flashmode=0`, `flashcap=150`, `setprop $P.hillapply 1`. Sprawdzić `hill_win_sensor=0` i kafelek latarki.
