# Lumia 950 — druga ścieżka zapisu czterech plików IMS

[Binarka ARM64](tests/talkman-efs-ims-set-v2) · [Łata dla v22](patches/0001-talkman-efs-ims-set-callback.patch) · [Testy offline](tests/compile-offline.log) · [Próba łaty](tests/patch-dry-run.log)

## Przyczyna awarii v1

**Potwierdzone z telefonu.** Na v23 DCI zwróciło `1001` przy sprawdzeniu obsługi i rejestracji. Trzy odczyty przed zapisem dały po jednym bajcie `00`, typ `160000`. Pierwszy PUT (38) skończył się `no_matching_reply` z kodem `0`. Z kodu klienta v1 wynika, że callback się zakończył, a odpowiedź była pusta, krótsza od 4 B albo miała inny nagłówek niż komenda. Readback IMS_enable dał `00`, `rollback_check` potwierdził `00`, a próba zakończyła się przed kolejną pozycją. [Kod v1](../efswrite/src/talkman-efs-ims-set.c).

**Potwierdzone offline.** Filtr `diag_dci_filter_commands` nie wymienia kombinacji EFS2 PUT `0x4b / 0x13 / 0x26`. `diag_process_dci_pkt_rsp` dobiera rejestrację komendy, a `diag_send_dci_pkt` pakuje żądanie z tagiem na kanał DCI. W modemie handler PUT ma oddzielne gałęzie walidacji ramki, stanu DIAG i uprawnień ścieżki z klasą `8`. Może zwrócić ramkę błędu o innym nagłówku niż EFS2. [Sterownik DCI](../../android-19/kernel/mmo/msm8994/drivers/char/diag/diag_dci.c), [handler i gałęzie błędu](tests/put-guard.txt).

**Nierozstrzygnięte.** Log v1 nie zawiera kodu odebranej ramki. Przyczyna odrzucenia odpowiedzi może leżeć w stanie DIAG, kontroli ścieżki albo formacie odpowiedzi DCI. Lokalny callback używa zwykłego toru, zachowuje kontrole firmware i rozpoznaje skorelowane odpowiedzi błędu `0x13`, `0x15`, `0x47`. Zapis wymaga potwierdzenia na egzemplarzu właściciela. Blokada VoLTE ma oddzielny dowód: sonda v23 pokazała zero instancji IMSA/IMSS przy działających NAS, WDS i PDC, a qcril zgłaszał `-3`. Wpływ zatwierdzonych bajtów na publikację usług po restarcie pozostaje hipotezą. [Raport v23](../../rom-current-20261124/ROM-12L-v23/README.md).

## Porównanie transportów

