# Lumia 950 — modem IMS i VoLTE

**Stan na 6.12.2026.** Na telefonie działa v23, a bazą łatki jest bieżące drzewo v22. Na v23 działają rozmowy MO/MT, SMS, LTE z IPv6 i 464XLAT oraz agregacja LTE. Przyczyną bezpośrednią blokady VoLTE jest brak widocznych usług QMI IMSA i IMSS. Konkretny profil lub element EFS odpowiedzialny za ich brak pozostaje nieustalony. Dostarczone sondy i plan działają w trybie odczytu. Zestaw 53 wartości ma status `write_ready=false`. [ROM v22](../../rom-current-20261124/ROM-12L-v22/README.md), [ROM v23](../../rom-current-20261124/ROM-12L-v23/README.md), [raport telefonii](../../android-19-port/telephony-20261206/RAPORT.md).

## Dowody i wnioski

| Status | Wynik |
|---|---|
| Potwierdzone na v23 | Sonda tel1 wykryła NAS/WDS/PDC i 0 instancji IMSA/IMSS. qcril zgłasza `qmi_client_init_instance` z kodem `-3` dla IMSA/IMSS na porcie 128. Port QCCI 128 i numer subskrypcji PDC to dwa osobne pola. Android ma mostek IMS, APN IMS i konfigurację operatora. |
| Potwierdzone w LOS 18.1 | Archiwalna usługa uruchamiała `/vendor/bin/hw/rild` z `libril-qc-qmi-1.so`. Archiwalny wykaz usług pokazuje `IRadio@1.0` i `IRadio@1.1` dla slot1. W v22 nadal jest legacy rild i manifest HIDL radio 1.1 dla slot1. Porównanie potwierdza wspólną architekturę toru głosowego. Stan IMSA/IMSS dla 18.1 pozostaje nieudokumentowany w porównanych danych. |
| Potwierdzone w kopii | Cztery obrazy mają sumy zgodne z lokalnym `SHA256SUMS`. Offset `0x28` zawiera odpowiednio `IMGEFS1`, `IMGEFS2` i wspólny prefiks `IMGEFS` w modemst1, modemst2 i fsg. W każdym obrazie strony 4 KiB od `0x1000` do `0x180000` mają entropię ≥7,8 bitów/bajt (383/383). Skan 69 nazw oraz dodatkowych znaczników (`/nv/item_files`, `qp_ims_`, `MCFG`, `gen_3gpp`, `efs_raw`) daje zero trafień. FSC wygląda inaczej i też nie zawiera tych ciągów. W `modem.b13` są odwołania do `fs_device_efs_rmts.c` przy `0x25d628` i `fs_rmts_pm.c` przy `0x25dc70`. |
| Wniosek z kopii | Rozpoznano kontener RMTS i metadane początku obrazu. Wysoka entropia uzasadnia podejrzenie transformacji warstwy przechowywania. Nie rozstrzyga, czy jest to szyfrowanie ani jaki jest format mapy stron. W sprawdzonych lokalnych materiałach nie znaleziono dekodera tej warstwy. Wyszukiwanie tekstowe nie wyznacza katalogu, aktywnej kopii, mapy stron ani bieżących plików. Bieżące wartości IMS, domen, WFC i wybór MCFG pozostają `unknown`. Samo `IMGEFS2` w modemst2 identyfikuje nagłówek, bez rozstrzygania aktualności kopii. |
| Potwierdzone dla `0x07` | W katalogu MCFG SW wszystkie 955 rekordów plików z atrybutem `0x19` zaczynają TLV 2 od `07`. Dla 36 nazw IMS/mmode istnieje pasująca para `0x19:07+payload` i `0x09:payload`. Przykłady to `IMS_enable` (`0700` vs `00`, `0701` vs `01`), `ims_operation_mode` (`0702` vs `02`) i `voice_domain_pref` (`0703` vs `03`). To silny dowód na dodatkowy bajt formatu MCFG. |
| Hipoteza `0x07` | Maska subskrypcji jest prawdopodobną interpretacją tego pola. Własności poszczególnych bitów, mapowania ścieżek i zakresu zapisu na RM-1118 nie potwierdzono. Długość i pierwszy bajt odczytane przez DCI można porównać z parą katalogową na tej samej wersji MPSS oraz przy znanym profilu PDC. Sam odczyt jednego slotu nie dowodzi znaczenia trzech bitów. |
| Wniosek dla VoLTE | Profil bez bloków IMS lub konfiguracja EFS wyłączająca IMS może tłumaczyć brak serwerów. `row/gen_3gpp` jest hipotezą dla Orange. PDC ma ustalić wybór, EFS ma pokazać wartości, a pojawienie się obu usług po zatwierdzonej i kontrolowanej zmianie jest kryterium weryfikacji przyczyny. |

