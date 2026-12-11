# Próba Clauda · Lumia 950 i Infinix

Po integracji użyć obrazu z poprawkami IMS i `rilcalls`. Dane testowe z v22 są punktem odniesienia. Używać numerów obu telefonów znanych właścicielowi. Przed udostępnieniem logów zasłonić numery, IMSI/ICCID, IMPI/IMPU, adresy i identyfikatory konta. Zachować dotychczasowe logi i dane.

## 1. Stan początkowy

W Bash na hoście sprawdzić identyfikatory urządzeń przed dalszymi poleceniami:

```sh
L=<SERIAL>
I=<SERIAL>
D=./ims-test-lumia
mkdir -p "$D"
adb devices -l
adb -s "$L" shell getprop ro.product.device
adb -s "$L" shell getprop ro.build.fingerprint
adb -s "$I" shell getprop ro.product.model

snapshot() {
    local stage=$1
    adb -s "$L" shell '
        for p in persist.dbg.ims_volte_enable persist.dbg.volte_avail_ovr \
          persist.dbg.vt_avail_ovr persist.dbg.wfc_avail_ovr gsm.sim.state \
          gsm.sim.operator.numeric gsm.operator.numeric gsm.network.type \
          init.svc.vendor.ril-daemon init.svc.qmuxd init.svc.imsqmidaemon \
          init.svc.imsdatadaemon sys.ims.QMI_DAEMON_STATUS; do
            printf "%s=%s\n" "$p" "$(getprop "$p")"
        done
        getenforce
        settings get global airplane_mode_on
        cmd wifi status
        pm path org.codeaurora.ims
        pm path org.lineageos.talkman.ims
        service check ims
        cmd phone ims get-ims-service -s 0 -d
        ls -lZ /dev/socket/qmux_radio/rild_ims0
    ' > "$D/$stage-state.txt"
    adb -s "$L" shell dumpsys carrier_config > "$D/$stage-carrier.txt"
    adb -s "$L" shell dumpsys telephony.registry > "$D/$stage-registry.txt"
    adb -s "$L" shell dumpsys phone > "$D/$stage-phone.txt"
    adb -s "$L" shell dumpsys telecom > "$D/$stage-telecom.txt"
    adb -s "$L" shell dumpsys connectivity > "$D/$stage-connectivity.txt"
    adb -s "$L" logcat -b all -d -v threadtime > "$D/$stage-logcat.txt"
}
snapshot baseline
```

Zanotować stan przełącznika VoLTE, preferowany typ sieci i Wi-Fi na Lumii. Wyłączyć Wi-Fi na czas prób LTE, zachować dane komórkowe i automatyczny tryb z LTE i CS. Tryb LTE-only uniemożliwiłby kontrolę CSFB. Infinix pozostaje bez zmian. Z `dumpsys phone` wybrać aktywny `subId` dla slotu 0:

```sh
# SUB ma być numerem subId z poprzedniego odczytu.
adb -s "$L" shell "su 0 content query \
  --uri content://telephony/carriers/sim_apn_list/filtered/subId/$SUB \
  --projection numeric:carrier_id:apn:type:protocol:roaming_protocol \
  --where \"type='ims'\"" > "$D/apn-ims.txt"
```

Jeżeli URI jest niedostępne, zapisać odmowę. Pomocniczo sprawdzić listę APN IMS w `dumpsys phone` i wpis XML. Nie resetować ustawień APN.

Sonda offline arm64 tylko odkrywa usługi QMI. Uruchomić po zalogowaniu SIM. Kopia trafia do katalogu tymczasowego Androida. Polecenia nie wysyłają konfiguracji do usług modemu:

