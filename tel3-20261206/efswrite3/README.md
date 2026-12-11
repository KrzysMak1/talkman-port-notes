# Lumia 950 · zapis diagnostyczny IMS EFS v4

Binarny [talkman-efs-ims-set-v4](bin/talkman-efs-ims-set-v4) to narzędzie jednorazowego testu na telefonie z ROM-em v23. [Łatka](patches/0001-talkman-efs-ims-set-v4.patch) dodaje pięć plików źródłowych w `android-19/device/msft/talkman/telephony/efs-ims/` na bazie bieżącego drzewa v22. Program buduje się samodzielnie i uruchamia ręcznie. Bramkę w wydaniu testowym należy otworzyć na czas zatwierdzonego polecenia przez `debug.talkman.efs_ims_write=1`. Kod wymaga dokładnie wartości `1`. Po poleceniu procedura ustawia `0`.

## Przyczyna i dowody

- **Potwierdzone na telefonie 6.12.** EFS2 STAT/OPEN/READ/CLOSE działają przez DCI i lokalny callback. PUT `0x26` do `IMS_enable` pozostał bez odpowiedzi obiema drogami, a odczyt zwrócił `00`. W v23 QMI nie wykrywa IMSA ani IMSS, choć NAS/WDS/PDC działają. qcril zgłasza `qmi_client_init_instance` z kodem `-3`. Rozmowy CSFB, SMS i dane LTE działają. [Raport prób](../../android-19-port/telephony-20261206/RAPORT.md), [ROM v23](../../rom-current-20261124/ROM-12L-v23/README.md).
- **Potwierdzone offline.** W `modem.b13` pod `0x66a330` wpis `0x41` prowadzi do handlera SPC `0xc0bc05e0` w `modem.b10`. Przy `0xc0bc065c` handler przygotowuje odpowiedź `0x41` o długości 2, porównuje sześć bajtów i ustawia status 0 lub 1. Ścieżka przy `0xc0bc0714` zwraca pusty wskaźnik po wyczerpaniu licznika prób, więc także blokada może wyglądać jak cisza. W archiwalnym zrzucie rejestracji DIAG SPC i wszystkie używane operacje EFS2 miały po jednym celu `client=0, process_id=-1` (MPSS). Program odtwarza tę kontrolę na żywo przed SPC. [Wyciąg SPC](tests/spc-firmware.txt), [routing w jądrze](../../android-19/kernel/mmo/msm8994/drivers/char/diag/diagfwd.c).
- **Hipoteza.** Dostęp do zapisu może zależeć od SPC, odrębnej kontroli bezpieczeństwa albo ograniczeń ścieżki lub typu pliku. Odmowa lub cisza po SPC zamyka tę próbę bez wysłania zapisu. Pojawienie się usług IMS po zmianie bajtów wymaga osobnego pomiaru, a VoLTE wymaga jeszcze rejestracji i rozmowy IMS po LTE.

## Zakres zapisu

| Ścieżka EFS | OLD | NEW | Warunek |
|---|---:|---:|---|
| `/nv/item_files/ims/IMS_enable` | `00` | `01` | W zestawie podstawowym |
| `/nv/item_files/modem/mmode/voice_domain_pref` | `00` | `03` | W zestawie podstawowym |
| `/nv/item_files/modem/mmode/sms_domain_pref` | `00` | `01` | W zestawie podstawowym |
| `/nv/item_files/ims/ims_operation_mode` | `02` | `05` | Tylko przy `--with-opmode` |