[Dowód z kopii](tests/efs-audit.txt), [starsza sonda](../../tel1-20261206/volte/src/diagnostyka/talkman-qmi-ims-list.c), [archiwalny wykaz usług LOS 18.1](../../../../archiwum/telefonia/wyniki/telephony-20261028/evidence/phone-radio-services.txt), [manifest v22](../../android-19/device/msft/talkman/manifest.xml).

## Port i narzędzia

| Plik | Zakres |
|---|---|
| [Sonda PDC/DMS AArch64](tests/talkman-modem-read) | PDC GET_SELECTED (`0x22`), LIST_CONFIGS (`0x24`) i DMS GET_CAPABILITIES (`0x20`). GET odczytuje HW/SW i porównuje domyślną subskrypcję z jawną 0. Opcja `--dsds` dodaje 1. Przy niejednoznacznym odkrywaniu QCCI opcja `--instance ID` wybiera zgłoszoną instancję. Aktywny, oczekujący i katalogowe identyfikatory MCFG są porównywalnymi parami długość/SHA-256. `absent_tlv` oznacza brak pola w odpowiedzi. ACK i końcową indykację z tym samym tokenem raportuje się osobno. |
| [Sonda EFS AArch64](tests/talkman-efs-read) | DCI przez fabryczne `libdiag.so` i `/dev/diag`. `--probe 19` wykonuje STAT i warunkowo OPEN/READ/CLOSE dla `IMS_enable`. `--all 19` odczytuje 69 stałych ścieżek IMS, domen i WFC z katalogu. Subsystem 62 jest osobnym wariantem odczytu, z osobną interpretacją wyniku. Sonda pokazuje długość, obecność początkowego `07`, SHA-256 oraz wartości sześciu wskazanych pól o długości 1 B lub 2 B z prefiksem `07`. Rozróżnia ENOENT w odpytywanej przestrzeni od nieustalonego wyniku. DCI wymaga potwierdzenia routingu do MPSS na telefonie. |
| [Łatka v22](patches/0001-modem-read-tools.patch) | Dodaje źródła diagnostyki z [kopii](src/) pod `device/msft/talkman/telephony/modem-diagnostics`. Nie dodaje usługi init, instalacji w ROM ani właściwości do trwałej konfiguracji. Przełączniki są argumentami ręcznie uruchamianych narzędzi. |
| [Generator](src/offline.py) | Weryfikuje sumy kopii, generuje [kandydat IMS/WFC](ims-candidate.json), wykonuje [dry-run kopii](tests/dry-run.txt) i przyjmuje zanonimizowany zapis sondy przez `--efs-report`. Ścieżki EFS są zbudowane poleceniem `paths`. |

### Lista dozwolonych żądań