```sh
adb -s "$L" push tel1-20261206/volte/tests/talkman-qmi-ims-list \
  /data/local/tmp/talkman-qmi-ims-list
adb -s "$L" shell chmod 0700 /data/local/tmp/talkman-qmi-ims-list
adb -s "$L" shell 'su 0 env LD_LIBRARY_PATH=/vendor/lib64 \
  timeout 20 /data/local/tmp/talkman-qmi-ims-list' > "$D/qmi-services-1.txt" 2>&1
sleep 15
adb -s "$L" shell 'su 0 env LD_LIBRARY_PATH=/vendor/lib64 \
  timeout 20 /data/local/tmp/talkman-qmi-ims-list' > "$D/qmi-services-2.txt" 2>&1
adb -s "$L" shell rm /data/local/tmp/talkman-qmi-ims-list
```

Jeśli linker, SELinux lub QMUX nie dopuszcza sondy, zapisać błąd i wynik kontroli NAS/WDS. To awaria pomiaru. Nie zmieniać enforcing, uprawnień urządzeń ani konfiguracji USB.

## 2. Próba A/B

```sh
ims_mode() {
    local value=$1
    adb -s "$L" shell su 0 setprop persist.dbg.ims_volte_enable "$value" || return 1
    test "$(adb -s "$L" shell getprop persist.dbg.ims_volte_enable | tr -d '\r')" = "$value" || return 1
    adb -s "$L" reboot || return 1
    timeout 180 adb -s "$L" wait-for-device || return 1
    for attempt in $(seq 1 36); do
        if test "$(adb -s "$L" shell getprop sys.boot_completed | tr -d '\r')" = 1; then
            test "$(adb -s "$L" shell getprop persist.dbg.ims_volte_enable | tr -d '\r')" = "$value"
            return
        fi
        sleep 5
    done
    return 1
}
```

1. **A, mostek wyłączony.** Zapisać pierwotną wartość. Wykonać `ims_mode 0`, odblokować i poczekać na SIM READY i LTE do 180 s. Wykonać `snapshot off`. Marker to `Legacy MMTEL enabled=false slot=0`, brak otwarcia sesji przez mostek i brak zarejestrowanego IMS w frameworku. Vendorowy APK może nadal wystartować. Wykonać A1–A3 z tabeli.
2. **B, mostek włączony.** Wykonać `ims_mode 1`. Jeśli zapis Androida jest odrzucony, zapisać blokadę i użyć obrazu testowego z żądaną właściwością. Włączyć VoLTE w UI Lumii, o ile dostępne. W czasie oczekiwania na SIM READY i LTE wykonać `snapshot on-boot`. Po 120 s od aktywacji LTE wykonać `snapshot on`.
3. Odczytać kolejno `Legacy MMTEL enabled=true slot=0`, `Connected to ims`, `Opened legacy session` oraz połączenie z `rild_ims0`. Sprawdzić AVC. Następnie szukać inicjalizacji IMSA/IMSS, stanu PDN IMS i niepustej listy P-CSCF, o ile są w logach. Jeśli widać SIP, rozróżnić wymianę uwierzytelniającą od końcowego odrzucenia. Zapisać kody odpowiedzi.
4. **PASS rejestracji** wymaga zarejestrowanego IMS na LTE i zdolności głosu. Szukać potwierdzonej rejestracji IMSA po zdarzeniu `UNSOL_RESPONSE_IMS_NETWORK_STATE_CHANGED`, callbacku `onRegistered`/logu `ImsPhoneCallTracker`, `getImsRegistrationTechnology =0` (LTE) oraz `Voice: true` dla MMTEL. Zdarzenie o zmianie sieci lub `READY` bez stanu rejestracji nie wystarcza. Przy `-1` i `svc 12 is not initialized` zapisać B1–B3 jako BLOCKED i zachować logi.
5. Przy osobnej próbie RM-1105 powtórzyć przypadek slotu 0. Przy RM-1118 najpierw potwierdzić realny stan HAL i dwa sloty. Włożyć SIM IMS kolejno do pierwszego i drugiego gniazda wyłącznie na urządzeniu do tego przeznaczonym. Dla drugiego oczekiwana jest niedostępna funkcja i brak przekierowanych poleceń do slotu 0.

## 3. Rozmowy, SMS oraz powrót do CS