| Kandydat | Dowód i decyzja |
|---|---|
| **Wybrany: zwykły DIAG, callback lokalny** | W `libdiag.so` ARM64, `diag_register_callback @ 0xb158` zapisuje wskaźnik i kontekst, `diag_switch_logging @ 0xa89c` wykonuje ioctl 7 z adresem trybu, a `diag_callback_send_data @ 0xb32c` przy procesorze 0 dokłada typ `0x80` i wysyła nieopakowaną komendę do `/dev/diag` przez `diag_send_data @ 0x5f04`. Sterownik prowadzi `CALLBACK_DATA_TYPE → diag_process_apps_pkt → diag_send_data → smd_cmd` albo `smd_data` dla MPSS z tablicy rejestracji. Odpowiedź trafia do muxa pamięciowego, a `log_to_device @ 0x7d1c` przekazuje lokalny bufor HDLC do callbacku (`blr` przy `0x7e5c`). W `modem.b13` offset `0x679ec0` wskazuje PUT, handler `0xc0bdc200` w `modem.b10`. Operacja bierze ścieżkę NUL i bajt danych. Kod istniejącego `S_IFITM` rozpoznaje typ `0xe` przy `0xc0bd335c`. Potwierdza to kontrakt zapisu pliku item. Routing na egzemplarzu, warunki firmware oraz trwałość wymagają próby. [Blob](../../android-19/vendor/msft/talkman/proprietary/vendor/lib64/libdiag.so), [sterownik](../../android-19/kernel/mmo/msm8994/drivers/char/diag/diagchar_core.c), [routing](../../android-19/kernel/mmo/msm8994/drivers/char/diag/diagfwd.c), [EFS2](tests/efs-disassembly.txt). |
| Tryb memory-device do logowania | `diag_switch_logging` ustawia `mask_check=1` przy żądaniu trybu 2. `diagchar_write` dla `USER_SPACE_DATA_TYPE` sprawdza wtedy `mask_request_validate`. Tryb 6 korzysta z tego samego muxa po stronie odbioru i standardowego `CALLBACK_DATA_TYPE` po stronie nadawania. ABI w blobie potwierdza obsługę zwykłych komend przez callback. [Sterownik](../../android-19/kernel/mmo/msm8994/drivers/char/diag/diagchar_core.c). |
| QCRIL OEM hook | `qcrilhook_oem @ 0x5a0` w małym blobie zachowuje argumenty na stosie i od razu wychodzi. Faktyczny `qcril_other_request_oem_hook_nv_write @ 0x194214` w qcril pobiera liczbowy identyfikator i rozmiar, porównuje z tabelą 19 wpisów (`0x1944f8–0x19455c`), a jedna z gałęzi buduje strukturę NAS 3GPP2 (`0x194b04–0x194c20`). RIL-owy `qcril_qmi_nv_request_write_item @ 0x428ee0` też rozdziela numery do wyspecjalizowanych funkcji. Brak wejścia dla ścieżki EFS i potwierdzonego mapowania czterech plików na numery. [Hook OEM](../../android-19/vendor/msft/talkman/proprietary/vendor/lib64/libril-qcril-hook-oem.so), [qcril](../../android-19/vendor/msft/talkman/proprietary/vendor/lib64/libril-qc-qmi-1.so). |
| QMI NAS | `nas_get_service_object_internal_v01 @ 0x11860` potwierdza IDL `1/0x8b/6`. Nagłówek Qualcomm ma w `SET_SYSTEM_SELECTION_PREFERENCE (0x0033)` opcjonalne `voice_domain_pref`. Enum `3` oznacza preferencję PS z CS jako drugą opcją. Pole steruje preferencją NAS. Sam kontrakt API nie dowodzi zapisu jednego bajtu pod wskazaną ścieżką ani obsługi trzech pozostałych pozycji. [Nagłówek Qualcomm](../../../../archiwum/telefonia/sim-activation-20261101/reference/network_access_service_v01.h), [libqmiservices](../../android-19/vendor/msft/talkman/proprietary/vendor/lib64/libqmiservices.so). |
| QMI PDC / MFS | `pdc_get_service_object_internal_v01 @ 0x11ab8` potwierdza IDL `1/8/6`. Funkcje qcril `qcril_qmi_pdc_load_config_file @ 0x4e5590`, `…set_select_configuration @ 0x4e1764` i `…activate_configuration_hdlr @ 0x4e2200` operują na załadowaniu, wybraniu i aktywacji konfiguracji. MBN jest podpisany. Dla MFS nie znaleziono eksportu obiektu usługi w lokalnych `libqmi*.so` ani klienta w qcril. Sonda tel1 sprawdzała pięć wskazanych usług i nie obejmowała MFS. Dane nie wystarczają do udowodnienia obecności MFS ani mapy zapisu. [qcril](../../android-19/vendor/msft/talkman/proprietary/vendor/lib64/libril-qc-qmi-1.so), [plan MBN](../../android-19-port/volte/modem-ims-plan.md), [sonda QMI](../../tel1-20261206/volte/src/diagnostyka/talkman-qmi-ims-list.c). |
| QMI IMSS | Aplikacyjny obiekt IDL istnieje i qcril ma funkcje IMS Settings. Pomiar telefonu potwierdził brak instancji IMSS, więc setter jest niedostępny w obecnym stanie. Kod klienta nie mapuje ustawień na wszystkie cztery wskazane pliki. [Raport tel1](../../tel1-20261206/volte/README.md). |

Archiwalny checkpoint 18.1 z 2.11 uruchamia `/vendor/bin/hw/rild` z `libaudioclient_shim.so`. Porównanie `cmp` wykazało identyczny blob qcril ARM64. W 12L v23 nadal startuje legacy rild. Integracja v23 poprawia obsługę nowszych żądań w RILJ i ścieżkę Audio HAL. Transport v2 działa poniżej HAL radia. [Checkpoint 18.1](../../../../archiwum/telefonia/wyniki/telephony-sms-mms-checkpoint-20261102/phone/rild.legacy.rc), [RC 12L](../../android-19/device/msft/talkman/rootdir/etc/rild.legacy.rc), [raport telefonii](../../android-19-port/telephony-20261206/RAPORT.md).

## Zakres i ryzyka

