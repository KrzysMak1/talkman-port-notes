# Lumia 950 · minimalna próba uruchomienia IMS

[Binarka AArch64](tests/talkman-efs-ims-set) · [łata dla v22](patches/0001-talkman-efs-ims-set.patch) · [wynik testów offline](tests/compile-offline.log)

## Diagnoza i zakres

**Potwierdzone.** Na telefonie z ROM-em v23 sonda QMI wykazała po 0 instancji IMSA i IMSS przy działających NAS, WDS i PDC. qcril zgłaszał `qmi_client_init_instance` z kodem `-3`. Odczyt tel2 przez DCI/MPSS, podsystem 19, zwrócił dla wszystkich czterech pozycji dokładnie jeden bajt, bez prefiksu `07`. Poniższe wartości OLD pochodzą z tego odczytu. W drzewie źródeł bazą łaty jest ROM v22. [Raport v23](../../rom-current-20261124/ROM-12L-v23/README.md), [pomiar i wnioski tel2](../../tel2-20261206/modem/README.md), [stan telefonii](../../android-19-port/telephony-20261206/RAPORT.md).

**Hipoteza.** Aktywna konfiguracja modemu może utrzymywać usługi IMS w stanie wyłączonym. Dopiero pomiar po zmianie bajtów i restarcie pokaże, czy same flagi wystarczą. Zgodne wartości po restarcie i dalszy brak IMSA/IMSS wskazują, że potrzebny jest jeszcze inny warunek po stronie modemu. Pojawienie się usług otwiera próbę rejestracji u konkretnego operatora.

| Kolejność zapisu | Ścieżka bezwzględna | OLD | NEW | Wybór |
|---:|---|---|---|---|
| 1 | `/nv/item_files/ims/IMS_enable` | `00` | `01` | etap 1 i 2 |
| 2 | `/nv/item_files/modem/mmode/voice_domain_pref` | `00` | `03` | etap 1 i 2 |
| 3 | `/nv/item_files/modem/mmode/sms_domain_pref` | `00` | `01` | etap 1 i 2 |
| 4 | `/nv/item_files/ims/ims_operation_mode` | `02` | `05` | etap 2, flaga `--with-opmode` |

## Narzędzie i ryzyko