- PDC i DMS mają jeden punkt wysyłki, poprzedzony sprawdzeniem pary usługa/ID i zbudowaniem komunikatu z zamkniętego zestawu pól. Statyczne asercje blokują PDC SET_SELECTED, DELETE, LOAD i ACTIVATE. PDC korzysta z IDL `1.08.6`, DMS z `1.2f.6`. Potwierdzenie w `libqmiservices.so`: gettery pod `0x11ab8` i `0x11840`, tabele PDC od `0x1c36c`, GET i LIST odpowiednio od `0x1c497` i `0x1c4d3`. W `libril-qc-qmi-1.so` wywołanie GET ustawia `0x22` przy `0x4e8a30`. QCCI może alokować i zwalniać uchwyty transportu.
- W zwykłym `MEMORY_DEVICE_MODE` źródło jądra dopuszcza dla subsystemu FS 19 wyłącznie ID 0 i 1. OPEN/READ/CLOSE/STAT są odrzucane przez tę ścieżkę. DCI jest osobnym interfejsem sterownika i używa tablicy rejestracji żądań firmware. W sondzie jeden punkt wysyłki akceptuje tylko `0x4b`, subsystem 19 lub 62 oraz ID 2, 3, 4, 15. OPEN zawsze koduje flagi i tryb jako zero. Ścieżek nie da się podać z CLI. READ ogranicza zakres, a CLOSE zwalnia otwarty uchwyt. Sonda nie przełącza USB ani trybu logowania. Rejestracja i zwolnienie klienta DCI dotyczą sesji diagnostycznej. [Sterownik DIAG](../../android-19/kernel/mmo/msm8994/drivers/char/diag/diagchar_core.c), [sterownik DCI](../../android-19/kernel/mmo/msm8994/drivers/char/diag/diag_dci.c).
- Obie sondy pomijają dane identyfikujące urządzenie. Surowe obrazy pozostają w źródłowym katalogu prywatnym. EFS zachowuje w raporcie hashe większych plików i wartości wyłącznie sześciu wskazanych ustawień o długości 1 B lub 2 B z prefiksem `07`.

## Plan zmian EFS do dalszego zatwierdzenia

Generator tworzy dokładne bajty **kandydata** i przypisuje do każdego rekordu ścieżkę, offset wewnątrz MCFG oraz sumę oryginalnego TLV 2 i sumę kandydata. Kandydat traktuje `07` jako bajt otoczki MCFG i pokazuje wartość bez niego. Bramka zapisu wymaga odczytu potwierdzającego rzeczywisty format i typ danego pliku. Zestaw obejmuje IMS i domeny z AT&T oraz 7 ustawień WFC z EE. `voice_domain_pref=03`, `sms_domain_pref=01`, `ue_usage_setting=00`, `IMS_enable=01`, `ims_operation_mode=05`, `supplement_service_domain_pref=01`. Wartość CS dla usług dodatkowych jest oparta o wcześniejszy plan i analogię do fabrycznego AT&T non-VoLTE. Semantyka zastosowana wobec każdego operatora wymaga sprawdzenia.

Generator zeruje znalezione pola zależne od AT&T, w tym statyczny adres P‑CSCF w `qp_ims_reg_config`, identyfikatory SMS i domenę `one.att.net`, pola XCAP oraz alias konferencji. W `qipcall_confrd_uri` źródłowy ładunek jest już zerowy. W pliku WFC usuwa jedną linię z PLMN EE, zachowując `static_fqdn_enabled:FALSE`. Domena z SIM/ISIM i P‑CSCF od sieci są oczekiwaną ścieżką po usunięciu danych statycznych. Sposób działania zerowych pól i zależności IMS/ePDG między AT&T i EE wymaga pomiaru. Zestaw obejmuje też większe ustawienia IMS z AT&T, których kompletna semantyka jest nieznana. Pierwszą zatwierdzoną próbę należy ograniczyć do najmniejszego podzbioru potwierdzonego odczytem A/B. Zestaw nie zawiera pozycji NV typu 1, modyfikowanych MBN, identyfikatorów, pasm ani profili policyman. [Plan 25.11](../../android-19-port/volte/modem-ims-plan.md), [plan tel1](../../tel1-20261206/volte/MODEM-PLAN.md).

**Bramka właściciela jest zamknięta.** Aktualne bajty i metoda odwracalnego zapisu dla konkretnego typu EFS nie są znane. DCI STAT potwierdzi typ zwykły lub `S_IFITM`; niektóre pozycje `S_IFITM` mogą odmówić OPEN. W takim przypadku potrzeba osobno sprawdzonego odczytu typu item file. Brak pliku w badanej przestrzeni nie upoważnia do jego utworzenia. W tej rundzie brak wykonawczego writera i restore. Po potwierdzeniu ścieżki narzędzie wykonawcze musi wymagać `--i-have-owner-approval <token>` z osobnego uzgodnienia, powiązanego ze świeżą, zweryfikowaną kopią, dokładną listą, odczytem stanu i hashem manifestu. Przy braku zgodności sumy, subskrypcji, typu, rozmiaru lub bieżącej zawartości ma przerwać przed pierwszym zapisem. Narzędzie przywracania otrzyma dziennik faktycznie zapisanych plików i odpowiadające im prywatne kopie poprzednich bajtów. Przywracanie też wymaga potwierdzenia. Plan pierwszej próby ogranicza się do istniejących plików, by wycofanie nie wymagało usuwania nowo utworzonych plików.

