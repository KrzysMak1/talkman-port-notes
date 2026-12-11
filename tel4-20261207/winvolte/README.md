# Lumia 950 RM-1104 i VoLTE pod Windows 10 Mobile

**Werdykt.** Windows miał ścieżkę konfiguracji VoLTE przez sterownik `WMRil.dll` i **QMI IMS Settings modemu**. Zachowany kod wysyła m.in. `SET_CLIENT_PROVISIONING_CONFIG`, a stan rejestracji pobiera przez IMSA. Na Androidzie v23 oba serwisy są obecnie niedostępne. W lokalnych materiałach nie ma dowodu, że Orange PL (260/03) rejestrował IMS lub wykonywał rozmowy VoLTE na tym egzemplarzu pod Windows. Profil `common/row/gen_3gpp` to hipoteza o wyborze dla Orange. Ten MBN nie zawiera ustawień IMS. Katalog nie daje potwierdzonego kandydata PDC dla Orange PL.

## Windows i bieżąca blokada Androida

| Status | Ustalenie |
|---|---|
| PROVEN | Hive SYSTEM z MainOS wybiera `ControlSet001`. `RILAdaptation` ma jedną instancję i ładuje `WMRil.dll`. Autostart `IMSQMIsvc` i `IMSDATAsvc` wskazuje odpowiednio `qcImsQMIDaemon8994.dll` i `qcImsDataDaemon8994.dll`. WMRil i demon QMI importują klienta z `qccium8994.dll`. Demon danych ma ślady rejestracji usługi DCM i zarządzania interfejsem IMS. |
| PROVEN | WMRil `SendVolteOrOMADMVolteEnableRequestIfRequired` ma odwołanie do nazwy funkcji pod VA `0x1005f352` i wywołuje dwie gałęzie. Pod `0x1005ff50` i `0x10060074` wspólny wrapper przyjmuje odpowiednio `0x36` i `0x53` dla wewnętrznego indeksu 8. Tablica komunikatów WMRil mapuje je na `QMI_IMS_SETTINGS_SET_QIPCALL_CONFIG_REQ_V01` i `QMI_IMS_SETTINGS_SET_CLIENT_PROVISIONING_CONFIG_REQ_V01`. WMRil ma też obsługę inicjalizacji IMS Settings i rejestracji IMSA oraz ścieżkę odczytu rejestracji po LTE. Indeks 8 należy do WMRil. |
| PROVEN | Androidowy `libril-qc-qmi-1.so` już implementuje odpowiednik `0x53`. `qcril_qmi_imss_set_ims_provisioning` ustawia usługę wewnętrzną `0xc` i komunikat `0x53` pod `0x4bce28–0x4bce2c`, po czym wywołuje klienta synchronicznego pod `0x4bce48`. Handler konfiguracji radia wysyła tę samą parę asynchronicznie pod `0x5560a8–0x5560d0`. Oba przekazują długość struktury żądania `0x20`, tak samo jak pokazana ścieżka WMRil. To potwierdza odpowiednik w blobie. Uruchomienie tej konkretnej ścieżki przez mostek v23 wymaga dowodu z logu po stronie telefonu. |
| PROVEN | MainOS zawiera `CspIms.dll`, w rejestrze istnieje węzeł `ConnMO\IMS`. Domyślne `ShowVoLTEToggle=0` dotyczy widoczności przełącznika. Włączony jest systemowy Multivariant. Katalogi COSA Microsoft/OEM są puste w tym obrazie. W odczycie `ntfscat` oba główne pliki `Microsoft-Mobile-Provisioning*.dat` zawierają same zera. Pakiet OEM `RM-1104_15218_operator.ppkg` ma pustą sekcję `Settings`, tak samo pakiet `variant`. W `gsdb` są wpisy dla Polski, ale nie dla pary 260/03. W sprawdzonym drzewie provisioningu partycji Data są dwa ogólnokrajowe wpisy Start, bez dopasowania 260/03. W wykazie MainOS nazwy MBN dotyczą DSP/CPE/voice, bez `mcfg_sw.mbn`. |
| PROVEN | Na v23 NAS/WDS odpowiadają na instancji 128. PDC zgłasza instancje 0 i 128. Discovery IMSA/IMSS zwraca `list_rc=-2` i zero instancji, a qcril kończy inicjalizację obu klientów kodem `-3`. Odczyt `/nv/item_files/ims/IMS_enable` dał jeden bajt `00`. W pliku `modem.b13` identyczna ścieżka występuje pod offsetem `0x72a4ad`. Wcześniejsza sonda tel2 przerwała PDC przy `count=1 total=2`, przed GET/LIST. Pusty plik z etykietami nie oznacza pustego katalogu. |
| INFERRED | OS Windows stosował politykę operatora i konfigurował działający serwis IMS w modemie. DCM zapewniał stronę połączenia danych. Gotowy IMS PDN i translacja stanu rejestracji wymagały współpracy MPSS i systemu. Dane nie przypisują całego stosu SIP do jednej strony i nie pokazują, jak Windows uzyskał start usług dla konkretnego profilu, czy wcześniej wybierał MBN przez PDC ani jakie bajty wysyłał dla Orange. |
| INFERRED | `IMS_enable=00` i profil bez rekordów IMS mogą wyjaśnić brak IMSA/IMSS. Samo wystąpienie ścieżki w firmware i odczyt `00` nie dowodzą, że zmiana jednego bajtu wystarcza do uruchomienia obu usług lub że to jedyny warunek. Trzeba odróżnić aktywny profil, efektywny EFS, transport QMI i późniejszą odpowiedź sieci. |