- `--status` odczytuje cztery pozycje i działa przy wyłączonej bramce. `--apply` wymaga OLD i dokładnie jednego bajtu dla całego wybranego zbioru. Przed każdą zmianą sprawdza aktualny typ i wartość ponownie. `--restore` akceptuje wyłącznie OLD lub NEW, zapisuje tylko OLD i pomija pozycje już przywrócone. Oba tryby zapisu wymagają tokenu `--i-have-owner-approval 20261206-ims-minimal`.
- Po preflight program wysyła co najwyżej jedną komendę `DIAG_SPC_F` z sześcioma bajtami ASCII `000000` w sesji. Akceptuje wyłącznie `41 01` z poprawnym CRC. Odpowiedź `41 00`, kody bezpieczeństwa `42` lub `47`, inna długość, brak trasy i timeout kończą próbę. JSONL zapisuje kod i rozpoznaną odpowiedź. Przy odpowiedzi błędu wystarczy jej kod, a przy złym formacie log podaje długość. Odczyt i bezczynny `--restore` pomijają SPC. Wiele pasujących wpisów w tablicy DIAG przerywa próbę przed wysłaniem SPC, także gdy wszystkie prowadzą do MPSS.
- Dla `S_IFITM` (`160000`) pierwszą próbą jest EFS2 PUT z flagami 0 i jednym bajtem. Gdy PUT pozostawi plik w stanie bazowym, program używa OPEN `0x02` z flagami protokołu `0x201` (WRONLY `0x001` i TRUNC `0x200`), WRITE `0x05` jednego bajtu pod offsetem 0 i CLOSE `0x03`. Gdy PUT zadziała, OPEN/WRITE/CLOSE jest sprawdzane na kolejnym pliku. Dla zwykłego pliku `100000` dozwolone jest OPEN/WRITE/CLOSE. Po potwierdzeniu metody program używa jej na kolejnych pozycjach. OPEN pomija bit CREAT `0x040` i przekazuje mode 0. Builder sprawdza ścieżkę, rozmiar, wartości, opcję czwartego pliku i powiązanie WRITE z deskryptorem odebranym po OPEN.
- Każda próba ma `write_start`, odczyt kontrolny i `write_method` z metodą, statusem odpowiedzi oraz wynikiem pomiaru. Sukces wymaga zgodnej odpowiedzi i odczytu typu, długości oraz wartości. Zmiana wykryta mimo utraty potwierdzenia wywołuje rollback. Przed wynikiem 0 program ponownie odczytuje cały wybrany zestaw.
- Po niepowodzeniu `--apply` narzędzie próbuje przywrócić OLD w odwrotnej kolejności, wliczając bieżący plik. Pusty plik tego samego typu wolno odzyskać w tej sesji po własnej próbie OPEN z TRUNC. `--restore` przy błędzie dąży do OLD także dla już odwiedzonych pozycji. Rollback kończy odczyt. Kod 0 oznacza potwierdzony wynik, 1 oznacza zatrzymanie operacji lub błąd, 2 oznacza odrzucenie wywołania lub błąd przygotowania, 3 oznacza stan wymagający odczytu w nowej sesji.

## Ryzyka i granice wyniku

OPEN z TRUNC może opróżnić plik już przed WRITE. Przy utracie odpowiedzi dla OPEN/READ/WRITE/CLOSE/STAT program blokuje kolejne użycie danego opcode w sesji, żeby nie uznać spóźnionej odpowiedzi za nową. Może to uniemożliwić rollback. Tylko odpowiedź PUT zawiera sekwencję pozwalającą rozpoznać spóźniony pakiet. Utrata zasilania, zakończenie procesu, restart MPSS lub konkurencyjny klient DIAG również mogą zostawić stan częściowy. Blokada plikowa serializuje instancje programu. Na czas próby zapewnić spoczynek obu telefonów i wyłączyć inne klienty DIAG, narzędzia PDC oraz zmiany karty lub profilu. Lokalny callback na czas sesji przełącza mux logowania do pamięci i weryfikuje powrót po zamknięciu. Ustawienia USB pozostają w dotychczasowym trybie.

Builder dopuszcza wyłącznie SPC oraz sześć wymienionych operacji EFS2. Ścieżki są wspólne dla modemu i nie zawierają slotu. Procedura jest zatwierdzona dla RM-1104 właściciela. Obsługa parametrów i bezpieczne przerwanie dotyczą także różnic firmware RM-1105 i RM-1118. Wpływ zapisu na drugi slot RM-1118 pozostaje do weryfikacji na jego własnej kopii i za odrębną zgodą.