Gdy odwracalny zapis EFS okaże się niedostępny, IMSS SET jest możliwy do zbadania dopiero po pojawieniu się IMSS. Obecnie wynik discovery jest zerowy. Alternatywą do osobnej oceny jest PDC dla **już obecnego, fabrycznie podpisanego i zgodnego z wariantem** profilu operatora. Przed decyzją potrzebne są GET_SELECTED, LIST i potwierdzona mapa identyfikatorów. Aktywacja może zmienić pasma, rejestrację, domeny usług i oba sloty. W szczególności AT&T VoLTE jako źródło bajtów nie uzasadnia aktywacji AT&T na karcie Orange. Zmiany w MBN naruszyłyby podpis OEM. WFC ma ponadto niezależne warunki ePDG, uprawnienia operatora i gotowość Androida do połączeń po IWLAN. Sam profil modemu nie zapewnia obsługi WFC w aktualnym mostku.

## Testy offline

Polecenia uruchamia się z katalogu roboczego.

```sh
M=tel2-20261206/modem
bash "$M/tests/compile-offline.sh"
PYTHONPATH="$M/src" python3 -B "$M/tests/test_offline.py"
python3 -B "$M/src/offline.py" audit
python3 -B "$M/src/offline.py" profile | cmp - "$M/ims-candidate.json"
python3 -B "$M/src/offline.py" paths | cmp - "$M/src/efs_paths.inc"
patch -p1 --dry-run --fuzz=0 < "$M/patches/0001-modem-read-tools.patch"
```

Dwie kompilacje AArch64 w trybie offline, sześć testów Pythona, pełne tablice identyfikatorów 256 × 65 536 dla QMI i DIAG oraz odtworzenie odpowiedzi CCI dla SS/DSDS i odpowiedzi DCI obecny/nieobecny. W teście QMI opóźniona indykacja z obcym tokenem jest odrzucana, a właściwa może dotrzeć przed ACK. ELF-y importują po jednej funkcji wysyłającej w swoich torach. Dry-run łatki od v22 sprawdził wszystkie 7 plików bez fuzz. Telefon, routowanie DCI, rejestracja i jakość usług wymagają pomiaru. [Kompilacja i testy](tests/compile-offline.log), [dry-run łatki](tests/patch-dry-run.log).

## Procedura Claude'a na telefonie

### 1. Pomiar v23 przed zmianą

