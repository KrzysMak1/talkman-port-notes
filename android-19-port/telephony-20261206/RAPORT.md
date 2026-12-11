# Telefonia na v22: testy z drugim telefonem (6.12.2026)

**Konfiguracja**
- Lumia 950 (`<SERIAL>`, v22, SIM Orange).
- Główny telefon właściciela Infinix X6731 (`<SERIAL>`, a SIM card) jako druga strona, na wyraźne polecenie właściciela.
- Numerów nie zapisano w raporcie; maskowano je w logach analizy.
- Logi Lumii są w tym katalogu: `call1-*`, `call2-*`, `call3-*`, `sms.logcat.txt`, `radio-data-test.txt`.

## Wyniki
| Test | Wynik | Szczegóły |
|---|---|---|
| SIM i rejestracja | ✅ | Orange, LTE, rozmowy i dane w usłudze, bez roamingu |
| Dane komórkowe | ✅ | Po wyłączeniu Wi-Fi połączenie LTE wstaje w około 4 s. Sieć tylko IPv6, IPv4 przez 464XLAT (clat, bez eBPF). Ping 8.8.8.8: 0% strat, średnio 34 ms; DNS działa. |
| SMS Lumia → Infinix | ✅ | Doręczony po około 4 s, treść poprawna |
| SMS Infinix → Lumia | ✅ | `UNSOL_RESPONSE_NEW_SMS`, dostarczony do Wiadomości, zapisany w bazie SMS (id 28) |
| **Rozmowa Lumia → Infinix** | ⚠️ częściowo | Modem zestawia rozmowę: Infinix dzwoni po 5 s, odbiera, rozmowa trwa (Infinix: 69 s). **Android Lumii nie dostaje od RIL odpowiedzi na `DIAL`**: telecom zostaje w stanie `DIALING`, a po rozłączeniu wisi w `DISCONNECTING` aż do restartu telefonu. |
| **Rozmowa Infinix → Lumia** | ❌ | Modem widzi połączenie przychodzące (`call state SETUP, IsMT=2`, przejście LTE → 2G/3G), ale RIL **nie wysyła** do Androida `UNSOL_RESPONSE_CALL_STATE_CHANGED` ani `CALL_RING`. Lumia nie dzwoni, a dzwoniący trafia na pocztę głosową (SMS „Nowa wiadomość głosowa (3s) z 11:34”). |
| Rozmowa bez klienta IMS (`org.lineageos.talkman.ims` wyłączony na czas próby) | ❌ to samo | Mostek IMS nie jest przyczyną. Został ponownie włączony. |
| Dźwięk w rozmowie | nie da się ocenić | Bez człowieka nie da się sprawdzić słyszalności. Lumia ustawiła aktywny tor `earpiece`. |
| VoLTE / IMS | ❌ niezarejestrowane | `getImsRegistrationTechnology=-1`. `persist.dbg.ims_volte_enable=0`. Konfiguracja operatora Orange ma `carrier_volte_available_bool=true`. Rozmowy idą przez CSFB (2G/3G). |

## Diagnoza rozmów
- qcril (stary RIL Qualcomm uruchamiany jako `rild legacy`) **odbiera i obsługuje** wskazania modemu o rozmowie (`qcril_qmi_voice_all_call_status_ind_hdlr`).
  - Nie odsyła jednak ani odpowiedzi na `RIL_REQUEST_DIAL`, ani zdarzeń stanu rozmowy do Androida (`imperative report 0`, brak `UI <--- RIL_UNSOL_RESPONSE_CALL_STATE_CHANGED`).
- Inne odpowiedzi i zdarzenia przechodzą normalnie: sygnał, rejestracja, SMS, dane.
- RILJ ma od startu kolejkę żądań bez odpowiedzi: 8× `SET_LINK_CAPACITY_REPORTING_CRITERIA` i `SET_DATA_PROFILE`, nowsze polecenia HAL radia, których stary qcril nie obsługuje. `DIAL` do niej dołącza.
- Wniosek [INFERRED]: problem leży w warstwie qcril → HAL radia Androida 12 dla zgłaszania stanu rozmów. Najpewniej ścieżka voice w qcril nie trafia do zgłoszenia ATEL, albo wrapper HAL nie przekazuje tych odpowiedzi.
- Raport sprzętu z 25.11 zostawiał rozmowy na 12L „do ponownego sprawdzenia”, więc to nie musi być regresja v22.