## Pochodzenie i weryfikacja offline

| Źródło | Wykorzystanie |
|---|---|
| [tel3/efswrite2](../efswrite2/README.md) | Baza Apache-2.0. Transport lokalnego callbacku, HDLC/CRC, korelacja PUT, odczyt, bramka i transakcja. |
| QCSuper, lokalne archiwum telefonii, rewizja `65e14771804cec8fe70ffb55552da9d85721f0eb` | Odniesienie dla opcode SPC i kodów błędów w `protocol/messages.py` oraz formatu i flag OPEN/WRITE/CLOSE w `modules/efs_shell_commands/put.py`. |
| [Firmware Lumii](../../local-resources/extracted/modem-firmware/image/) | Handler SPC w `modem.b10` i [tablica EFS2](../efswrite2/tests/efs-disassembly.txt). OPEN `0xc0bd96f0`, WRITE `0xc0bd9e50`, PUT `0xc0bdc200`. Bity 6 i 9 w ścieżce OPEN są widoczne odpowiednio przy `0xc0bd1c98` i `0xc0bd1dc4`. |
| [tel2/modem](../../tel2-20261206/modem/README.md) i [tel1/volte](../../tel1-20261206/volte/README.md) | Zestaw bajtów bazowych oraz sonda IMSA/IMSS do próby na telefonie. |

```bash
W=tel3-20261206/efswrite3
bash "$W/tests/compile-offline.sh"
patch -p1 --dry-run --fuzz=0 < "$W/patches/0001-talkman-efs-ims-set-v4.patch"
(cd "$W/bin" && sha256sum --strict -c SHA256SUMS)
```

[Log kompilacji i testów](tests/compile-offline.log), [dry-run v22](tests/patch-dry-run.log). Test buildera sprawdza wszystkie 65 536 kodów operacji w trybie odczytu i dla zapisu oraz dokładne ramki. W 19 testach integracyjnych fake DIAG sprawdza SPC, trasę, PUT bez odpowiedzi, alternatywne OPEN/WRITE/CLOSE, brak obu metod, częściowy zapis, rollback i bramki. ARM64 jest binarką PIE z interpreterem `/system/bin/linker64`. Linkowanie korzysta z lokalnego Clanga, `libdiag.so` i istniejących plików pośrednich z drzewa Androida. Próba na telefonie oczekuje na Claude’a.

## Procedura Claude’a na ROM-ie v23

### 1. Kopia, wybór zakresu i stan początkowy

Wykonać w osobnym Bashu na hoście w katalogu `work`. Wybór czwartego pliku zrobić przed uruchomieniem i zaznaczyć go w zatwierdzanym zakresie. Nie uruchamiać drugiego `--apply`, żeby dołożyć opmode. Logi i wartości wprowadzane z klawiatury są prywatne. Nie włączać `set -x`. W wynikach dla właściciela zamaskować identyfikatory urządzenia i SIM, numery, IMSI/ICCID, IMPI/IMPU oraz adresy.