1. Właściciel potwierdza, który egzemplarz to Lumia. Ustawić prywatnie zmienne `L` i `I` na selektory adb Lumii i Infinixa. Przed próbą potwierdzić na ekranach zalogowanie obu SIM. Użyć dwóch własnych numerów. Podczas testów zapisywać tylko kierunek, czas, technologię i wynik. Logi surowe trzymać lokalnie z `umask 077`.
2. Najpierw QMI. Uruchomić dwukrotny odczyt po zalogowaniu SIM. Nazwy plików w poniższej procedurze nie zawierają numerów ani identyfikatorów egzemplarzy.

   ```sh
   umask 077
   M=tel2-20261206/modem
   D="$M/phone-private-$(date -u +%Y%m%dT%H%M%SZ)"
   mkdir -m 700 "$D"
   adb -s "$L" push "$M/tests/talkman-modem-read" /data/local/tmp/talkman-modem-read
   adb -s "$L" push tel1-20261206/volte/tests/talkman-qmi-ims-list /data/local/tmp/talkman-qmi-ims-list
   adb -s "$L" shell chmod 0700 /data/local/tmp/talkman-modem-read /data/local/tmp/talkman-qmi-ims-list
   for n in 1 2; do
     adb -s "$L" shell 'su 0 env LD_LIBRARY_PATH=/vendor/lib64 timeout 20 /data/local/tmp/talkman-qmi-ims-list' > "$D/services-$n.txt" 2>&1
     adb -s "$L" shell 'su 0 env LD_LIBRARY_PATH=/vendor/lib64 timeout 70 /data/local/tmp/talkman-modem-read' > "$D/pdc-dms-$n.txt" 2>&1
     if [ "$n" = 1 ]; then sleep 15; fi
   done
   adb -s "$L" shell 'getprop persist.dbg.ims_volte_enable' > "$D/ims-prop.txt"
   python3 -B "$M/src/offline.py" pdc-labels "$D/pdc-dms-2.txt" > "$D/pdc-catalogue.txt"
   ```

   Jeśli discovery podaje wiele instancji, uruchomić tę samą sondę z `--instance ID` dla instancji z pomiaru i opisać kontekst, np. 128 tylko jeśli pasuje do rzeczywistej usługi. Jeśli wariant to RM-1118, użyć dodatkowo `--dsds` i zapisać osobno wyniki SW dla sub0/sub1. Manifest 12L obecnie ma tylko slot1. Dla RM-1104 i RM-1105 podstawą jest pojedyncza SIM. Nie utożsamiać błędu dostępu z brakiem IMS, jeśli kontrolne NAS/WDS/PDC też zawodzą. Brak ACK, końcowej indykacji lub stabilnego ID pozostawić jako stan nieustalony. Etykieta katalogowa pojawi się tylko przy dokładnym dopasowaniu rozpoznanych postaci ścieżki. Identyfikator binarny pozostaje wtedy do porównania po hashu.
3. DCI tylko podczas osobnej sesji odczytowej, przy braku równoległego logowania DIAG. Zacząć od pojedynczego STAT/odczytu. Użyć `--all 19` po poprawnie odebranej, zgodnej odpowiedzi FS z próby 19. Gdy firmware nie odpowie na 19, można sprawdzić `--probe 62` osobno. Nie mieszać wyników z różnych przestrzeni. Przy odmowie dostępu zakończyć etap EFS z kodem błędu. Dotyczy to również odmowy OPEN dla `S_IFITM`. Nie zmieniać polityki SELinux, USB ani logowania.

   ```sh
   adb -s "$L" push "$M/tests/talkman-efs-read" /data/local/tmp/talkman-efs-read
   adb -s "$L" shell chmod 0700 /data/local/tmp/talkman-efs-read
   adb -s "$L" shell 'su 0 env LD_LIBRARY_PATH=/vendor/lib64 timeout 20 /data/local/tmp/talkman-efs-read --probe 19' > "$D/efs-probe19.txt" 2>&1
   # Następne dwie linie dopiero po poprawnej odpowiedzi FS dla subsystemu 19.
   adb -s "$L" shell 'su 0 env LD_LIBRARY_PATH=/vendor/lib64 timeout 180 /data/local/tmp/talkman-efs-read --all 19' > "$D/efs.txt" 2>&1
   python3 -B "$M/src/offline.py" dry-run --efs-report "$D/efs.txt" > "$D/ims-diff.txt"
   ```

4. Rejestrować technologię i zdarzenia w oznaczonych punktach. Wykonać `snapshot baseline` przed pierwszą rozmową i `snapshot baseline-after` po ostatnim SMS. Przechowywać powstałe pliki w katalogu prywatnym. Do raportu przenieść wyłącznie wymagane stany i kody.

   ```sh
   snapshot() {
     phase=$1
     adb -s "$L" shell 'dumpsys telephony.registry' > "$D/$phase-registry.txt"
     adb -s "$L" shell 'dumpsys phone' > "$D/$phase-phone.txt"
     adb -s "$L" shell 'logcat -d -b radio -v threadtime -t 800' > "$D/$phase-radio.txt"
   }
   snapshot baseline
   ```