| Kolejność | Ścieżka | OLD | NEW | Wybór |
|---:|---|---|---|---|
| 1 | `/nv/item_files/ims/IMS_enable` | `00` | `01` | Etap podstawowy |
| 2 | `/nv/item_files/modem/mmode/voice_domain_pref` | `00` | `03` | Etap podstawowy |
| 3 | `/nv/item_files/modem/mmode/sms_domain_pref` | `00` | `01` | Etap podstawowy |
| 4 | `/nv/item_files/ims/ims_operation_mode` | `02` | `05` | Opcjonalnie `--with-opmode` |

- Łata wnosi samodzielny kod narzędzia do `telephony/efs-ims/`. Uruchomienie jest ręczne. Wartość domyślna bramki zapisu jest wyłączona. W sesji testowej użyć `debug.talkman.efs_ims_write=1` na czas zatwierdzonej operacji `--apply` albo `--restore`, z argumentem `--i-have-owner-approval 20261206-ims-minimal`.
- `--status` odczytuje dokładnie cztery pozycje. `--apply` wymaga OLD całego wybranego zbioru i świeżego odczytu przed każdą zmianą. Typ `160000` używa EFS2 PUT z flagami 0 i jednym bajtem. Zachowana ścieżka v1 dla zwykłego pliku `100000` to `OPEN(O_WRONLY|O_TRUNC, bez O_CREAT) → WRITE(1 B) → CLOSE`. Procedura na obecnej Lumii wymaga typu `160000` dla wszystkich pozycji. Potwierdzenie polega na osobnym odczycie typu, długości i treści.
- Przy częściowym błędzie `--apply` próbuje odtworzyć OLD w odwrotnej kolejności, wliczając ostatnią rozpoczętą pozycję. `--restore` akceptuje dla wybranego zbioru OLD lub NEW, zapisuje tylko OLD i pomija pliki już odtworzone. Zanik zasilania, SSR lub przejęcie muxa mogą uniemożliwić rollback. Firmware może przebudować metadane item. Wyścig ze zmianą lub usunięciem pliku po świeżym STAT nadal jest możliwy.
- Program przechodzi do callbacku przy `logging_mode: 1` i `usb_connected: 0` w debugfs. Wartość 1 jest spoczynkowym stanem muxa sterownika przy nieaktywnej funkcji USB DIAG. Program weryfikuje tryb pamięciowy 2 przed każdą komendą i powrót do 1 po `Diag_LSM_DeInit`. Kernel odtwarza spoczynkowy mux przy zamknięciu deskryptora. Ustawienia `sys.usb.config` nie są częścią tego obiegu. Odłączyć inne sesje DIAG i operacje na profilu/SIM. Blokada plikowa serializuje instancje v1/v2. Inne procesy mogą zmienić globalny mux mimo tej blokady.
- Odbiór sprawdza CRC HDLC, nagłówek i dla PUT 16-bitową sekwencję odsyłaną przez modem. Po utracie odpowiedzi dla pozostałych operacji program blokuje ponowne użycie tej samej komendy w sesji. Chroni to przed spóźnioną odpowiedzią kosztem możliwości rollbacku, gdy odczyt przestaje być wiarygodny. `diag_rejected` raportuje kod DIAG dziesiętnie, np. 19 dla `0x13`, 21 dla `0x15` i 71 dla `0x47`. `efs_errno` raportuje błąd z odpowiedzi EFS2. Po błędzie skutek operacji ustala readback.
- JSONL trafia na stdout, komunikaty dostawcy na stderr. Kod 0 oznacza powodzenie, 1 błąd operacji lub sprzątania DIAG, 2 odrzucone wywołanie/przygotowanie, a 3 niepotwierdzony rollback. Po `diag_cleanup_unverified` sprawdzić stan muxa i EFS przed kolejną sesją.
- Zgoda dotyczy egzemplarza RM-1104 objętego kopią i uzgodnionych bajtów. Na RM-1105 i RM-1118 zaczynać od odczytu. Program nie przyjmuje identyfikatorów NV, nie wybiera slotu i nie podmienia modelu. Wpływ globalnych ścieżek MPSS na subskrypcje DSDS nie został zmierzony. Ryzyko dla rozmów, SMS i rejestracji w sieci uzasadnia wykonanie próby obok sprawnego Infinixa.

## Pochodzenie i weryfikacja offline