Zapis analizy statycznej obejmuje [provisioning Windows](evidence/windows-provisioning.txt), [adresy i napisy PE](evidence/pe-xrefs.txt), [disassembly Windows](evidence/pe-disassembly.txt) i [disassembly qcril](evidence/android-imss-disassembly.txt). Pomiary telefonu pochodzą z [v23](../../rom-current-20261124/ROM-12L-v23/README.md), [raportu telefonii](../../android-19-port/telephony-20261206/RAPORT.md), [tel2](../../tel2-20261206/modem/README.md) i [odczytów EFS tel3](../../tel3-20261206/efswrite2/README.md).

## Katalog MCFG SW

Wynik obejmuje 20 MBN z `image/modem_pr/mcfg/configs/mcfg_sw/generic`. Tabela pokazuje **surowy TLV 2**, a liczby w nawiasach są offsetami rekordu względem segmentu `MCFG` pod `0x3000` w tych MBN. „Brak” oznacza brak rekordu w konkretnym pliku. `qp_ims_*` jest podzbiorem ścieżek `/ims/`. Dodatkowy bajt `07` to pole formatu MCFG w tych rekordach `attrib=0x19`, potwierdzone przez porównanie odpowiedników `0x09` w tel2. Hipoteza maski subskrypcji wymaga potwierdzenia na DSDS.

| Profil | Rekordy | IMS_enable | voice_domain_pref | ims_operation_mode | sms_domain_pref | /ims/ / qp_ims_* |
|---|---:|---|---|---|---|---:|
| `common/row/gen_3gpp` | 4 | brak | brak | brak | brak | 0 / 0 |
| `common/default/default` | 95 | `00` (0x83d) | `00` (0x607) | brak | brak | 1 / 0 |
| `eu/ee/consumer` | 95 | `0701` (0xaf4) | `0700` (0x217) | `0702` (0x17da) | `0701` (0x161) | 42 / 15 |
| `na/att/volte` | 148 | `0701` (0x1df2) | `0703` (0x1db3) | `0705` (0x997) | `0701` (0x1d3b) | 42 / 15 |
| `na/verizon/hvolte` | 248 | `0701` (0x22a2) | `0703` (0xee4) | `0700` (0x26ea) | `0701` (0xbd5) | 53 / 20 |