```bash
set -euo pipefail
umask 077
W=tel3-20261206/efswrite3
B=flash-12l-20261126/modem-efs-20261206
D="$W/phone-private-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir "$D"
(cd "$B" && sha256sum --strict -c SHA256SUMS) > "$D/backup-check.txt"
(cd "$W/bin" && sha256sum --strict -c SHA256SUMS)
python3 -B - "$B" <<'PY'
from pathlib import Path
import sys
backup = Path(sys.argv[1])
names = ["modemst1.img", "modemst2.img", "fsg.img", "fsc.img"]
rows = [line.split() for line in (backup / "SHA256SUMS").read_text().splitlines()]
checksums = {name: digest for digest, name in rows}
assert len(rows) == 4 and set(checksums) == set(names)
assert [checksums[name] for name in names] == (backup / "phone-sha.txt").read_text().split()
print("Zgodność kopii z zapisanym odczytem telefonu 4/4")
PY

read -rs -p 'Serial ADB Lumii objętej kopią: ' L; printf '\n'
read -rs -p 'Serial ADB Infinixa: ' I; printf '\n'
[[ -n "$L" && -n "$I" && "$L" != "$I" ]]
la() { adb -s "$L" "$@"; }
ia() { adb -s "$I" "$@"; }
root_lumia() {
    la root > "$D/adb-root-private.txt" 2>&1 || return 1
    timeout 30 adb -s "$L" wait-for-device || return 1
    test "$(la shell id -u | tr -d '\r')" = 0
}
root_lumia
test "$(la shell getprop ro.product.device | tr -d '\r')" = talkman
la shell getprop ro.build.fingerprint > "$D/fingerprint-private.txt"
ia shell getprop ro.product.model > "$D/infinix-model.txt"
la shell getprop sys.usb.config > "$D/usb-before.txt"
la shell getprop persist.dbg.ims_volte_enable | tr -d '\r' | grep -Fx 1
la shell 'sed -n "/^logging_mode:/p; /^usb_connected:/p" /sys/kernel/debug/diag/status'
la shell cat /sys/kernel/debug/diag/table > "$D/diag-table-private.txt"
```

Potwierdzić w UI i logach v23, RM-1104 właściciela, zgodność urządzenia z kopią, `logging_mode: 1` oraz `usb_connected: 0`. Sprawdzić stan SIM i stabilne LTE. Zachować początkowe ustawienia Wi-Fi, danych, VoLTE i preferowanego RAT. Na czas pomiarów wyłączyć Wi-Fi, zostawić dane komórkowe, włączyć VoLTE w UI, jeśli przełącznik jest dostępny, oraz zachować tryb z LTE i możliwością CSFB.

```bash
E=/data/local/tmp/talkman-efs-ims-set-v4
Q=/data/local/tmp/talkman-qmi-ims-list
la push "$W/bin/talkman-efs-ims-set-v4" "$E" > "$D/push-private.txt" 2>&1
la push tel1-20261206/volte/tests/talkman-qmi-ims-list "$Q" >> "$D/push-private.txt" 2>&1
local_sha=$(sha256sum "$W/bin/talkman-efs-ims-set-v4")
phone_sha=$(la shell sha256sum "$E")
test "${local_sha%% *}" = "${phone_sha%% *}"
la shell chmod 0700 "$E" "$Q"
la shell setprop debug.talkman.efs_ims_write 0
efs() { la shell env LD_LIBRARY_PATH=/vendor/lib64 "$E" "$@" 2>> "$D/libdiag-private.log"; }
check_efs() {
    python3 -B - "$D/efs-before.jsonl" "$@" <<'PY'
import hashlib, json, sys
baseline, filename, *want = sys.argv[1:]
def status(path):
    with open(path) as src:
        lines = [json.loads(line) for line in src]
    assert lines[-1] == {"event": "result", "code": 0}
    return [e for e in lines if e["event"] == "status"]
paths = [
    "/nv/item_files/ims/IMS_enable",
    "/nv/item_files/modem/mmode/voice_domain_pref",
    "/nv/item_files/modem/mmode/sms_domain_pref",
    "/nv/item_files/ims/ims_operation_mode",
]
rows = status(filename)
assert len(rows) == len(want) == 4
for row, original, path, byte in zip(rows, status(baseline), paths, want):
    assert row["path"] == original["path"] == path
    assert row["type"] == original["type"] == "160000" and row["bytes"] == 1
    assert row["readback"] == byte
    assert row["sha256"] == hashlib.sha256(bytes.fromhex(byte)).hexdigest()
PY
}
mutate() (
    trap 'la shell setprop debug.talkman.efs_ims_write 0' EXIT
    la shell setprop debug.talkman.efs_ims_write 1 || exit 2
    rc=0
    efs "$@" --i-have-owner-approval 20261206-ims-minimal || rc=$?
    la shell setprop debug.talkman.efs_ims_write 0 || exit 2
    trap - EXIT
    exit "$rc"
)
boot_lumia() {
    la reboot || return 1
    timeout 180 adb -s "$L" wait-for-device || return 1
    for _ in {1..36}; do
        if test "$(la shell getprop sys.boot_completed | tr -d '\r')" = 1; then
            root_lumia
            return
        fi
        sleep 5
    done
    return 1
}
efs --status > "$D/efs-before.jsonl"
check_efs "$D/efs-before.jsonl" 00 00 00 02
la shell dumpsys isub > "$D/subscriptions-private.txt"
read -r -p 'Aktywny subId slotu 0: ' SUB
[[ "$SUB" =~ ^[0-9]+$ ]]
```