5. Przed ewentualną zmianą zrobić serię kontrolną Lumia→Infinix i Infinix→Lumia. Wyłączyć Wi‑Fi w Lumii, zapisać LTE przed próbą, wykonać oba połączenia, odczekać 20 s po odebraniu i potwierdzić dwustronną słyszalność. Rozłączyć raz po stronie Lumii i raz po stronie Infinixa. Wysłać pojedyncze SMS w obie strony. Sprawdzić dostęp do danych LTE po rozmowach. Dodatkowo sprawdzić DTMF przy użyciu znanej automatycznej linii testowej lub odsłuchu oraz połączenie oczekujące z trzecią linią, jeśli jest dostępna. W archiwalnym raporcie dla v23 USSD działa, stan książki SIM wymaga karty z wpisami. [Raport testów v23](../../android-19-port/telephony-20261206/RAPORT.md).

### 2. Punkt zgody i kopia

**Zatrzymać się po kroku 1.** Warunkiem kolejnej rundy jest kompletna tabela dla **każdego** planowanego zapisu: warstwa i typ pliku, slot/sub, stary stan i bajty z odczytu, nowe bajty, SHA obu i ścieżka przywrócenia. Potwierdzić, która kopia i który wariant urządzenia są objęte próbą. Przy nieznanym polu pominąć je lub zawęzić próbę. Zatwierdzenie wgrania v23 nie jest zgodą na EFS ani PDC. Świeżą kopię czterech partycji wykonać w uzgodnionym oknie na niepracującym modemie, zgodnie z procedurą tel1. Zweryfikować 4/4 rozmiary i sumy lokalnie oraz względem osobnych odczytów z telefonu. Utworzyć ponadto kopie dokładnych bajtów i metadanych każdego pliku z planu. Kopia partycji z 6.12 stanowi materiał diagnostyczny do tej rundy. Przywrócenie wymaga tego samego egzemplarza i uzgodnionej mapy partycji. [Procedura kopii i przywracania tel1](../../tel1-20261206/volte/MODEM-PLAN.md).

### 3. Kryteria po przyszłej zatwierdzonej zmianie

1. Natychmiast odczytać wszystkie dotknięte pliki. Zgodność oczekiwanych rozmiarów i SHA-256 jest warunkiem restartu do testów. Pierwsza niespójność kończy serię. Po restarcie i zalogowaniu SIM powtórzyć krok 1.2 i odpowiedni odczyt z kroku 1.3. Zachować osobną serię plików. Uruchomić `snapshot post-boot` i ponowić po 15 s jako `snapshot post-boot-15s`. IMSA i IMSS powinny pojawić się na instancji obsługiwanej przez qcril. Sprawdzić w zrzucie telefonii/IMS, że slot Lumii raportuje rejestrację IMS przez LTE i dostępność MMTEL voice. Sygnały oczekiwane to technologia LTE w stanie IMS i brak powtarzanych błędów init IMSA/IMSS. Jeśli po 180 s usługi lub rejestracja pozostają niewidoczne, zapisać który etap zawiódł.
2. **VoLTE.** Wi‑Fi Lumii wyłączone. W ciągu pięciu minut od rejestracji wykonać rozmowę w każdym kierunku, po 20 s każda. Wywołać `snapshot volte-idle` przed połączeniami, `snapshot volte-mo-active` i `snapshot volte-mt-active` po 5 s odpowiedniej rozmowy oraz `snapshot volte-after` po rozłączeniu. Zapisać radio voice/data i stan sesji IMS. Sukces wymaga ścieżki połączenia IMS i LTE na Lumii w trakcie, odbioru oraz słyszalności w obie strony. Sprawdzić też odrzucenie po jednym razie w każdym kierunku. Ikona LTE i odbiór połączenia są obserwacjami pomocniczymi.
3. **SMS przez IMS.** Przy Wi‑Fi wyłączonym wysłać wiadomości z etykietami `TEL2-MO` i `TEL2-MT`. Po obu wiadomościach wywołać `snapshot ims-sms`. Potwierdzić dostarczenie i osobno transport SMS po IMS w radiu/RIL. Dla MO oczekiwany jest `RIL_REQUEST_IMS_SEND_SMS` lub odpowiadający mu wpis HAL/blob, ze skuteczną odpowiedzią i bez ponowienia CS. Dla MT potrzebne jest potwierdzenie IMS na wejściu w logu modemu/RIL. Dostarczenie bez dowodu trasy oznaczyć jako „SMS działa, transport nieustalony”. Po próbie sprawdzić ponownie LTE z IPv6 oraz 464XLAT.
4. **CSFB.** Zapamiętać stan przełącznika VoLTE, wyłączyć go w UI i poczekać na brak rejestracji IMS przy zachowanej rejestracji LTE. Wykonać po jednej rozmowie w każdym kierunku i potwierdzić zejście Lumii do dostępnego RAT CS oraz powrót do LTE po rozmowie. Użyć `snapshot csfb-active` podczas rozmowy i `snapshot csfb-after` po powrocie. Przywrócić przełącznik. Gdy UI nie daje sterowania funkcją lub operator nie zapewnia dostępnej warstwy CS, oznaczyć próbę jako zablokowaną. Użyć tylko połączeń testowych z Infinixem.
5. **WFC.** Jeżeli operator udostępnia WFC i Android pokazuje przełącznik, zapamiętać jego stan. Włączyć WFC, włączyć tryb samolotowy i ręcznie włączyć Wi‑Fi w Lumii. Sprawdzić dostęp sieciowy, stan ePDG i rejestrację `IWLAN`. Wykonać `snapshot wfc-registered` i `snapshot wfc-active` podczas rozmowy. Wykonać po jednym połączeniu w każdym kierunku po 20 s, potwierdzić status głosu IMS i odsłuch. Wyłączyć tryb samolotowy i przywrócić przełącznik WFC oraz Wi‑Fi do stanu wyjściowego. Brak przełącznika, ePDG lub rejestracji IWLAN raportować oddzielnie. Trasy z LTE i IWLAN rozróżniać na podstawie stanu rejestracji i toru rozmowy.