| Materiał | Użycie |
|---|---|
| [EFS v1](../efswrite/src/) i [czytnik tel2](../../tel2-20261206/modem/src/), Apache-2.0 | Allowlista, odczyt EFS2, transakcja, dziennik i testy bazowe. |
| [Jądro msm8994](../../android-19/kernel/mmo/msm8994/drivers/char/diag/), Qualcomm `libdiag.so` ARM64, Build ID `da07c02b3cc3b1719ab35140868a3f44` | ABI callback, mux i HDLC. Zainstalowana kopia biblioteki w lokalnym `out/` jest identyczna z blobem. Gotowa konfiguracja jądra ma `CONFIG_DIAG_OVER_USB=y` i `CONFIG_DEBUG_FS=y`. |
| [Firmware Lumii](../../local-resources/extracted/modem-firmware/image/), [plan 25.11](../../android-19-port/volte/modem-ims-plan.md), [plan tel1](../../tel1-20261206/volte/MODEM-PLAN.md) | Handler PUT, ramki i wartości kandydujące z OEM. |
| P1sec/QCSuper, archiwalna rewizja `65e14771804cec8fe70ffb55552da9d85721f0eb`, GPL-3.0 | Referencja dokumentacji DIAG i EFS2 odziedziczona po v1. Implementacja callbacku w C pochodzi z analizy lokalnego sterownika i ABI bloba. |

Zweryfikowałem offline SHA-256 czterech obrazów z `SHA256SUMS` i z zapisanym odczytem telefonu. Wynik 4/4. Prywatne obrazy nie wchodzą do artefaktów v2.

```bash
bash tel3-20261206/efswrite2/tests/compile-offline.sh
patch -p1 --dry-run --fuzz=0 < tel3-20261206/efswrite2/patches/0001-talkman-efs-ims-set-callback.patch
```

Emulator uruchamia kod produkcyjny z podłożonym ABI `libdiag.so`. Sprawdza sukces dla typu item, odmowę pierwszego PUT i zatrzymanie bez zmiany, częściowy błąd z rollbackiem, spóźnioną odpowiedź PUT podczas rollbacku, pomijanie niepasujących nagłówków i uszkodzonego CRC, odpowiedź błędu firmware, bramki, stan muxa, błędy zwykłego pliku oraz blokadę drugiej instancji. Test buildera sprawdza allowlistę osobno. Kompilacja daje PIE AArch64 z `/system/bin/linker64`, `libdiag.so`, `libcrypto.so` i `libc.so`. Próba łaty na bieżącym drzewie v22 zakończyła się kodem 0. [Kompilacja i testy](tests/compile-offline.log), [patch](tests/patch-dry-run.log).

## Procedura Claude na v23

### 1. Stan bazowy i kopia

Użyć niezależnej sesji Bash na hoście w `work`. Prywatne logi trzymać lokalnie z `umask 077`. Przed pokazaniem zrzutów zamaskować identyfikatory urządzenia i SIM, numery, IMSI/ICCID, IMPI/IMPU oraz adresy. Odczyt kontrolny `efs-before.jsonl` zachowuje dokładne bajty i typy przed zapisem. Pokazać właścicielowi tabelę, odczyt, wynik kontroli kopii 4/4 i polecenie rollbacku. Użyć zgody z 6.12 wyłącznie dla tego egzemplarza i tego zakresu. Przy zmianie egzemplarza lub niezgodności kopii zatrzymać próbę.

```bash
W=tel3-20261206/efswrite2
V1=tel3-20261206/efswrite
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
read -rs -p 'Serial ADB Lumii objętej kopią: ' L; printf '\n'
read -rs -p 'Serial ADB Infinixa: ' I; printf '\n'
test -n "$L" && test -n "$I" && test "$L" != "$I"
adb -s "$L" root
timeout 30 adb -s "$L" wait-for-device
test "$(adb -s "$L" shell id -u | tr -d '\r')" = 0
test "$(adb -s "$L" shell getprop ro.product.device | tr -d '\r')" = talkman
adb -s "$L" shell getprop ro.build.fingerprint > "$D/fingerprint.txt"
adb -s "$I" shell getprop ro.product.model
adb -s "$L" push "$V1/tests/talkman-efs-ims-set" /data/local/tmp/talkman-efs-dci-status
adb -s "$L" push "$W/tests/talkman-efs-ims-set-v2" /data/local/tmp/talkman-efs-ims-set-v2
adb -s "$L" push tel1-20261206/volte/tests/talkman-qmi-ims-list /data/local/tmp/talkman-qmi-ims-list
host_sha=$(sha256sum "$W/tests/talkman-efs-ims-set-v2") &&
    phone_sha=$(adb -s "$L" shell sha256sum /data/local/tmp/talkman-efs-ims-set-v2) &&
    test "${host_sha%% *}" = "${phone_sha%% *}"
adb -s "$L" shell chmod 0700 /data/local/tmp/talkman-efs-ims-set-v2 \
    /data/local/tmp/talkman-efs-dci-status /data/local/tmp/talkman-qmi-ims-list
adb -s "$L" shell getprop sys.usb.config > "$D/usb-config-before.txt"
adb -s "$L" shell 'sed -n "/^logging_mode:/p; /^usb_connected:/p" /sys/kernel/debug/diag/status'
adb -s "$L" shell cat /sys/kernel/debug/diag/table > "$D/diag-table-private.txt"
```