Pokazać właścicielowi potwierdzone OLD, wybrany zestaw NEW, wynik kopii 4/4 i polecenie `--restore` z tym samym zakresem. Uruchomić próbę w zakresie jego zgody z 7.12. Gdy czwarta pozycja jest objęta próbą, przed zapisem ustawić `flags=(--with-opmode)` oraz `opmode=05` w poniższym bloku. Domyślne `flags=()` zachowuje `02`.

### 2. Pomiary łączności i jedna próba zapisu

```bash
ims_sample() {
    local phase=$1
    la shell env LD_LIBRARY_PATH=/vendor/lib64 timeout 20 "$Q" > "$D/$phase-qmi.txt" 2>&1
    la shell dumpsys phone > "$D/$phase-phone-private.txt"
    la shell dumpsys telephony.registry > "$D/$phase-registry-private.txt"
    la shell dumpsys connectivity > "$D/$phase-connectivity-private.txt"
    la shell ip -6 addr show scope global > "$D/$phase-ipv6-private.txt"
    la shell service call phone 147 i32 "$SUB" > "$D/$phase-ims-tech.txt"
    la shell service call phone 144 i32 "$SUB" > "$D/$phase-ims-registered.txt"
    la shell service call phone 217 i32 "$SUB" i32 1 i32 0 > "$D/$phase-mmtel-voice-lte.txt"
    la logcat -b radio -d -v threadtime > "$D/$phase-radio-private.txt"
}
ims_sample before
```

Wykonać bazowe MO/MT, SMS i dane z punktu 3. Bez poprawnego wyniku bazowego zatrzymać próbę. Następnie wykonać dokładnie jeden przebieg `--apply`. Poczekać na jego zakończenie bez zewnętrznego timeoutu, odłączania USB i restartu.

```bash
flags=()
opmode=02
# Gdy zatwierdzono wszystkie cztery pozycje, wybrać przed uruchomieniem:
# flags=(--with-opmode)
# opmode=05
rc=0
mutate --apply "${flags[@]}" > "$D/apply.jsonl" || rc=$?
printf '%s\n' "$rc" > "$D/apply-exit.txt"
status_rc=0
efs --status > "$D/efs-after.jsonl" || status_rc=$?
printf '%s\n' "$status_rc" > "$D/status-exit.txt"
test "$(la shell getprop debug.talkman.efs_ims_write | tr -d '\r')" = 0
```