### 4. Wycofanie

Przerwać próbę przy utracie SIM, rejestracji LTE, głosu CS, SMS, stabilności radia lub niespójności readback. Zapisać, które pozycje rzeczywiście zapisano. Po potwierdzeniu właściciela przywrócić poprzednie bajty **tylko tych pozycji**, z ich kopii plikowej, w odwrotnej kolejności. Zweryfikować SHA-256 odczytanych wartości, uruchomić ponownie i wykonać kroki 1.2 i 1.4. Jeśli kiedyś testowano PDC, odtworzyć odrębnie wcześniej zatwierdzony stan active/pending dla właściwego profilu i slotu. Jeśli normalny odczyt EFS jest niedostępny, odejść od testu i uzgodnić ratunkowe przywrócenie z TWRP po weryfikacji mapy i zgodności czterech własnych obrazów. Po próbach usunąć tymczasowe binaria z `/data/local/tmp` poleceniem `adb -s "$L" shell rm -f /data/local/tmp/talkman-modem-read /data/local/tmp/talkman-efs-read`. Starszą sondę tel1 pozostawić do dalszych odczytów.

## Pochodzenie

| Materiał | Wykorzystanie |
|---|---|
| [Sonda tel1](../../tel1-20261206/volte/src/diagnostyka/talkman-qmi-ims-list.c) i [lokalne nagłówki Qualcomm](../../android-19/device/msft/talkman/telephony/include/qmi_cci.h) | Wzorzec uruchomienia AArch64, odkrywanie QCCI i deklaracje zgodne z ABI. |
| Fabryczne `libqmi_cci.so`, `libqmiservices.so`, `libril-qc-qmi-1.so`, `libdiag.so` | Zweryfikowane eksporty, wersje IDL i deskryptory TLV. Narzędzia linkują do bibliotek już obecnych w ROM. |
| [Parser `mbn_items.py`](../../android-19-port/volte/mbn_items.py), [plan 25.11](../../android-19-port/volte/modem-ims-plan.md), [lokalne firmware](../../local-resources/extracted/modem-firmware/image/modem_pr/mcfg/configs/) | Odczyt fabrycznych MBN i generowanie listy. |
| P1sec/QCSuper, lokalne archiwum `archiwum/telefonia/sim-activation-20261101/QCSuper` | Referencja formatów EFS2 z `protocol/efs2.py`, `modules/efs_shell_commands/get.py` i `stat.py`. Kod C jest własną implementacją. |
| Jądro Talkman `diagchar_core.c`, `diag_dci.c` | Maska zwykłego DIAG, osobny transport DCI i weryfikacja ABI. |