Każde polecenie przygotowania musi się powieść. Sprawdzić stan `logging_mode: 1` i `usb_connected: 0`. W tabeli DIAG zakresy dla `0x02, 0x03, 0x04, 0x0f, 0x26` muszą kierować do `client: 0, process_id: -1`. Rozpatrzyć wpisy `cmd_code: 4b` lub `ff` z `subsys_id: 13` oraz ewentualny ogólny wpis `ff/ff` obejmujący komendę `4b`. Jeżeli routing jest niejednoznaczny, zachować tabelę i zatrzymać próbę. Sprawdzić zgodność wariantu, ROM-u v23 i prywatnego potwierdzenia kopii względem telefonu. Zachować początkowe ustawienia Wi-Fi, danych, VoLTE i preferowanego RAT. Na czas pomiarów wyłączyć Wi-Fi, pozostawić dane komórkowe, włączyć VoLTE w UI, jeśli opcja jest dostępna, i pozostawić tryb umożliwiający LTE oraz awaryjny powrót do CS. Jeżeli startowe `persist.dbg.ims_volte_enable` jest inne niż `1`, ustalić przyczynę przed próbą.

```bash
approve=20261206-ims-minimal
efs() {
    adb -s "$L" shell env LD_LIBRARY_PATH=/vendor/lib64 \
        /data/local/tmp/talkman-efs-ims-set-v2 "$@" 2>> "$D/libdiag-private.log"
}
efs_dci_status() {
    adb -s "$L" shell env LD_LIBRARY_PATH=/vendor/lib64 \
        /data/local/tmp/talkman-efs-dci-status --status 2>> "$D/libdiag-private.log"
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
    assert row["path"] == path and row["type"] == types[path] and row["type"] == "160000"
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

adb -s "$L" shell setprop debug.talkman.efs_ims_write 0 &&
    efs_dci_status > "$D/efs-dci-before.jsonl" &&
    efs --status > "$D/efs-before.jsonl" &&
    check_efs "$D/efs-before.jsonl" 00 00 00 02 &&
    check_efs "$D/efs-dci-before.jsonl" 00 00 00 02
adb -s "$L" shell getprop persist.dbg.ims_volte_enable
adb -s "$L" shell dumpsys isub > "$D/subscriptions-private.txt"
```

Przerwać, jeśli którykolwiek odczyt lub porównanie zawiedzie. Pokazać właścicielowi potwierdzone OLD i zakres NEW wraz z rollbackiem przed użyciem zgody na tym egzemplarzu. Z `dumpsys isub` i ekranu SIM wybrać numeryczny identyfikator aktywnej subskrypcji slotu 0. To jest `subId`, który nie musi być równy numerowi slotu. Wpisać go przed pomiarem:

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
    adb -s "$L" shell dumpsys connectivity > "$D/$stage-connectivity-private.txt" || return 1
    adb -s "$L" shell ip -6 addr show scope global > "$D/$stage-ipv6-private.txt" || return 1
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
    efs_dci_status > "$D/efs-dci-after-3.jsonl" &&
    check_efs "$D/efs-dci-after-3.jsonl" 01 03 01 02 &&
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

Jeśli rejestracja jeszcze trwa, powtórzyć `ims_sample stage3-180s` po upływie 180 s od pojawienia się LTE. Wynik odkrywania usług uznać za rozstrzygający, gdy NAS i WDS mają poprawną odpowiedź i widoczne instancje. Szukać IMSA i IMSS na instancji 128 (`lookup_128_rc=0`). Jeżeli którakolwiek usługa już się pojawiła, zapisać osobno stan drugiej i zakończyć eskalację opmode. Jeżeli po restarcie zmieniły się bajty, zakończyć próbę i odnotować, które wróciły do OLD. Błąd sondy, brak SIM/LTE lub problemy z głosem/SMS są podstawą do przejścia do przywracania. Przy `diag_rejected` albo `efs_errno` w operacji zapisu zakończyć eskalację. Zastosować część o odczycie po błędzie. Nie ponawiać próby zapisu po odmowie.