## Stan po testach
- **Lumia:** ustawienia bez zmian (Wi-Fi włączone, mostek IMS włączony). Trzy restarty telefonu: jeden po zablokowanej rozmowie, dwa przy próbie bez IMS.
- **Infinix:** ustawienia identyczne z zapisanymi przed testami (`settings-before-infinix.txt` = `settings-after-infinix.txt`).
- W rejestrach obu telefonów zostały wpisy testowe: 2 rozmowy oraz po 1 SMS wysłany i odebrany (treści „Test Lumia 950 v22 SMS 1/2”). Na poczcie głosowej Lumii jest 3-sekundowe nagranie z próby. Niczego nie usuwałem.

## Do zrobienia (praca nad kodem)
1. **RIL: zgłaszanie stanu rozmów** (wychodzące i przychodzące). Inżynieria odwrotna qcril i warstwy HAL radia oraz porównanie z 18.1, gdzie rozmowy działały. Najwyższy priorytet: bez tego telefon nie odbiera połączeń.
2. Po naprawie: test słyszalności w obie strony (wymaga człowieka), głośnik, DTMF, połączenie oczekujące.
3. **VoLTE / IMS dla Orange:** konfiguracja IMS (klient, APN ims, MBN/EFS modemu). Zapis do EFS tylko po kopii i osobnej zgodzie właściciela.

## v23 (6.12.2026, 13:00–13:20): po poprawkach rilcalls i volte
Logi: `v23/calls.logcat.txt`, `v23/radio-boot.txt`, `v23/qmi-ims-list.txt`.

| Test | v22 | v23 |
|---|---|---|
| Rozmowa Lumia → Infinix, koniec po stronie Infinixa | ❌ wisi w DIALING/DISCONNECTING | ✅ Infinix dzwoni po 9 s, ACTIVE, Lumia w spoczynku po 2 s |
| Rozmowa Lumia → Infinix, koniec po stronie Lumii | ❌ | ✅ HANGUP → DISCONNECTING → END, spoczynek po 2 s |
| Rozmowa Infinix → Lumia, odbiór | ❌ brak dzwonka, poczta głosowa | ✅ Lumia dzwoni po 6 s, ACTIVE, spoczynek po 2 s |
| Rozmowa Infinix → Lumia, odrzucenie | ❌ | ✅ |
| SMS w obie strony | ✅ | ✅ 4 s i 6 s |
| Dane LTE | ✅ | ✅ 4 s, ping 20 ms |
| Tor głosowy w Audio HAL | — | ✅ qcril ustawia stan rozmowy przez nakładkę (`setParameters` 10× status 0, vsid aktywne) |
| DTMF | — | nie sprawdzony: klawisze nie dotarły do ekranu rozmowy przez adb |
| Połączenie oczekujące | — | nie sprawdzony: potrzebny trzeci telefon |
| Słyszalność w obie strony | — | wymaga człowieka |
| VoLTE / IMS | ❌ | ❌ **modem nie udostępnia usług QMI IMSA/IMSS** (sonda: 0 instancji; NAS, WDS, PDC działają); qcril IMSA/IMSS init kończy się błędem -3. Blokada w konfiguracji modemu (MBN/NV), zob. `tel1-20261206/volte/MODEM-PLAN.md`. |

Uwaga do pierwszej próby: odbiór klawiszem `KEYCODE_CALL` na Infinixie nie zadziałał, a `ENDCALL` tylko wyciszył dzwonek. Powtórzenie z `KEYCODE_HEADSETHOOK` przeszło. To kwestia narzędzia testowego, nie Lumii.

Stan po testach:
- **Lumia:** w spoczynku, Wi-Fi włączone, przełączniki jak w v23. Sonda QMI zostaje w `/data/local/tmp/`.
- **Infinix:** jego ustawień nie zmieniałem; używałem tylko klawiszy rozmowy i SMS. Na koniec rozłączył się z adb, więc końcowego porównania ustawień nie dało się wykonać.
- W rejestrach obu telefonów są nowe wpisy testowe: 5 rozmów i 2 SMS-y.

## LTE+ (agregacja pasm), v23, 6.12
- Przy aktywnych danych komórkowych modem zgłasza agregację pasm (`isUsingCarrierAggregation=true`). Android ustawia `TelephonyDisplayInfo {network=LTE, override=LTE_CA}`, więc na pasku stanu jest **LTE+**. W spoczynku i przy małym ruchu wraca do `override=NONE` (LTE), tak jak w sieci.
- `mCellBandwidths` i `PhysicalChannelConfig` są puste, bo stary RIL tego nie raportuje. Liczby i szerokości pasm nie da się więc odczytać z Androida.
- Prędkość: 50 MB z Cloudflare w 11 s, około **36 Mb/s**. Sygnał RSRP -104 dBm, RSRQ -14, poziom 3/4.
- Serwer `speedtest.tele2.net` nie odpowiada przez IPv6 (sieć Orange jest tylko IPv6 z 464XLAT); Google i Cloudflare działają.
- Wi-Fi przywrócone.

