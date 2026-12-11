# VoLTE na Lumii 950 (12L): analiza, 25.11.2026

Wniosek: **w obecnych zasadach (bez zmian w konfiguracji modemu) VoLTE nie może działać**, niezależnie od zmian w ROM-ie. Do VoLTE potrzebne są trzy rzeczy. Brakuje wszystkich trzech.

| Warunek | Stan | Dowód |
| --- | --- | --- |
| **1. Modem z konfiguracją IMS dla operatora** | **brak** | Karta to 26003 (Orange Polska). W obrazie modemu (`local-resources/extracted/modem-firmware/.../mcfg_sw`) nie ma MBN dla żadnego polskiego operatora, więc dla Orange zostaje ogólny `common/row/gen_3gpp`. Ten MBN nie ma ani jednego wpisu IMS (`IMS_enable`, `ims_operation_mode`, `qipcall_*`): 3 dopasowania „ims”, wszystkie z reguł IMSI. MBN z VoLTE (EE, AT&T VoLTE) mają po 48 wpisów IMS. Bez nich modem nie uruchomi IMS. |
| **2. Aplikacja IMS (most telefonia ↔ demony IMS)** | **brak** | Vendor pochodzi z Nexusa 5X (bullhead 8.1.0 OPM3.171019.014). Z `vendor/app/ims` zostały tylko dowiązania `lib/arm64/*.so`, a `ims.apk` usunięto już w oryginalnym porcie; nie ma go nigdzie w projekcie. Biblioteki `lib-imsvt`, `libimsmedia_jni` i `libimscamera_jni` nikt nie ładuje (sprawdzone po napisach we wszystkich plikach vendor i system). Demony `imsqmidaemon`, `imsdatadaemon` i `ims_rtp_daemon` oraz biblioteki stosu SIP są w vendor. |
| **3. Zgodność aplikacji IMS z Androidem 12** | **wymaga przeróbki** | `ims.apk` z 8.1 używa API ImsService z Oreo. 12L ma warstwę zgodności (`ImsServiceControllerCompat`, `android.telephony.ims.compat.*`), ale aplikacja z Oreo dziedziczy po klasach, które w P przeniesiono do `compat`. Trzeba by przepisać odwołania w kodzie smali i sprawdzić to na telefonie. |
| **4. Operator** | nieznane | Orange włącza VoLTE dla wybranych urządzeń (po IMEI/TAC). Lumia 950 i Nexus 5X raczej nie są na tej liście, nawet przy działającym stosie. |

## Uzupełnienie z 25.11 (po prośbie o VoLTE dla polskich operatorów)

- **Architektura IMS: SIP po stronie Androida.**
  - Biblioteki `lib-ims*` w vendor mają `INVITE` 70×, `REGISTER` 58× i `3gpp-service.ims.icsi.mmtel`.
  - Modem (`MPSS.BO.2.5.C4.3-00024`) ma tylko warstwę danych i mediów IMS (`qpDcm`, `qpCall`, `DPL_M…IMS_APP`, `qipcall` 452×), bez literału `SIP/2.0`.
  - Dlatego `ims.apk` jest konieczny.
- **MBN-y są podpisane przez producenta.**
  - Segment skrótów 0x1960 B zawiera podpis i łańcuch certyfikatów (13 struktur ASN.1).
  - Pola certyfikatu: `OEM_ID 0031`, `HW_ID 009690E1` (MSM8992), `MODEL_ID 1006`, `SW_ID 2`, `SHA256`.
  - SHA-256 segmentu danych jest w tabeli skrótów.
  - **Zmieniony („polski”) MBN nie przejdzie weryfikacji.** Możliwe są tylko oryginalne MBN-y albo bezpośredni zapis ustawień IMS do EFS modemu.