| Odczyt i log | Decyzja |
|---|---|
| Brak pojedynczej trasy albo niezgodny preflight | Zatrzymać próbę. Udokumentować przeszkodę przed SPC i brak zapisu. |
| SPC odmówiony, zablokowany, niepoprawny albo bez odpowiedzi | Zatrzymać próbę. Sprawdzić OLD z `check_efs "$D/efs-after.jsonl" 00 00 00 02`. Wykazać brak zezwolenia na zapis w tej sesji. Przy ciszy uwzględnić możliwą blokadę licznika, błąd routingu lub brak odpowiedzi firmware. |
| SPC zaakceptowany, a obie metody bez efektu z potwierdzonym OLD | Zapisać dokładne odmowy, kody EFS lub timeouty. Wniosek operacyjny dla tej konfiguracji to niedostępny zapis EFS2 przez testowany DIAG, więc VoLTE tą drogą pozostaje nieosiągalne. Gdy SPC zostało odrzucone, metody zapisu pozostają nieprzetestowane w tej sesji, a wniosek dotyczy dostępu przez SPC. |
| Kod 3, zły rozmiar, nieczytelny plik, stan mieszany lub `diag_cleanup_unverified` | Wstrzymać zapisy i restart. Zachować pierwszy odczyt i log, sprawdzić `diag/status`, następnie powtórzyć sam `--status` po 5 s i zachować wynik. Jeśli stan nadal jest niepewny, uzgodnić z właścicielem odrębny plan odzyskania. |
| Kod 1 i wszystkie cztery OLD | Udokumentować potwierdzony stan wyjściowy. Cofnięcie uznać za zakończone po zgodnym odczycie końcowym i sprawdzeniu logu. |
| Kod 0 i wszystkie wartości zgodne | Wiarygodność zapisu wynika z `write_method.outcome=verified` i niezależnej sesji odczytowej. Przejść do sprawdzenia trwałości i IMS. |

Po sukcesie:

```bash
test "$rc" = 0 && test "$status_rc" = 0
check_efs "$D/efs-after.jsonl" 01 03 01 "$opmode"
boot_lumia
```

Odblokować Lumię, poczekać do 180 s na SIM READY i LTE, sprawdzić ponownie aktywny `SUB` po restarcie i poprawić go w powłoce, jeśli się zmienił. Jeżeli stan po restarcie odbiega od oczekiwanego, zastosować odpowiednią ścieżkę z tabeli, porównać także OLD i wstrzymać kolejne zapisy. Po potwierdzeniu:

```bash
efs --status > "$D/efs-after-boot.jsonl"
check_efs "$D/efs-after-boot.jsonl" 01 03 01 "$opmode"
ims_sample after-boot
sleep 15
ims_sample after-lte
```

Jeśli za pierwszym razem brak rejestracji, powtórzyć próbkę IMS po 180 s od uzyskania LTE. Dla Bindera 147 drugie słowo po kodzie wyjątku wynosi `00000000` dla LTE i `ffffffff` przy braku rejestracji. Dla 144 oraz 217 `00000001` oznacza odpowiednio rejestrację IMS i dostępną usługę głosu MMTEL na LTE. Odnotować oddzielnie obecność IMSA, IMSS, rejestrację IMS i MMTEL. **Zapis potwierdzony bez IMSA/IMSS** oznacza, że minimalne bajty są niewystarczające na tym firmware i aktywnym profilu. **IMSA/IMSS bez rejestracji lub bez głosu** oznacza osobny problem ze świadczeniem IMS lub rejestracją.

### 3. Rozmowy, SMS i dane z Infinixem

Przeprowadzić fazy `before`, `after-lte` i `restored` odpowiednio przed zapisem, po sprawdzeniu trwałości i po cofnięciu. Numery wprowadzić prywatnie. Uruchomić dialer i w UI nacisnąć połączenie. Na Infinixie odbierać w UI, ewentualnie `ia shell input keyevent KEYCODE_HEADSETHOOK` dopiero po rozpoczęciu dzwonienia.

```bash
read -rs -p 'Numer Infinixa: ' NUMER_INFINIX; printf '\n'
read -rs -p 'Numer Lumii: ' NUMER_LUMII; printf '\n'
# MO
la shell am start -a android.intent.action.DIAL -d "tel:$NUMER_INFINIX"
# MT, po zakończeniu MO
ia shell am start -a android.intent.action.DIAL -d "tel:$NUMER_LUMII"
```