- `--status` odczytuje wszystkie cztery ścieżki przez `STAT → OPEN(O_RDONLY) → READ → CLOSE`. Podaje typ EFS, długość, bajt i SHA-256 z dokładnie jednego odczytanego bajtu. Brak pliku, inny typ, inna długość lub błąd transportu kończą pomiar kodem różnym od zera.
- `--apply` przed pierwszym zapisem wymaga OLD dla **całego** wybranego zestawu. Ponawia porównanie bezpośrednio przed każdą zmianą. Zwykły plik `100000` używa EFS2 `OPEN(O_WRONLY|O_TRUNC, bez O_CREAT) → WRITE(1 B, offset 0) → CLOSE`. Plik typu item `160000` używa jednoramkowego EFS2 `PUT(1 B)` z flagami 0 i weryfikacją sekwencji odpowiedzi. `PUT` działa bez deskryptora. Obie ścieżki kończą się osobnym odczytem i sprawdzeniem typu, długości i wartości.
- Po pierwszym błędzie operacji `--apply` próbuje odtworzyć OLD w odwrotnej kolejności, wliczając plik, dla którego zapis zdążył się rozpocząć. Odtworzenie pustego zwykłego pliku jest dozwolone tylko w tej samej sesji po własnej próbie `OPEN(O_TRUNC)`. `--restore` przed pierwszym zapisem akceptuje dla wybranego zestawu wyłącznie OLD lub NEW, pomija OLD po ponownym odczycie i zapisuje wyłącznie OLD. Przy błędzie zachowuje uprzednio przywrócone OLD i sprawdza aktualny plik.
- Kod zwrotu `0` oznacza powodzenie polecenia, `1` oznacza niepowodzenie pomiaru lub operacji, `2` oznacza odrzucone wywołanie lub błąd przygotowania sesji, a `3` oznacza niepotwierdzone odtworzenie po rozpoczęciu zmiany. Dziennik JSONL pokazuje oczekiwane OLD/NEW i zaobserwowany readback z SHA-256. `null` oznacza brak pełnego odczytu jednego bajtu. Po każdym błędzie przed kolejną decyzją wykonać osobny `--status` i przeczytać dziennik.
- Włącznik zapisu to ulotne `debug.talkman.efs_ims_write=1`. Domyślnie wymaganie tej wartości blokuje zapis. W próbie v23 włącznik ma być aktywny na czas każdej zatwierdzonej operacji. Druga bramka wymaga argumentu `--i-have-owner-approval 20261206-ims-minimal` dla `--apply` lub `--restore`. Łata dodaje samodzielny kod narzędzia w `telephony/efs-ims/`. Uruchomienie następuje ręcznie po przesłaniu binarki, bez wpisu startowego.
- Utrata zasilania, SSR lub przerwanie procesu może zostawić stan częściowy. Blokada plikowa serializuje instancje tego narzędzia, a EFS nie daje transakcji na czterech plikach ani porównania i zapisu w jednej operacji. Na czas zapisu odłączyć inne narzędzia DIAG i operacje na profilu/SIM. `PUT` ma wewnętrzne ścieżki tworzenia/zastąpienia w firmware. Narzędzie dopuszcza go wyłącznie po świeżym odczycie istniejącego `S_IFITM`, więc wyścig ze zmianą typu lub usunięciem po stronie modemu nadal stanowi ryzyko. Sprawdzenie zwrotne dotyczy typu i treści, a metadane mogą zmienić się wewnątrz EFS.
- Zapisywać wyłącznie na egzemplarzu RM-1104 objętym zgodą i kopią 4/4. Kod nie podmienia modelu i nie wybiera slotu. Dla RM-1105 i RM-1118 zaczynać od samego `--status`. Znaczenie globalnych ścieżek MPSS wobec obu subskrypcji DSDS pozostaje do ustalenia oddzielnie. Zmiana preferencji IMS może pogorszyć rozmowy, SMS lub rejestrację w sieci, w tym dostępność połączeń alarmowych. Próbę wykonywać przy dostępnym drugim telefonie. Test nie obejmuje wybierania numerów alarmowych.

## Dowody offline i pochodzenie

| Materiał | Użycie |
|---|---|
| [Klient EFS tel2](../../tel2-20261206/modem/src/talkman-efs-read.c) i [builder tel2](../../tel2-20261206/modem/src/efs_protocol.c), Apache-2.0 | ABI biblioteki `libdiag.so`, DCI/MPSS, kodowanie odczytu i obsługa odpowiedzi. |
| P1sec/QCSuper, lokalne archiwum `archiwum/telefonia/sim-activation-20261101/QCSuper` (`65e14771804cec8fe70ffb55552da9d85721f0eb`, GPL-3.0) | Niezależna referencja formatu `OPEN/WRITE/CLOSE` z `modules/efs_shell_commands/put.py` i numerów operacji z `protocol/efs2.py`. Kod C oparty na tel2 i własnej implementacji formatu. |
| [Firmware Lumii](../../local-resources/extracted/modem-firmware/image/) | Tablica EFS2 w `modem.b13`, wpis `0x679dc8` dla OPEN i `0x679ec0` dla PUT. Dekodowanie zapisu z handlerów Hexagon i rozgałęzienie dla `S_IFITM`. [Wyciąg z disassembly](tests/efs-disassembly.txt). |
| [Plan MBN z 25.11](../../android-19-port/volte/modem-ims-plan.md), [plan tel1](../../tel1-20261206/volte/MODEM-PLAN.md), [katalog OEM](../../local-resources/extracted/modem-firmware/image/modem_pr/mcfg/configs/) | Źródła wartości kandydujących. Zakres próby wyznacza tabela z zatwierdzonymi czterema bajtami. |
| [Sonda tel1](../../tel1-20261206/volte/src/diagnostyka/talkman-qmi-ims-list.c) i `ITelephony$Stub` z lokalnej kompilacji 12L | Sonda usług na porcie qcril 128. `javap -constants` potwierdza transakcje Binder 147 (technologia), 144 (rejestracja) i 217 (dostępność MMTEL). |

Odtworzenie kompilacji i testów z katalogu `work`:

```bash
bash tel3-20261206/efswrite/tests/compile-offline.sh
patch -p1 --dry-run --fuzz=0 < tel3-20261206/efswrite/patches/0001-talkman-efs-ims-set.patch
```

Emulator DIAG sprawdza ramki i stan plików po obu typach zapisu. Próby obejmują brak zgody, domyślną blokadę, obce argumenty i polecenia, stan OLD/NEW, inny rozmiar i brak pliku, błędy OPEN/READ/WRITE/CLOSE/PUT, opóźnioną odpowiedź, rozbieżny readback i niepełny rollback. Zbudowano PIE AArch64 z lokalnymi bibliotekami v22. Weryfikacja zapisu na sprzęcie pozostaje etapem Claude.

## Procedura Claude na v23

### 1. Stan bazowy i kopia

Użyć niezależnej sesji Bash na hoście w `work`. Prywatne logi trzymać lokalnie z `umask 077`. Przed pokazaniem zrzutów zamaskować identyfikatory urządzenia i SIM, numery, IMSI/ICCID, IMPI/IMPU oraz adresy. Odczyt kontrolny `efs-before.jsonl` zachowuje dokładne bajty i typy przed zapisem. Pokazać właścicielowi tabelę, odczyt, wynik kontroli kopii 4/4 i polecenie rollbacku. Użyć zgody z 6.12 wyłącznie dla tego egzemplarza i tego zakresu. Przy zmianie egzemplarza lub niezgodności kopii zatrzymać próbę.

```bash
W=tel3-20261206/efswrite
B=flash-12l-20261126/modem-efs-20261206
umask 077
D="$W/phone-private-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$D"
(cd "$B" && sha256sum --strict -c SHA256SUMS)
python3 -B - "$B" <<'PY'
from pathlib import Path
import sys
backup = Path(sys.argv[1])
by_name = {name: digest for digest, name in
           (row.split() for row in (backup / "SHA256SUMS").read_text().splitlines())}
names = ["modemst1.img", "modemst2.img", "fsg.img", "fsc.img"]
assert set(by_name) == set(names)
assert [by_name[name] for name in names] == (backup / "phone-sha.txt").read_text().split()
print("Kopia zgodna z zapisanym odczytem telefonu 4/4")
PY
adb devices -l
read -r -p 'Serial ADB Lumii objętej kopią: ' L
read -r -p 'Serial ADB Infinixa: ' I
test -n "$L" && test -n "$I" && test "$L" != "$I"
adb -s "$L" root
timeout 30 adb -s "$L" wait-for-device
test "$(adb -s "$L" shell id -u | tr -d '\r')" = 0
test "$(adb -s "$L" shell getprop ro.product.device | tr -d '\r')" = talkman
adb -s "$L" shell getprop ro.build.fingerprint > "$D/fingerprint.txt"
adb -s "$I" shell getprop ro.product.model
adb -s "$L" push "$W/tests/talkman-efs-ims-set" /data/local/tmp/talkman-efs-ims-set
adb -s "$L" push tel1-20261206/volte/tests/talkman-qmi-ims-list /data/local/tmp/talkman-qmi-ims-list
host_sha=$(sha256sum "$W/tests/talkman-efs-ims-set") &&
    phone_sha=$(adb -s "$L" shell sha256sum /data/local/tmp/talkman-efs-ims-set) &&
    test "${host_sha%% *}" = "${phone_sha%% *}"
adb -s "$L" shell chmod 0700 /data/local/tmp/talkman-efs-ims-set /data/local/tmp/talkman-qmi-ims-list
```

Każde polecenie przygotowania musi się powieść. Sprawdzić zgodność wariantu, ROM-u v23 i prywatnego potwierdzenia kopii względem telefonu. Zachować początkowe ustawienia Wi-Fi, danych, VoLTE i preferowanego RAT. Na czas pomiarów wyłączyć Wi-Fi, pozostawić dane komórkowe, włączyć VoLTE w UI, jeśli opcja jest dostępna, i pozostawić tryb umożliwiający LTE oraz awaryjny powrót do CS. Jeżeli startowe `persist.dbg.ims_volte_enable` jest inne niż `1`, ustalić przyczynę przed próbą.