- **ROW** zawiera NV 71 z etykietą `ROW_Gen_3GPP` (0x18), `/policyman/carrier_policy.xml` (0x32), `/sd/rat_acq_order` (0x215d) i trailer `ROW_Generic_3GPP` (0x2189). To ogólna konfiguracja radiowa. Jeśli w czasie aktywacji modem zastosuje tylko rekordy ROW, profil nie dostarczy `IMS_enable=01` ani parametrów SIP. Dziedziczenie ustawień lub pozostawienie wartości z innego profilu wymaga odczytu na tym MPSS.
- **EE** ma etykietę NV 71 `EE_WFC`, 15 rekordów `qp_ims_*`, w tym `qp_ims_reg_config` i `qp_ims_reg_config_db`, oraz osobne dane ePDG dla brytyjskich PLMN 234/33 i 234/30. `voice_domain_pref` ma efektywny bajt katalogowy `00`, a `supplement_service_domain_pref=01`. Nie znaleziono pliku `lte_bandpref` w tym MBN. Profil ma 22 rekordy typu NV, w tym NV 10. Nie wynika z tego zgodność pasm, RAT, domen głosu ani ustawień obu subskrypcji z Orange.
- **AT&T** zawiera statyczne dane P-CSCF, domenę SMS `one.att.net`, konfigurację XCAP i własną kolejność RAT. `voice_domain_pref=03` odpowiada preferencji PS według wcześniejszego dekodowania, a ustawienia usług dodatkowych mają bajt `02`. Surowy `lte_bandpref` to `07df380f3b80000000`. Przy interpretacji 8 końcowych bajtów jako maski LTE QMI jawnie występują m.in. B1/B3/B7/B8/B20/B28. To porównanie bitów, a efektywne pasma zależą też od HW, modemowej polityki i preferencji NAS. Nakładanie się pasm nie rozwiązuje zależności IMS od AT&T. Verizon jest równie zależny od operatora, a maska `5e10000000000000` przy tym samym dekodowaniu obejmuje B2/B3/B4/B5/B7/B13.
- W zdekodowanych NV **ROW, EE consumer i AT&T VoLTE** nie znaleziono jawnych rekordów o standardowych numerach ESN (0), IMEI (550) ani MEID (1943). NV 71 jest opisem MBN. Nie ma podstaw do gwarancji kompletnego efektu ubocznego całego profilu, zwłaszcza gdy część semantyki rekordów NV pozostaje nieznana. Żaden z trzech nie został zakwalifikowany do zmiany dla Orange.

Pełne listy `qp_ims_*` z atrybutem, długością i SHA-256 TLV oraz pozostałe profile: [rekordy IMS](evidence/mcfg-sw-ims.txt), [20 profili](evidence/mcfg-sw-summary.txt), [analiza pól operatorskich](../../tel2-20261206/modem/README.md), [plan 25.11](../../android-19-port/volte/modem-ims-plan.md).

## PDC i odpowiednik Windows na Androidzie

**PDC jest fabryczną drogą wyboru pełnego profilu.** W Androidowym blobie Lumii są odrębne wywołania QMI PDC `GET_SELECTED` (`0x22` przy `0x4e8a30`), `SET_SELECTED` (`0x23` przy `0x4e19f8`), `LIST_CONFIGS` (`0x24` przy `0x4e516c`) i `ACTIVATE_CONFIG` (`0x27` przy `0x4e2430`). Lokalny interfejs libqmi również rozróżnia select i activate. Select ustala wybrany/pending profil. Dopiero aktywacja jest etapem, na którym firmware może zastosować konfigurację. Sukces ACK oznacza przyjęcie żądania. Dla tej Lumii potrzebne są jeszcze końcowa indykacja, GET z właściwej subskrypcji i odczyt rzeczywistych wartości. To droga przez obsługę MCFG w modemie, zgodna z użyciem fabrycznie podpisanego profilu. Produkcyjne ograniczenia firmware nadal obowiązują. Odwracalność wyboru można sprawdzić przez ponowny wybór pierwotnego ID. Identyczności każdego bajtu EFS po takiej operacji nie potwierdzono.

**Odtworzenie mechanizmu Windows ma dwa etapy.**

1. Ustalić fabryczne warunki startu IMS na danym MPSS. Na v23 odczytać PDC dla obu zgłoszonych instancji i `IMS_enable` w tej samej sesji. Zestawić profil, subskrypcję i właściwości QMI. Jeśli dostępny i zweryfikowany zostanie **ten sam** operatorski MBN, który działał na Windows z 260/03, można ocenić go w zatwierdzonej próbie PDC. ROW nie daje drogi do włączenia IMS samą aktywacją. Przy nieznanym profilu Windows, nieznanych rekordach lub braku zgodnego aktywowalnego MBN ścieżka kończy się na odczycie. Ewentualny ślad z innej Lumii musi zawierać wariant, wersję firmware, PLMN, wybór MCFG i rejestrację IMS przez LTE.
2. Po pojawieniu się usług na instancji używanej przez qcril zweryfikować funkcjonalny odpowiednik WMRil w v23. Mostek i legacy qcril już przekazują stan i żądanie rejestracji. CarrierConfig dla 260/03 i APN IMS wyrażają politykę Androida, a `persist.dbg.ims_volte_enable=1` jest wartością wydania testowego v23. Wymagana kolejność obserwacji to dostępne IMSA/IMSS → zaakceptowana konfiguracja MMTEL i IMS PDN (`ims` na LTE, adres IP, P-CSCF z sieci lub zgodne provisionowanie) → rejestracja i usługa MMTEL voice po LTE → MO i MT przez IMS. To uwzględnia zgodność danych ISIM/AKA oraz uprawnienia sieci. Dopiero przy działającym IMSS i braku zatwierdzonej funkcji MMTEL warto porównać w logu ścieżkę qcril z żądaniem klienta `SET_CLIENT_PROVISIONING_CONFIG` z Windows. Przy niedostępnym IMSS wywołanie konfiguracyjne nie ma serwera. Dostępne dowody nie określają minimalnego zestawu NV/EFS, który spowoduje rejestrację usług ani które wartości fabrycznie wybrał Orange.