Do otwarcia aplikacji telefonu użyć `adb -s "$L" shell am start -a android.intent.action.DIAL -d "tel:$NUMER_INFINIX"`, następnie w UI dotknąć Rozmowa. Dla drugiego kierunku podstawić `"$I"` i `"$NUMER_LUMII"`. Odbierać i kończyć z UI właściwego aparatu, ze wskazania bieżącego ekranu. Nie ponawiać połączenia, jeśli Telecom jest w `DISCONNECTING`.

| Krok | Wykonanie i kryterium |
|---|---|
| A1/A2. CSFB MO i MT | Z wartością 0 po restarcie i przy potwierdzonym braku rejestracji zadzwonić w obu kierunkach, odbierać w 10 s i utrzymać po 15 s. `snapshot cs-mo-active`, `snapshot cs-mt-active` i `snapshot cs-end`. PASS wymaga wskazań CS, przejścia z LTE na dostępny RAT CS, stanu ACTIVE po obu stronach, zwolnienia rozmowy i powrotu do LTE w ciągu 60 s w zasięgu. Brak RAT CS oznaczyć osobno. Po udanych B1/B2 powtórzyć ten test po przełączeniu na 0 i restarcie, aby sprawdzić powrót do CS po pracy IMS. |
| A3. SMS i dane | Wysłać zwykłe SMS `CS A3 MO 01` i `CS A3 MT 01`. Sprawdzić doręczenie bez żądania IMS SMS. Potwierdzić mobilne dane, IPv6 i działanie clat jak w próbie v22. Zebrać `snapshot cs-sms-data`. |
| B1. VoLTE MO | Lumia dzwoni na Infinix. Infinix odbiera w 10 s od dzwonienia. Utrzymać 20 s, w trakcie wykonać `snapshot volte-mo-active`, zakończyć z Lumii i wykonać `snapshot volte-mo-end`. PASS gdy aktywny jest tor IMS, np. sesja IMS dial/call-state na gnieździe IMS i aktywne połączenie w `ImsPhoneCallTracker`, radio Lumii pozostaje na LTE, obie strony przechodzą do idle w 10 s. Słyszalność i DTMF potwierdzić z człowiekiem lub zapisać jako niezweryfikowane. |
| B2. VoLTE MT | Infinix dzwoni na Lumię. Lumia ma dzwonić, odebrać w 10 s, utrzymać 20 s. `snapshot volte-mt-active` podczas rozmowy. Rozłączyć z Infinixa, potem `snapshot volte-mt-end`. PASS jak B1 z potwierdzeniem zdarzenia IMS połączenia przychodzącego i widocznego UI. |
| B3. SMS MO i MT | W Wiadomościach wysłać zwykły SMS `IMS B3 MO 01` z Lumii i `IMS B3 MT 01` z Infinixa. Potwierdzić treść i czas dostarczenia w obie strony do 60 s. Wykonać `snapshot volte-sms`. PASS transportu MO wymaga udanego `RIL_REQUEST_IMS_SEND_SMS` lub jednoznacznego `ImsSmsDispatcher` z potwierdzeniem, przy braku późniejszego fallbacku. Dla MT wymagać wskazania formatu/transportu IMS w WMS lub callbacku `onSmsReceived` z IMS. Samo `UNSOL_RESPONSE_NEW_SMS` z RIL nie identyfikuje transportu. Jeśli doręczono, ale brak dowodu, zapisać PASS dostarczenia / transport nieustalony. |

Na koniec przywrócić Wi-Fi, VoLTE, typ sieci i uprzednią właściwość. Jeśli obraz ma pozostać w konfiguracji testowej właściciela, właściwość ustawić na 1. Uruchomić ponownie Lumię i wykonać `snapshot restored`. W zestawieniu podać budowę ROM-u, wariant urządzenia, slot, PLMN, końcowy stan rejestracji, wynik obu torów połączeń, SMS w obu kierunkach i etap zatrzymania. Praca na modemie ogranicza się do odczytu z odrębnego planu.