## Braki telefonii, testy na v23 (6.12, po tel2/gaps)
- **USSD ✅:** `*124*#` (stan konta Orange) daje `RIL_UNSOL_ON_USSD` i odpowiedź w oknie MMI („Twoja oferta to Orange Free…”, kwotę zamaskowano). Log jest w `v23-gaps/ussd.logcat.txt` (prywatny).
- **Kontakty z SIM:** zapytanie `content://icc/adn/subId/2` zwraca 0 rekordów bez błędu. Nie wiadomo, czy karta jest pusta, czy odczyt nie działa; do sprawdzenia z kartą, na której są kontakty.
- **DTMF, połączenie oczekujące, długie i Unicode SMS:** czekają na Infinixa (skrypt `tel2-20261206/gaps/tests/test-phones.py`, uruchamiany przez `android-19-port/tools/run_gaps.py`).
- **Łatki tel2/gaps** do następnej wersji: RRO hotspotu bez offloadu BPF, dokładny odczyt maski trybu sieci, sonda NAS dla szczegółów LTE CA (diagnostyka).

## VoLTE: odczyt modemu (6.12, tylko odczyt, tel2/modem)
- Kopia EFS modemu: `flash-12l-20261126/modem-efs-20261206` (modemst1/2, fsg, fsc; 4/4 sumy zgodne z telefonem).
- Odczyty przez QMI i DIAG/DCI (narzędzia z białą listą tylko poleceń odczytu): `tel2-20261206/modem/phone-private-20261206T144845Z` (prywatne).
- QMI: NAS, WDS, PDC i DMS działają; IMSA i IMSS nie istnieją. DMS: RAT 4,5,8 (GSM/UMTS/LTE), DL 100 Mb/s.
- **EFS (69 ścieżek: 50 obecnych, 19 brak):**
  - `ims/IMS_enable = 00` (**IMS wyłączony**);
  - `ims_operation_mode = 02`;
  - `mmode/voice_domain_pref = 00` (tylko CS);
  - `mmode/sms_domain_pref = 00`;
  - `supplement_service_domain_pref = 01`.
  - Pliki `qp_ims_*` (rejestracja, SIP, głos, SMS, media, Wi-Fi) **już istnieją**.
- Kandydat ogólnego profilu IMS względem obecnego stanu: 25 różnych, 20 identycznych, 8 do utworzenia (`ims-diff.txt`).
- **Wniosek:** najmniejsza zmiana, która może włączyć VoLTE, to `IMS_enable 00→01`, `voice_domain_pref 00→03` i `sms_domain_pref 00→01`, ewentualnie `ims_operation_mode`, przy zachowaniu istniejących `qp_ims_*`. Zapis wymaga narzędzia zapisu z przywracaniem (jeszcze nie ma) i osobnej zgody właściciela.

## VoLTE: próby zapisu IMS do modemu (6.12, zgoda właściciela, nic nie zmieniono)
- Kopia EFS sprawdzona 4/4 przed każdą próbą. Stan przed: `IMS_enable=00`, `voice_domain_pref=00`, `sms_domain_pref=00`, `ims_operation_mode=02`.
- **v1 (DCI, tel3/efswrite):** odczyty działają; polecenie zapisu EFS2 `PUT` (op 38) do `IMS_enable` zostało bez odpowiedzi modemu. Odczyt kontrolny: 00, wycofanie niepotrzebne. Logi: `tel3-20261206/efswrite/phone-private-*`, `volte-apply-stage3.log`.
- **v2 (lokalny callback /dev/diag, tel3/efswrite2):** to samo; `PUT` bez odpowiedzi (timeout, kod 110), odczyt kontrolny 00. Logi: `tel3-20261206/efswrite2/phone-private-*`, `volte-apply-v2-stage3.log`.
- **Wniosek [INFERRED]:** modem odpowiada na odczyty EFS, ale ignoruje zapis. Najpewniej to zabezpieczenie zapisu DIAG w modemie Microsoftu (blokada SPC lub bezpieczeństwa), a nie błąd narzędzia.
- **Modem jest bez zmian; blokada `debug.talkman.efs_ims_write=0`.**