- **ROM, zrobione:**
  - CarrierConfig: VoLTE dozwolone dla 260-01 Plus, 260-02 T-Mobile, 260-03 Orange, 260-05 Orange, 260-06 Play i 260-34 NetWorkS!; MVNO dziedziczą przez MNC;
  - VT i WFC wyłączone;
  - przełącznik urządzenia (`config_device_volte_available`) zostaje wyłączony do czasu `ims.apk`. Test: `persist.dbg.volte_avail_ovr=1`.
  - APN `ims` dla tych operatorów jest w bazie Lineage.

## Zrobione 25.11 po zgodzie właściciela (pobranie obrazu i przygotowanie modemu)

- **Źródło `ims.apk`:** obraz fabryczny Nexusa 5X `bullhead-opm3.171019.014-factory-79f53247.zip` z dl.google.com.
  - Warunki Google zaakceptowane za zgodą właściciela.
  - SHA-256 zgodny ze stroną: `79f53247…3926f29`.
  - `ims.apk` (SHA-256 `528f9d91…`, `org.codeaurora.ims`) wyjęty z `vendor/app/ims`.
- **Przeróbka pod 12L (Codex):** `device/msft/talkman/ims/port_ims_apk.py` (powtarzalny, wynik identyczny bajt w bajt).
  - Przeniesione klasy `com.android.ims.*` → `android.telephony.ims.*`.
  - 459 odwołań OK, 82 poprawione, 0 nierozwiązanych, 9 dopisanych metod z nowszych interfejsów.
  - VT wyłączone, bo JNI wideo z Oreo potrzebuje nieistniejącego konstruktora `Surface`.
  - Raport: `ims/port-report.md`.
- **Most `TalkmanImsBridge`:** usługa compat `android.telephony.ims.compat.ImsService` (MMTEL) w procesie telefonu.
  - Przekazuje wywołania do starej usługi `ims`, którą rejestruje `org.codeaurora.ims`.
  - Czeka na nią i ponawia, a po śmierci bindera łączy się od nowa.
  - Nakładka `config_ims_mmtel_package`, `config_device_volte_available=true`.
- **Modem:** narzędzie `mbn_items.py` i plan `modem-ims-plan.md`. Profil ogólny powstaje na bazie AT&T VoLTE, bez danych AT&T, z domeną z karty.
- **Tożsamość:** telefon nie podszywa się pod inne urządzenie. IMEI i model zostają prawdziwe.

## Możliwe drogi (każda wymaga decyzji właściciela)

1. **Zostawić jak jest.** Rozmowy przez 2G/3G (CSFB), dane w LTE/LTE+. Zero ryzyka. **Polecam.**
2. **Tylko strona ROM-u, jako przygotowanie:**
   - pobranie obrazu fabrycznego Nexusa 5X (bullhead OPM3.171019.014, ok. 1 GB, dl.google.com; wymaga zgody na pobranie) i wyjęcie `ims.apk`;
   - przeróbka pod API compat (Codex);
   - włączenie demonów, nakładek i CarrierConfig.
   - Bez punktu 1 tabeli VoLTE i tak się nie zarejestruje. Wartość: tylko test, że aplikacja wstaje na 12L.
3. **Pełna próba:** droga 2 plus własny MBN dla Orange z IMS (np. na wzór EE) załadowany do modemu.
   - **Łamie obecną zasadę „nie zmieniać NV/EFS/mcfg modemu”.** Wymaga osobnej zgody, kopii EFS (modemst1/2, fsg) i planu wycofania.
   - Ryzyko utraty radia, a operator i tak może odrzucić urządzenie.

## Stan w ROM-ie (bez zmian)

- `system.prop`: `persist.dbg.volte_avail_ovr=0` i pozostałe przełączniki nadpisań IMS wyłączone.
- Nakładki i CarrierConfig: VoLTE, VT i WFC `false`.
- Demony IMS działają jak w 18.1: `imsqmidaemon` w klasie `main`, `imsdatadaemon` po `sys.ims.QMI_DAEMON_STATUS=1`.