| Próba | Warunek zaliczenia |
|---|---|
| MO i MT | Odebrać w 10 s, utrzymać rozmowę co najmniej 20 s i pobrać `ims_sample FAZA-mo-active` lub `ims_sample FAZA-mt-active` podczas rozmowy. Rozłączyć najpierw z telefonu inicjującego. Powtórzyć obie strony z odrzuceniem i z rozłączeniem z telefonu odbierającego. Potwierdzić ACTIVE i powrót do IDLE w 10 s. |
| VoLTE | Aktywna rozmowa przez IMS w logu lub trackerze (np. `ImsPhoneCallTracker`), LTE przez czas rozmowy i potwierdzony głos MMTEL. Dla CSFB odnotować RAT w rozmowie i powrót do LTE. |
| Głos i DTMF | Sprawdzić słyszalność w obie strony i sekwencje `123#` z Lumii oraz `456*` z Infinixa. Potwierdzenie DTMF wymaga odsłuchu lub logu odbiornika dekodującego. Bez pomiaru wpisać „niezweryfikowane”. |
| SMS i dane | W Wiadomościach wysłać `EFS FAZA MO 01` oraz `EFS FAZA MT 01`. Sprawdzić treść i doręczenie poniżej 60 s w obu kierunkach. Przy wyłączonym Wi-Fi otworzyć stronę na Lumii przez dane komórkowe. W próbce sprawdzić LTE, globalny IPv6 i CLAT. Przy braku dowodu toru SMS zaznaczyć „transport nieustalony”. |
| Połączenie oczekujące | Wymaga trzeciego niezależnego numeru dzwoniącego na zajętą Lumię. Przy dwóch numerach odnotować „niezweryfikowane”. |

Jeżeli rozmowy, SMS lub dane uległy pogorszeniu przy zweryfikowanym NEW, przejść od razu do przywracania.

### 4. Powrót do stanu bazowego

Po udanym zapisie i testach wykonać zatwierdzony rollback. Tryb `--restore` przywraca tylko znane wartości w wybranym zakresie. W nowej sesji wysyła SPC raz, jeśli potrzebny jest zapis. Gdy SPC nie przejdzie, zatrzymać się i uzgodnić odzyskanie. Jeżeli dodatkowy odczyt wykazał już wszystkie OLD, pominąć `--restore` i zachować dowód.

```bash
efs --status > "$D/efs-before-restore.jsonl"
check_efs "$D/efs-before-restore.jsonl" 01 03 01 "$opmode"
restore_rc=0
mutate --restore "${flags[@]}" > "$D/restore.jsonl" || restore_rc=$?
printf '%s\n' "$restore_rc" > "$D/restore-exit.txt"
efs --status > "$D/efs-after-restore.jsonl"
check_efs "$D/efs-after-restore.jsonl" 00 00 00 02
test "$restore_rc" = 0
boot_lumia
```

Po starcie i odblokowaniu sprawdzić SIM, LTE i `SUB`, a następnie:

```bash
efs --status > "$D/efs-restored-boot.jsonl"
check_efs "$D/efs-restored-boot.jsonl" 00 00 00 02
ims_sample restored
la shell getprop sys.usb.config > "$D/usb-after.txt"
cmp "$D/usb-before.txt" "$D/usb-after.txt"
test "$(la shell getprop debug.talkman.efs_ims_write | tr -d '\r')" != 1
```

Powtórzyć bazowe MO/MT, SMS i dane oraz przywrócić wcześniejsze ustawienia Wi-Fi, RAT, danych i VoLTE. W razie nieczytelnego pliku, zmiany typu, błędu cofania lub niestabilności modemu wstrzymać kolejne zapisy. Przywracanie obrazów `modemst1`, `modemst2`, `fsg`, `fsc` wymaga osobnej decyzji właściciela po sprawdzeniu mapy partycji, tożsamości telefonu i zgodności kopii 4/4. [Plan awaryjny tel1](../../tel1-20261206/volte/MODEM-PLAN.md).