Stary plan z wyzerowanymi danymi AT&T opisuje hipotezę o konfiguracji generycznej. Badanie Windows nie potwierdza tych bajtów ani nie nadaje statusu gotowości do zapisu. PDC nie służy do wybiórczego nakładania rekordów z kilku MBN. Szczegóły kontraktu i kodu: [wywołania PDC w qcril](evidence/android-pdc-offsets.txt), [tor IMS Androida](../../tel1-20261206/volte/README.md), [mostek](../../android-19/device/msft/talkman/ims/README.md).

## Dostarczone narzędzia i pochodzenie

| Składnik | Pochodzenie i zakres |
|---|---|
| [`tests/talkman-modem-read`](tests/talkman-modem-read) i [źródła](src/) | Sonda tel2, Apache-2.0, rozszerzona o pełne odkrywanie instancji i wybór unikalnego wpisu `--instance ID`. DMS jest kontrolą transportu, niezależną od wybranej instancji PDC. Sonda wykonuje dokładnie DMS `0x20` i PDC `0x22/0x24`. `--dsds` dodaje jawny GET SW dla sub1. Tokeny indykacji są sprawdzane, identyfikatory MCFG są raportowane jako długość i SHA-256. |
| [`src/pdc_catalogue.py`](src/pdc_catalogue.py) i [parser MBN](src/mbn_items.py) | Parser z `android-19-port/volte/mbn_items.py`. Nowy odczyt łączy zakończone odpowiedzi z katalogiem po dokładnym hashu i długości kilku postaci pełnej ścieżki MBN. Zachowuje typ HW/SW, subskrypcję oraz aktywny/pending/katalog. Alias, ID binarne i inny identyfikator pozostają nieustalone. Nawet zgodność ścieżki identyfikuje **lokalny** plik, bez dowodu identyczności MBN zapisanego w modemie. GET/LIST nie udostępniają bajtów profilu ani efektywnego EFS. |
| [`0001-winvolte-pdc-read.patch`](patches/0001-winvolte-pdc-read.patch) | Dodaje pięć źródeł pod `android-19/device/msft/talkman/telephony/winvolte-diagnostics`. Ręczne przełączniki sondy, bez uruchamiania na starcie i bez integracji w obrazie. Ryzykowna funkcja zapisu nie ma implementacji ani przełącznika. |
| Istniejące narzędzia | Sonda discovery `tel1-20261206/volte/tests/talkman-qmi-ims-list`; sonda EFS read-only `tel2-20261206/modem/tests/talkman-efs-read`. Tel3 dostarcza odczyt `IMS_enable` i historię nieudanych PUT. Poprzedni LOS 18.1 potwierdza legacy rild i HAL radio 1.0/1.1 dla slot1, bez dowodu dotyczącego IMS. |

RM-1104 i RM-1105 to ścieżka single SIM. W RM-1118 wywołania diagnostyczne trzeba przypisać do sub0 i sub1, osobno z obydwoma SIM i z jedną SIM. QCCI instance to adres serwisu, a `sub` to zakres konfiguracji MCFG. Zgodność konfiguracji sprzętowej `mcfg_hw`, routingu drugiego slotu i IMS Androida na RM-1118 pozostaje do potwierdzenia przed zmianą profilu.

## Plan telefonu dla Claude'a

### A. Pomiar na obecnym v23