## VoLTE: jak robił to Windows (7.12, badanie offline tel4/winvolte)
- **Windows konfigurował VoLTE standardowo:** sterownik `WMRil.dll` wysyłał do modemu żądanie QMI IMS Settings `SET_CLIENT_PROVISIONING_CONFIG` (0x53) i czytał rejestrację przez IMSA. To ten sam mechanizm, który **ma już androidowy qcril** (`qcril_qmi_imss_set_ims_provisioning`). Windows nie robił nic, czego by nam brakowało po stronie metody.
- **Problem to konfiguracja operatora w modemie, nie technika.** Na v23 modem nie udostępnia usług IMSA/IMSS (bo IMS jest wyłączony), więc nie ma do czego wysłać provisioningu. To błędne koło: IMSS pojawia się dopiero po włączeniu IMS.
- **Brak dowodu, że VoLTE na Orange PL działało pod Windowsem na tej Lumii.** Firmware ma 20 profili, żadnego dla Polski. Dla polskiej karty Windows brał ogólny `row/gen_3gpp` — bez IMS. Profile z IMS (EE, AT&T) mają ustawienia swoich operatorów.
- **Drogi dalej (obie z ryzykiem):**
  1. PDC: aktywować fabryczny profil z IMS (EE/AT&T). Odwracalne, ale to obcy operator — może zmienić inne zachowania i nie pasować do Orange.
  2. Zapis EFS `IMS_enable=1` — modem blokuje (0x47) bez uwierzytelnienia serwisowego DIAG.
- Gotowa sonda tylko do odczytu (`tel4-20261207/winvolte/tests/talkman-modem-read`) pokaże aktywny i dostępne profile PDC oraz ich zawartość IMS. To pomiar bez zmian, do wykonania gdy telefon wróci.

## VoLTE: ostateczna próba zapisu (7.12, narzędzie v4, nic nie zmieniono)
- Narzędzie `talkman-efs-ims-set-v4` (uwierzytelnienie SPC 000000 + zapis PUT i OPEN/WRITE, lista 4 pozycji, kopia + rollback): `tel3-20261206/efswrite3`.
- Wynik: polecenie SPC (op 0x41) zostało **przemilczane** (no_matching_reply, kod 110), tak samo jak wcześniej zapis PUT. Narzędzie przerwało przed zapisem; wszystkie 4 pozycje bez zmian (00/00/00/02).
- **Wniosek ostateczny:** modem Microsoftu odpowiada wyłącznie na odczyty EFS; całą klasę poleceń zapisu i uwierzytelniania DIAG przemilcza. To nie kwestia kodu SPC — droga zapisu jest wyłączona w firmware. VoLTE nie da się włączyć przez rekonfigurację żywego modemu (DIAG, SPC, PDC — wszystkie zamknięte).
- Jedyna nieopróbowana droga: edycja EFS offline w kopii partycji i wgranie jej z powrotem (omija DIAG). Bardziej ryzykowna (może chwilowo uszkodzić radio), ale odwracalna z kopii; nawet wtedy rejestracja VoLTE na Orange niepewna. Kopie: flash-12l-20261126/modem-efs-2026120{6,7}.

## VoLTE: droga offline też zamknięta (7.12, tel5/efsoffline) — KONIEC TEMATU
- Audyt kopii modemst (narzędzie tylko-do-odczytu, 8 testów PASS): oba obrazy to format `IMGEFS1/IMGEFS2` (MBN v3), a dane EFS są **zaszyfrowane i uwierzytelnione kluczem sprzętowym** (w firmware modemu funkcja wyprowadzania klucza „HW Crypto Derived key”; wszystkie 383 strony danych mają wysoką entropię; każdy sektor różni się między kopią z 6 i 7.12).
- Skutek: nie da się offline odczytać ani edytować pozycji IMS, a zmodyfikowany obraz i tak nie przeszedłby uwierzytelnienia. Narzędzie zatrzymało się po fazie 1 (odczyt offline nie zgodził się z odczytem na żywo, bo w ogóle nie dało się go odczytać) — nic nie zmodyfikowano, nic nie wgrano.
- **Wniosek końcowy — wszystkie drogi wyczerpane:** (1) zapis DIAG na żywo przemilczany, (2) uwierzytelnienie SPC przemilczane, (3) profile PDC puste, (4) EFS zaszyfrowany i uwierzytelniony sprzętowo. VoLTE przez włączenie IMS **nie jest wykonalne** na tym modemie Microsoftu. Rozmowy, SMS, LTE i LTE+ działają (CSFB). Telefon bez zmian.
