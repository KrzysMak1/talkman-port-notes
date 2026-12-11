# Modem: ustawienia IMS dla dowolnego operatora (plan, nic nie zapisano)

Właściciel zgodził się 25.11.2026 na przygotowanie zmiany w modemie. Sam zapis do modemu wymaga osobnego potwierdzenia na telefonie, po kopii partycji. To jedyny wyjątek od zasady „nie zmieniać NV/EFS/mcfg modemu”.

## Co wiadomo (offline, `mbn_items.py`)

- **MBN-y w modemie Lumii są podpisane przez producenta** (`OEM_ID 0031`, `HW_ID 009690E1`, `MODEL_ID 1006`), więc zmienionego MBN-u modem nie przyjmie. Ustawienia IMS można więc tylko zapisać bezpośrednio do EFS modemu jako pliki `/nv/item_files/...`.
- **Format pozycji MCFG** (rozkodowany z bajtów):
  - nagłówek 16 B, potem rekord wersji (id `0x1383`);
  - pozycje: `u32 długość, u8 typ, u8 atrybuty, u16 zero`;
  - typ 1 = NV (`u16 id, u16 rozmiar, dane`), typ 2 = plik EFS (TLV: 1 = ścieżka, 2 = dane).
  - Pierwszy bajt danych `0x07` to najpewniej maska subskrypcji (wszystkie SIM). **Do potwierdzenia odczytem z telefonu przed jakimkolwiek zapisem.**
- **MBN dla Orange (`row/gen_3gpp`)** ma 4 pozycje i 0 ustawień IMS.
- **EE (`eu/ee/consumer`):** 45 pozycji IMS, ale `voice_domain_pref = 0` (rozmowy tylko w CS), więc w praktyce tylko połączenia przez Wi-Fi.
- **AT&T (`na/att/volte`):** prawdziwe VoLTE. `voice_domain_pref = 3` (IMS preferowane), `ims_operation_mode = 5`, `IMS_enable = 1`, SMS i usługi dodatkowe przez IMS.
- **Dane zależne od operatora** (do usunięcia albo wyzerowania w profilu ogólnym):
  - `qp_ims_voip_config` (adres serwera konferencji);
  - `qp_ims_sms_config` (domena SMS operatora);
  - `qp_ims_ut_config` (XCAP/`simservs`);
  - `qipcall_confrd_uri`;
  - reszta to parametry 3GPP (timery, kodeki AMR/AMR-WB, QoS, preconditions).
- **Domena IMS:** bez wpisanej domeny stos IMS bierze ją z karty, z ISIM albo z IMSI (`ims.mncXXX.mccYYY.3gppnetwork.org`). Adres P-CSCF podaje sieć przy połączeniu z APN `ims`. Tak działa każdy operator zgodny z 3GPP.

## Profil ogólny (do wygenerowania narzędziem, nie ręcznie)

- **Podstawa:** pozycje IMS i domeny głosu z `na/att/volte`.
- **Zmiany:**
  - pola z punktu „Dane zależne od operatora” wyzerowane, czyli domena z karty i P-CSCF z sieci;
  - `voice_domain_pref = 3`, `sms_domain_pref = 1`;
  - `supplement_service_domain_pref` = CS (bez XCAP, bo dostęp do XCAP zależy od operatora).
- **Bez zmian:**
  - tabela pasm i RAT (`/sd/rat_acq_order`), `policyman`;
  - IMEI i inne identyfikatory urządzenia. **Telefon przedstawia się sieci jako to, czym jest.**

## Rozmowy przez Wi-Fi (WFC / VoWiFi), dodane 25.11

- **Modem ma własnego klienta ePDG** (S2b, IKEv2, IPsec w modemie: `ds_iwlan_s2b_*`, 252 napisy iWLAN).
  - Android przekazuje pakiety Wi-Fi do modemu przez odwrócone interfejsy `r_rmnet_data*`.
  - `netmgrd` ma `iwlan_enable 1` i reguły mangle/TEE.
  - Jądro ma TEE, mangle, raw i `RMNET_NETLINK_NEW_VND_WITH_PREFIX`.
- **Pozycje WFC z MBN-u EE** (profil EE jest właśnie profilem WFC):
  - `/data/iwlan_s2b_config.txt`;
  - `qp_ims_wifi_config`, `ims_rat_ho_config`, `/efsprofiles/imshandoverconfig` (progi przełączania LTE↔Wi-Fi);
  - `wlan_offload_config`, `mmode/wifi_config`, `iwlan_s2b_mtu_val`.
- **`iwlan_s2b_config.txt` EE** ma `static_fqdn_enabled:FALSE`, więc adres ePDG pochodzi z karty: `epdg.epc.mncXXX.mccYYY.pub.3gppnetwork.org`, standard 3GPP.
  - Jedyna dana EE to `epdg_plmn_list:23433,23430`; w profilu ogólnym zostaje usunięta.
  - IKEv2 (DPD 120 s, NAT-T 60 s, rekey 3000/3600 s) zostaje bez zmian.
- **Profil ogólny = VoLTE (AT&T bez danych AT&T) + pozycje WFC z EE bez listy PLMN EE.**
- **Rozmowy wideo (VT)** nie potrzebują osobnych ustawień w modemie poza IMS. Konfiguracja wideo jest w `qp_ims_vt_4G_media_capability` (do porównania EE i AT&T przy generowaniu profilu).

## Kolejność na telefonie (każdy krok z osobną zgodą)

1. **Tylko odczyt.** Port DIAG (USB `diag,adb`), odczyt bieżących plików IMS w EFS i aktywnej konfiguracji MCFG. To potwierdzi znaczenie bajtu `0x07` i pokaże, czy modem ma już jakieś ustawienia IMS.
2. **Kopia:** partycje `modemst1`, `modemst2`, `fsg`, `fsc` (EFS modemu), surowo z SHA-256, oraz kopia każdego pliku EFS, który zmienimy.
3. **Zapis** profilu ogólnego (tylko `/nv/item_files/ims/*` i trzy pliki `mmode/*_domain_pref`), restart modemu.
4. **Test:**
   - logcat `org.codeaurora.ims`, `ImsResolver`, `imsqmidaemon`, `imsdatadaemon`;
   - rejestracja IMS w ustawieniach (status „IMS registration”);
   - rozmowa, która zostaje w LTE.
5. **Wycofanie:** zapis z powrotem kopii plików EFS z kroku 2. W razie utraty radia: przywrócenie `modemst1`, `modemst2` i `fsg` z TWRP metodą `exec-in` → `dd`, tak jak w `flash-day/rollback_12l.py`.

## Narzędzia (do napisania, Codex)

- `mbn_items.py` (jest): odczyt pozycji MBN.
- `make_ims_profile.py`: tworzy profil ogólny z MBN AT&T, z listą zmian i SHA-256.
- `diag_efs.py`: klient EFS2 przez DIAG (odczyt, kopia i zapis plików EFS) z portu szeregowego USB. Domyślnie tylko odczyt; zapis wymaga przełącznika i pliku kopii.