### 3. Opcjonalny opmode

Wykonać tylko wtedy, gdy oba pomiary z działającymi NAS/WDS pokazują nadal po 0 instancji IMSA i IMSS, a bajty po restarcie odpowiadają etapowi 1. Ścisłe porównanie OLD wymaga najpierw odtworzenia trzech bajtów, bez restartu pomiędzy odtworzeniem a zapisem czterech.

```bash
mutate --restore > "$D/between-stages-restore.jsonl" &&
    efs --status > "$D/efs-between-stages.jsonl" &&
    check_efs "$D/efs-between-stages.jsonl" 00 00 00 02 &&
    mutate --apply --with-opmode > "$D/apply-4.jsonl" &&
    efs --status > "$D/efs-after-4.jsonl" &&
    check_efs "$D/efs-after-4.jsonl" 01 03 01 05 &&
    efs_dci_status > "$D/efs-dci-after-4.jsonl" &&
    check_efs "$D/efs-dci-after-4.jsonl" 01 03 01 05 &&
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

Po próbie przywrócić stan bazowy. Jeżeli `apply` zgłosił błąd, pobrać osobno `efs --status > "$D/efs-after-error.jsonl"` i `efs_dci_status > "$D/efs-dci-after-error.jsonl"`. Jeżeli oba odczyty potwierdzają komplet OLD, wystarczy udokumentować skuteczny rollback bez kolejnego zapisu. Gdy callback jest niedostępny, zachować odczyt DCI z `efs_dci_status > "$D/efs-dci-after-error.jsonl"` i wstrzymać dalsze zapisy. Użyć `--with-opmode` w poleceniu poniżej tylko wtedy, gdy etap 2 rozpoczął próbę zapisu czwartego pliku albo odczyt zwraca dla niego `05` z tej próby:

```bash
restore_flags=()
# Po próbie etapu 2 dotyczącej opmode: restore_flags=(--with-opmode)
efs --status > "$D/efs-before-restore.jsonl" &&
    mutate --restore "${restore_flags[@]}" > "$D/restore.jsonl" &&
    efs --status > "$D/efs-after-restore.jsonl" &&
    check_efs "$D/efs-after-restore.jsonl" 00 00 00 02 &&
    efs_dci_status > "$D/efs-dci-after-restore.jsonl" &&
    check_efs "$D/efs-dci-after-restore.jsonl" 00 00 00 02 &&
    boot_lumia
```

Przy każdym błędzie `apply` albo `restore` zebrać `--status` jeszcze przed restartem, zapisać kod wyjścia i porównać cztery wiersze z wartościami bazowymi. Przy kodzie 3, braku pliku, pustym pliku, innym bajcie lub niestabilnym modemie wstrzymać dalsze próby. Przed awaryjnym przywracaniem całych obrazów uzyskać odrębną zgodę właściciela i uzgodnić tryb recovery, tożsamość urządzenia, mapę partycji i 4/4 sumy. [Plan awaryjny tel1](../../tel1-20261206/volte/MODEM-PLAN.md).

Po udanym restarcie, odblokowaniu i ponownym zalogowaniu SIM:

```bash
efs --status > "$D/efs-boot-restored.jsonl" &&
    check_efs "$D/efs-boot-restored.jsonl" 00 00 00 02 &&
    ims_sample restored
```

Powtórzyć MO/MT, SMS i dane. Porównać konfigurację USB i sprawdzić wyłączoną bramkę zapisu.

```bash
adb -s "$L" shell getprop sys.usb.config > "$D/usb-config-after.txt"
cmp "$D/usb-config-before.txt" "$D/usb-config-after.txt"
test "$(adb -s "$L" shell getprop debug.talkman.efs_ims_write | tr -d '\r')" != 1
```

Odtworzyć początkowe ustawienia Wi-Fi, preferowanego RAT, danych i VoLTE w UI. W podsumowaniu podać wyniki z każdej fazy, stan końcowy bajtów i wynik kontroli po restarcie. Zostawić prywatne logi u właściciela.