1. Właściciel potwierdza RM-1104 i Orange PL na Lumii oraz działającą kartę w Infinixie. W prywatnym terminalu ustawić `L` i `I` na selektory adb. W ciągu prób używać tych samych kart i miejsca. Wyłączyć Wi-Fi w Lumii w UI i poczekać na LTE. Zapis poniżej tworzy katalog z prawami 0700. Surowe logi mogą zawierać dane abonenta. Do raportu przenieść wyłącznie wyniki, kody, pasma, RAT i identyfikatory profili w postaci hashy.

   ```bash
   W=tel4-20261207/winvolte
   umask 077
   D="$W/phone-private-$(date -u +%Y%m%dT%H%M%SZ)"
   mkdir -m 700 "$D"
   adb -s "$L" push "$W/tests/talkman-modem-read" /data/local/tmp/winvolte-pdc
   adb -s "$L" push tel1-20261206/volte/tests/talkman-qmi-ims-list /data/local/tmp/winvolte-ims-list
   adb -s "$L" push tel2-20261206/modem/tests/talkman-efs-read /data/local/tmp/winvolte-efs-read
   adb -s "$L" shell chmod 0700 /data/local/tmp/winvolte-pdc /data/local/tmp/winvolte-ims-list /data/local/tmp/winvolte-efs-read
   adb -s "$L" shell getprop persist.dbg.ims_volte_enable > "$D/ims-prop.txt"

   radio_read() {
       local phase=$1 dsds=${2-} instance
       adb -s "$L" shell 'su 0 env LD_LIBRARY_PATH=/vendor/lib64 timeout 20 /data/local/tmp/winvolte-ims-list' > "$D/$phase-services.txt" 2>&1
       # Instancje 0 i 128 odczytano na tym egzemplarzu. Przy innym wyniku użyć wpisów discovery.
       for instance in 0 128; do
           adb -s "$L" shell "su 0 env LD_LIBRARY_PATH=/vendor/lib64 timeout 75 /data/local/tmp/winvolte-pdc --instance $instance $dsds" > "$D/$phase-pdc-$instance.txt" 2>&1
           printf '%s\n' "$?" > "$D/$phase-pdc-$instance.exit"
           python3 -B "$W/src/pdc_catalogue.py" --pdc-log "$D/$phase-pdc-$instance.txt" > "$D/$phase-catalogue-$instance.txt"
       done
   }
   radio_read before-1
   sleep 15
   radio_read before-2
   ```

   Dla RM-1118 wywoływać `radio_read before-1 --dsds` i analogicznie dla każdej serii. Porównać instancje, HW, SW domyślną oraz jawną SW sub0/sub1. Udany GET ma ACK=0 i indykację=0. Identyfikator aktywny powinien powtórzyć się w obu pomiarach. Porównać z LIST SW na tej samej instancji. Przy niepowodzeniu odnotować transport, ACK, indykację albo brak pola. W przypadku dwóch różnych wyborów opisać kontekst każdej instancji. Sam numer 128 i sam wynik LIST nie rozstrzygają aktywnego profilu.

2. Po zakończeniu odczytu QMI wykonać pojedynczy odczyt EFS w osobnej sesji, przy braku równoległego logowania DIAG.

   ```bash
   adb -s "$L" shell 'su 0 env LD_LIBRARY_PATH=/vendor/lib64 timeout 25 /data/local/tmp/winvolte-efs-read --probe 19' > "$D/before-efs-ims.txt" 2>&1
   ```

   Jeśli potwierdzony zostanie odczyt przestrzeni EFS2 19, zapisać bazę hashy przez `--all 19` z limitem 180 s. Jeśli odczyt zawiedzie, zachować kod błędu i wynik nieustalony. Przy zgodnym odczycie zapisać typ, długość i wartość `IMS_enable`.