```bash
approve=20261206-ims-minimal
efs() {
    adb -s "$L" shell env LD_LIBRARY_PATH=/vendor/lib64 \
        /data/local/tmp/talkman-efs-ims-set "$@"
}
check_efs() {
    python3 -B - "$D/efs-before.jsonl" "$@" <<'PY'
import hashlib, json, sys
baseline, file, *want = sys.argv[1:]
with open(file) as src:
    events = [json.loads(line) for line in src]
with open(baseline) as src:
    initial = [json.loads(line) for line in src]
paths = [
    "/nv/item_files/ims/IMS_enable",
    "/nv/item_files/modem/mmode/voice_domain_pref",
    "/nv/item_files/modem/mmode/sms_domain_pref",
    "/nv/item_files/ims/ims_operation_mode",
]
rows = [event for event in events if event["event"] == "status"]
types = {e["path"]: e["type"] for e in initial if e["event"] == "status"}
assert len(rows) == len(want) == 4 and events[-1] == {"event": "result", "code": 0}
for row, path, byte in zip(rows, paths, want):
    assert row["path"] == path and row["type"] == types[path] and row["type"] in ("100000", "160000")
    assert row["bytes"] == 1 and row["readback"] == byte, row
    assert row["sha256"] == hashlib.sha256(bytes.fromhex(byte)).hexdigest(), row
PY
}
mutate() {
    local rc=0
    adb -s "$L" shell setprop debug.talkman.efs_ims_write 1 || return 1
    efs "$@" --i-have-owner-approval "$approve" || rc=$?
    adb -s "$L" shell setprop debug.talkman.efs_ims_write 0 || return 1
    return "$rc"
}
boot_lumia() {
    adb -s "$L" reboot || return 1
    timeout 180 adb -s "$L" wait-for-device || return 1
    local i
    for i in $(seq 1 36); do
        if test "$(adb -s "$L" shell getprop sys.boot_completed | tr -d '\r')" = 1; then
            adb -s "$L" root || return 1
            timeout 30 adb -s "$L" wait-for-device || return 1
            test "$(adb -s "$L" shell id -u | tr -d '\r')" = 0
            return
        fi
        sleep 5
    done
    return 1
}

efs --status > "$D/efs-before.jsonl" &&
    check_efs "$D/efs-before.jsonl" 00 00 00 02
adb -s "$L" shell getprop persist.dbg.ims_volte_enable
adb -s "$L" shell dumpsys isub > "$D/subscriptions-private.txt"
```

Z `dumpsys isub` i ekranu SIM wybrać numeryczny identyfikator aktywnej subskrypcji slotu 0. To jest `subId`, który nie musi być równy numerowi slotu. Wpisać go przed pomiarem:

```bash
read -r -p 'Aktywny subId slotu 0: ' SUB
[[ "$SUB" =~ ^[0-9]+$ ]]

ims_sample() {
    local stage=$1
    adb -s "$L" shell 'env LD_LIBRARY_PATH=/vendor/lib64 timeout 20 /data/local/tmp/talkman-qmi-ims-list' \
        > "$D/$stage-qmi.txt" 2>&1 || return 1
    adb -s "$L" shell dumpsys telephony_ims > "$D/$stage-telephony_ims.txt" 2>&1
    adb -s "$L" shell dumpsys phone > "$D/$stage-phone.txt" || return 1
    adb -s "$L" shell dumpsys telephony.registry > "$D/$stage-registry.txt" || return 1
    adb -s "$L" shell service call phone 147 i32 "$SUB" > "$D/$stage-ims-tech.txt" || return 1
    adb -s "$L" shell service call phone 144 i32 "$SUB" > "$D/$stage-ims-registered.txt" || return 1
    adb -s "$L" shell service call phone 217 i32 "$SUB" i32 1 i32 0 > "$D/$stage-mmtel-voice-lte.txt" || return 1
    adb -s "$L" logcat -b radio -d -v threadtime > "$D/$stage-radio-private.txt" || return 1
    rg -n 'getImsRegistrationTechnology|IMSA|IMSS|MMTEL|onRegistered' \
        "$D/$stage-radio-private.txt" > "$D/$stage-ims-markers-private.txt" || :
}

ims_sample before
```