3. Przygotować migawki telephony i radia. Zachować czas wywołania oraz rezultat w matrycy. Wybierać numery i odpowiadać na ekranie lub wprowadzić prywatnie intencję dialera na odpowiednim telefonie. Nie zapisywać numerów w raporcie.

   ```bash
   snapshot() {
       local phase=$1
       date -Is > "$D/$phase-time.txt"
       adb -s "$L" shell dumpsys telephony.registry > "$D/$phase-registry.txt"
       adb -s "$L" shell dumpsys phone > "$D/$phase-phone.txt"
       adb -s "$L" shell dumpsys connectivity > "$D/$phase-connectivity.txt"
       adb -s "$L" shell 'logcat -d -b radio -v threadtime -t 800' > "$D/$phase-radio.txt"
   }
   snapshot before-idle
   ```

   - MO Lumia → Infinix. Odebrać, po 5 s wykonać `snapshot before-mo-active`, utrzymać co najmniej 20 s, potwierdzić słyszalność w obie strony i rozłączyć z Infinixa.
   - MT Infinix → Lumia. Odebrać, po 5 s wykonać `snapshot before-mt-active`, utrzymać co najmniej 20 s, potwierdzić dźwięk i rozłączyć z Lumii. Dodatkowe MT odrzucić na Lumii. Zapisać czas dzwonienia, odrzucenia i powrotu do spoczynku.
   - Wysłać pojedynczy SMS `WINVOLTE-BASE-MO` z Lumii i `WINVOLTE-BASE-MT` z Infinixa. Potwierdzić doręczenie, LTE/CA po rozmowach oraz dane IPv6 i istniejącą trasę IPv4 przez 464XLAT. Wykonać `snapshot before-end`. W matrycy zapisać technologiczny tor rozmowy, CSFB/powrót do LTE, SMS i wynik transmisji. Jeśli nikt nie odsłuchiwał telefonu, słyszalność ma status „niezweryfikowana”.
   - Jeśli dostępna jest własna linia do testu DTMF, wybrać na ekranie `1`, `2`, `#` po odebraniu i potwierdzić rozpoznanie znaków. Połączenie oczekujące wymaga trzeciej linii. Z dwoma numerami oznaczyć je jako „nie sprawdzono”.

### B. Warunki przejścia do przyszłej aktywacji

**Koniec obecnego zadania po etapie A. Dla Orange bramka aktywacji jest zamknięta.** Dalszy etap wymaga ustalenia zgodnego fabrycznego profilu, dowodu na możliwość zastosowania go w odpowiednim modemie i osobnej zgody właściciela na konkretną próbę. Brak danych z Windows albo niejednoznaczny wybór PDC pozostawia ten etap zamknięty.

1. Udokumentować stan poprzedni i proponowany dla dokładnej instancji PDC, wersji MPSS oraz każdego objętego slotu. Podać konkretne **oryginalne i proponowane ID** (prywatnie, jako dokładne bajty lub jednoznaczne źródło ich odtworzenia) i ich hashe w raporcie, wartości active i pending, typ software i wersję MBN. Oryginał i kandydat muszą być rozpoznane i dostępne w LIST. Jeśli jest oczekujący inny profil lub stan się zmienia, przerwać. Hash bez sposobu odzyskania fabrycznych bajtów ID nie wystarcza do rollbacku.
2. Przygotować tabelę różnic **całego** MBN, w tym numer NV lub ścieżkę, typ/atrybut, subskrypcję, odczytane stare i proponowane nowe wartości albo prywatne pliki z dokładnymi bajtami i ich hashami. Uwzględnić RAT, pasma, policyman, profile PDN, domeny usług oraz rekordy wspólne dla SIM. Sprawdzić politykę podpisu i tożsamość obu pełnych profili. Nie uznawać nieznanej wartości za pustą lub domyślną. Brak znanej różnicy lub kompletnej procedury powrotu pozostawia bramkę zamkniętą.
3. Przed przekazaniem sekwencji do zatwierdzenia wykonać świeżą kopię `modemst1/modemst2/fsg/fsc` z tego egzemplarza według [procedury tel1](../../tel1-20261206/volte/MODEM-PLAN.md), w uzgodnionym oknie na niepracującym modemie. Zweryfikować 4/4 rozmiary i SHA-256 względem niezależnego odczytu. Kopia 6.12 jest punktem odniesienia. Aktywacja przez PDC może zmienić EFS/NV pośrednio. Właściciel zatwierdza przed próbą dokładne zmiany i konkretne operacje cofnięcia. Awaryjne odtworzenie partycji to osobna decyzja dla tego samego egzemplarza, w trybie i kolejności uzgodnionych z właścicielem.

### C. Sekwencja PDC i wycofanie wyłącznie w przyszłej zatwierdzonej próbie

1. Użyć właściwego dla Lumii, potwierdzonego klienta OEM z semantyką SELECT i ACTIVATE dla tej wersji IDL. Sonda z tego zadania obsługuje odczyt. Współbieżny automatyczny wybór qcril wyklucza próbę, jeśli nie ma zatwierdzonego sposobu serializacji. Zanotować dwa odczyty wyjściowe i zapisać mapę subskrypcji. `SET_SELECTED_CONFIG` tylko dla istniejącego, zatwierdzonego **SW ID** i właściwej subskrypcji. Wymagać udanego ACK i udanej indykacji z właściwym tokenem. GET musi pokazać oczekiwany pending, z pierwotnym active. Przy braku odpowiedzi najpierw GET; nie ponawiać operacji w ciemno.
2. `ACTIVATE_CONFIG` dopiero po potwierdzonym wyborze. Zmierzyć status końcowy, refresh/reset jeśli wystąpi, i odczytać `GET_SELECTED` po powrocie radia. Aktywny SW ID ma odpowiadać kandydatowi, pending ma być zgodny z zatwierdzonym kontraktem firmware, a profil HW i drugi slot mają odpowiadać zatwierdzonemu stanowi. Po 15 s ponowić PDC, EFS i discovery. Jeśli firmware wymaga restartu, wykonać go wyłącznie w ramach uzgodnionej próby i powtórzyć odczyty po starcie. W przypadku zmiany nieobjętej próbą, utraty podstawowych usług albo niespójnego readback przejść do cofnięcia.
3. Przez maksymalnie 180 s po ustabilizowaniu LTE obserwować IMSA/IMSS, próbę zestawienia IMS PDN i rejestrację przez LTE. Gdy stan się ustali, wywołać `radio_read candidate` i powtórzyć matrycę A.3 pod etykietą `candidate`, z migawkami `candidate-mo-active` i `candidate-mt-active`. Zaliczyć VoLTE wyłącznie przy obu rozmowach MMTEL po IMS, pozostaniu Lumii w LTE w trakcie, odebraniu i potwierdzonym dwustronnym dźwięku. Sukces SMS po IMS wymaga potwierdzenia transportu w RIL obu kierunków, np. `IMS_SEND_SMS` dla MO i wejściowego zdarzenia IMS dla MT. Sama dostawa SMS nie określa transportu. Sprawdzić osobno awaryjny tor CSFB na zwykłych numerach po czasowym wyłączeniu VoLTE w UI, jeśli przełącznik jest dostępny. Przywrócić ustawienie UI. Zapisać wyraźnie, czy zatrzymanie nastąpiło na odkrywaniu QMI, PDN, rejestracji czy połączeniu.
4. **Cofnięcie** także po udanej próbie porównawczej. Odczytać aktualny stan, wykonać SELECT na poprzedni istniejący SW ID, sprawdzić pending, następnie ACTIVATE i odczytać active/pending, wszystkie objęte subskrypcje, HW i hashe wcześniej zebranych plików. Powtórzyć `radio_read rollback`, EFS, matrycę A.3 oraz kontrolę powrotu głosu, SMS i danych po ponownej rejestracji. Jeśli poprzedni profil nie wraca lub ustawienia różnią się od bazy, zachować stan odczytu i przerwać kolejne zmiany. Oryginalny active bez kontroli EFS i usług nie jest dowodem pełnego rollbacku.

## Testy offline

Z katalogu roboczego:

```bash
W=tel4-20261207/winvolte
bash "$W/tests/compile-offline.sh"
PYTHONPATH="$W/src" python3 -B "$W/tests/test_pdc_catalogue.py"
python3 -B "$W/src/pdc_catalogue.py" --all | cmp - "$W/evidence/mcfg-sw-summary.txt"
patch -p1 --dry-run --fuzz=0 < "$W/patches/0001-winvolte-pdc-read.patch"
```

Przeszły kompilacja źródeł hosta i PIE AArch64 do ABI bionica przy użyciu istniejących plików `out/`, pełna tablica 256 × 65 536 par QMI oraz replay SS/DSDS, instancji 0 i 128, powielonego ID instancji i indykacji z niepasującym tokenem. Cztery testy hosta obejmują m.in. dokładne dopasowanie ścieżki MBN i odrzucenie niekompletnego odczytu. Porównano katalog 20 MBN. Dry-run sprawdził pięć plików na bieżącym drzewie v22. Pomiary telefonu w tym raporcie pochodzą z archiwum v23. Zmodyfikowana sonda nie ma jeszcze odpowiedzi z rzeczywistego telefonu.

[Kompilacja](tests/compile-offline.log), [testy hosta](tests/host-catalogue.log), [dry-run](tests/patch-dry-run.log).