Binder 147 wywołuje `getImsRegTechnologyForMmTel(subId)`, który trafia do `Phone.getImsRegistrationTech()`. W odpowiedzi Parcel oczekiwać najpierw `00000000` (brak wyjątku), potem `ffffffff` dla NONE lub `00000000` dla LTE. Dla 144 i 217 drugie słowo `00000001` oznacza odpowiednio zarejestrowany IMS i dostępną usługę głosu MMTEL na LTE. Kod `217` przyjmuje `subId, capability=1, regTech=0`. Sprawdzić zgodność wyniku z `getImsRegistrationTechnology =…` w logu. Gdy ROM nie rejestruje usługi `telephony_ims`, zachować jej odpowiedź i oprzeć ocenę na Binderze, `dumpsys phone` i logu radia.

### 2. Pierwsze trzy bajty, weryfikacja i restart

Wykonać każdy blok po powodzeniu poprzedniego. Komendy zapisu pozostawić do zakończenia bez zewnętrznego `timeout` i bez wyłączania telefonu.

```bash
mutate --apply > "$D/apply-3.jsonl" &&
    efs --status > "$D/efs-after-3.jsonl" &&
    check_efs "$D/efs-after-3.jsonl" 01 03 01 02 &&
    boot_lumia
```

Odblokować Lumię, poczekać do 180 s na SIM READY i LTE. Sprawdzić ponownie `subId` po restarcie. Następnie:

```bash
efs --status > "$D/efs-boot-3.jsonl" &&
    check_efs "$D/efs-boot-3.jsonl" 01 03 01 02 &&
    ims_sample stage3-first &&
    sleep 15 &&
    ims_sample stage3-second
```

Jeśli rejestracja jeszcze trwa, powtórzyć `ims_sample stage3-180s` po upływie 180 s od pojawienia się LTE. Wynik odkrywania usług uznać za rozstrzygający, gdy NAS i WDS mają poprawną odpowiedź i widoczne instancje. Szukać IMSA i IMSS na instancji 128 (`lookup_128_rc=0`). Jeżeli którakolwiek usługa już się pojawiła, zapisać osobno stan drugiej i zakończyć eskalację opmode. Jeżeli po restarcie zmieniły się bajty, zakończyć próbę i odnotować, które wróciły do OLD. Błąd sondy, brak SIM/LTE lub problemy z głosem/SMS są podstawą do przejścia do przywracania.

### 3. Opcjonalny opmode

Wykonać tylko wtedy, gdy oba pomiary z działającymi NAS/WDS pokazują nadal po 0 instancji IMSA i IMSS, a bajty po restarcie odpowiadają etapowi 1. Ścisłe porównanie OLD wymaga najpierw odtworzenia trzech bajtów, bez restartu pomiędzy odtworzeniem a zapisem czterech.

```bash
mutate --restore > "$D/between-stages-restore.jsonl" &&
    efs --status > "$D/efs-between-stages.jsonl" &&
    check_efs "$D/efs-between-stages.jsonl" 00 00 00 02 &&
    mutate --apply --with-opmode > "$D/apply-4.jsonl" &&
    efs --status > "$D/efs-after-4.jsonl" &&
    check_efs "$D/efs-after-4.jsonl" 01 03 01 05 &&
    boot_lumia
```

Po SIM READY i LTE powtórzyć pomiar z właściwym `subId`:

```bash
efs --status > "$D/efs-boot-4.jsonl" &&
    check_efs "$D/efs-boot-4.jsonl" 01 03 01 05 &&
    ims_sample stage4-first &&
    sleep 15 &&
    ims_sample stage4-second
```

Po 180 s od LTE wykonać `ims_sample stage4-180s`, jeśli rejestracja lub odkrywanie usług pozostają nierozstrzygnięte. Zapisać osobno pojawienie się usług, rejestrację IMS, technologię i dostępność MMTEL voice. Połączenia zweryfikować z Infinixem.

### 4. Rozmowy i SMS

Przebieg wykonać w stanie bazowym, po każdym poprawnie zweryfikowanym restarcie i po przywróceniu. Wprowadzić numery prywatnie, wywołać dialer i nacisnąć przycisk połączenia w UI:

```bash
read -rs -p 'Numer Infinixa: ' NUMER_INFINIX; printf '\n'
read -rs -p 'Numer Lumii: ' NUMER_LUMII; printf '\n'
# MO
adb -s "$L" shell am start -a android.intent.action.DIAL -d "tel:$NUMER_INFINIX"
# MT, po zakończeniu MO
adb -s "$I" shell am start -a android.intent.action.DIAL -d "tel:$NUMER_LUMII"
```

| Przypadek | Wykonanie i kryterium |
|---|---|
| MO i MT | W każdym kierunku odebrać w 10 s, podczas rozmowy zebrać `ims_sample NAZWA-mo-active` lub `ims_sample NAZWA-mt-active` i rozłączyć z telefonu inicjującego po pomiarze i upływie co najmniej 20 s. Potwierdzić stan ACTIVE i powrót do IDLE po obu stronach w 10 s. Osobno powtórzyć odrzucenie w obu kierunkach i rozłączenie z drugiej strony. |
| VoLTE | Do uznania wyniku wymagać połączenia na torze IMS (aktywna rozmowa w `ImsPhoneCallTracker` lub stan połączenia IMS w logach), telefonu na LTE podczas rozmowy i potwierdzenia rejestracji/dostępności głosu. Dla CSFB zanotować zmianę RAT i czas powrotu do LTE. |
| Głos i DTMF | W czasie odebranej rozmowy sprawdzić głos w obie strony i sekwencje `123#` z Lumii oraz `456*` z Infinixa. Potwierdzenie wymaga odsłuchu lub logu odbiornika dekodującego tony. Bez świadectwa wpisać „niezweryfikowane”. |
| SMS i dane | W aplikacji Wiadomości wysłać zwykłe SMS `EFS NAZWA MO 01` i `EFS NAZWA MT 01`. Sprawdzić zgodność treści i doręczenie poniżej 60 s w obu kierunkach. Przy braku jednoznacznego logu zapisać transport SMS jako nieustalony. Na Lumii sprawdzić dane LTE z wyłączonym Wi-Fi oraz istniejące wskaźniki IPv6 i CLAT. |
| Połączenie oczekujące | Dwa telefony wystarczają do MO/MT. Dla rzeczywistego drugiego połączenia do zajętej Lumii potrzebny jest trzeci niezależny numer. Zapisać „niezweryfikowane”, jeśli jest niedostępny. |

### 5. Przywracanie

Po próbie przywrócić stan bazowy. Użyć `--with-opmode` w poleceniu poniżej tylko wtedy, gdy etap 2 rozpoczął próbę zapisu czwartego pliku albo odczyt zwraca dla niego `05` z tej próby:

```bash
restore_flags=()
# Po próbie etapu 2 dotyczącej opmode: restore_flags=(--with-opmode)
efs --status > "$D/efs-before-restore.jsonl" &&
    mutate --restore "${restore_flags[@]}" > "$D/restore.jsonl" &&
    efs --status > "$D/efs-after-restore.jsonl" &&
    check_efs "$D/efs-after-restore.jsonl" 00 00 00 02 &&
    boot_lumia
```

Przy każdym błędzie `apply` albo `restore` zebrać `--status` jeszcze przed restartem, zapisać kod wyjścia i porównać cztery wiersze z wartościami bazowymi. Przy kodzie 3, braku pliku, pustym pliku, innym bajcie lub niestabilnym modemie wstrzymać dalsze próby. Przed awaryjnym przywracaniem całych obrazów uzyskać odrębną zgodę właściciela i uzgodnić tryb recovery, tożsamość urządzenia, mapę partycji i 4/4 sumy. [Plan awaryjny tel1](../../tel1-20261206/volte/MODEM-PLAN.md).

Po udanym restarcie, odblokowaniu i ponownym zalogowaniu SIM:

```bash
efs --status > "$D/efs-boot-restored.jsonl" &&
    check_efs "$D/efs-boot-restored.jsonl" 00 00 00 02 &&
    ims_sample restored
```

Powtórzyć MO/MT, SMS i dane. Odtworzyć początkowe ustawienia Wi-Fi, preferowanego RAT, danych i VoLTE w UI. W podsumowaniu podać wyniki z każdej fazy, stan końcowy bajtów i wynik kontroli po restarcie. Zostawić prywatne logi u właściciela.
