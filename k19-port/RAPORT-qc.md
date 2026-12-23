# Quick Charge 2.0 (HVDCP, 9 V) dla talkmana

**Zamknięte:** 9 V porzucone decyzją właściciela. Dalszy ciąg w `RAPORT-ladowanie.md`, który poprawia też zdanie o „7,5 W na wejściu”. Punkty 3-5 niżej nie zostały zrobione.

Gałąź `k19-qc` (worktree `work/k19-port/qc`), bez pushu. Telefonu nie było: wszystko offline, nic nie jest sprawdzone na sprzęcie.

## Stan

- [x] 1. Co robił Windows
- [x] 2. Dlaczego HVDCP i APSD są u nas wyłączone i co zmienia włączenie
- [ ] 3. Wariant włączany w czasie działania
- [ ] 4. Testy na hoście, build, DTB
- [ ] 5. Procedura testu na telefonie

## 1. Windows na talkmanie nie używał 9 V

**Sterownik baterii Lumii 950 sam zapisuje w PMI8994 „HVDCP wyłączone, adapter 5 V”.** Kod dla 9 V jest w tym samym pliku, ale należy do innego wariantu sprzętowego. To jest wynik analizy statycznej; na działającym Windowsie nie zmierzono napięcia.

### Dowód

| Krok | Gdzie | Co widać |
|---|---|---|
| Wariant platformy = 1 | DSDT talkmana, `Device PMBT`, `Method BMNR` | `Package {One, Zero, One, Zero}`, pierwsze pole to typ platformy |
| Wybór kodu po typie | `qcbattmngr8994.sys` `FUN_0040eb44` | typ 1 -> `FUN_0041436c` / `FUN_00416848`; typ 4 -> `FUN_0041b51c` / `FUN_0041c6f8`; w rejestrze WDF brak `SelectPlatform`, więc nic typu nie nadpisuje |
| Start, typ 1 | `0x41465a`: `movs r2,#0; movs r1,#5; bl FUN_0040e438` | napięcie 5, flaga HVDCP 0 |
| W pracy, ładowarka HVDCP, typ 1 | `0x4168a0` i `0x4168ae`: oba progi dają `movs r2,#5`; `0x4168d0`: `movs r2,#0` | zawsze 5, flaga 0 |
| Dla porównania typ 4 | `0x41b652`: `movs r2,#1; movs r1,#9` i `0x41c780`: `movs r2,#1` | 9 V i HVDCP włączone |
| Przekazanie do PMIC | IOCTL `0x801b0ff8` = `PM_CHARGER_CONFIG_HVDCP_VOLTAGE`, bufor `{1, napięcie, flaga}`; poza `qcbattmngr` żaden ze sprawdzonych sterowników go nie wysyła | |
| Co ląduje w rejestrze | `qcpmic8994.sys`, vtable PMI8994 `0x42efd4`, pozycja `+0x70` = `0x42298c` | rejestr `0x13F4` (CHGPTH_CFG), maska `0x38`; bit 3 = flaga (HVDCP_EN), bit 4 = indeks z tabeli {5, 9} |

Dla talkmana wychodzi `0x13F4[5:3] = 000`: HVDCP_EN = 0, wybór 5 V. To ten sam bit, który nasz sterownik zeruje dzięki `qcom,disable-hvdcp` (`HVDCP_EN_BIT BIT(3)`).

Pozostałe ślady są zgodne:

- `qcusbfnss8994` (USB od strony SoC): w rejestrze `Services\USBFN\Parameters` jest `HVDCP=0`; przy zerze `FUN_00409290` nie zaczyna żadnej negocjacji na PHY.
- `PmicChargerApp.cfg` (UEFI, tryb ładowania przy wyłączonym telefonie): brak wpisów o HVDCP w przejrzanej części pliku.
- Windows włącza w PMI8994 **APSD** (BC1.2): IOCTL `0x801b0fdc` -> `0x13F5` bit 0 = 1, w obu wariantach. Filtr USB pyta też PMIC o wynik detekcji HVDCP (`0x801c0fa4`, rejestr `0x130C`). Przy HVDCP_EN = 0 ten wynik powinien być zawsze pusty (wniosek z opisu bitu w naszym sterowniku, nie z pomiaru).

### Prądy, napięcia, progi w Windows

| Wielkość | Wartość | Źródło |
|---|---|---|
| Prąd wejściowy dla ładowarki zgłoszonej jako HVDCP | 1500 mA | DSDT `PMBT.BPCH = {0x05DC, 0x05DC}`; `FUN_004034ec` zapisuje do `+0x9a4`, `FUN_004055e8` (typ 4 zdarzenia) przepisuje do limitu wejścia po GUID `{6265AAB8-...}` |
| Prąd wejściowy dla ładowarki iWall | 1500 mA | jak wyżej, druga wartość `BPCH` |
| USB / Type-C | tyle, ile zgłosi stos USB (przy Type-C 3 A: 3000 mA) | `FUN_004055e8`; `Force3ACharge=0`, więc bez wymuszania |
| Napięcie adaptera | 5 V | tabela wyżej |
| Prąd baterii, maks. | 3000 mA | rejestr `qcbattmngr\BatteryChargingTable1\MaxBatteryCurrent` |
| Ładowanie schodkowe | 2500 mA do 4220 mV, potem 1600 mA do 4400 mV, koniec 1600 mA | rejestr `StepCharging` |
| Napięcie w strefie normalnej | 4200 mV (`MaxBatteryVoltage`), strefy 4300 / 4250 mV | `BatteryChargingTable1` |
| Strefy temperatury | granice 16 C i 48 C, histereza 4 C | `TempZone1=16`, `TempZone3=48`, `TempHyst=4` |
| Poza strefą normalną (JEITA) | 500 mA, maks. 900 mA, 4100 mV | rejestr `Jeita` |
| Zakres ładowania | 0 C do 60 C (`SafeMinTemp`, `SafeMaxTemp`); praca -20..75 C | `BatteryChargingTable1` |
| Ekran włączony | brak zależności: żaden z 9 przejrzanych sterowników ładowania i USB nie rejestruje `PoRegisterPowerSettingCallback` ani nie ma GUID stanu ekranu | import i przeszukanie plików |
| Progi termiczne obudowy dla HVDCP | brak wpisów `HvdcpVltgReducePerc/IncreasePerc`; w `Thermal` jest tylko `IwlcMax=700` | rejestr |

### Co z tego jest u nas realne

- **5 V / 3 A przez Type-C** to to, co robił Windows i ładowarka z zestawu. Obsługuje to port USB-C (`k19-usbc`, limit dziś 1500 mA z `max_input_ma`); to osobna sprawa od tego zlecenia.
- **9 V przez QC 2.0 jest w całości poza tym, co robił Windows** (NIE 1:1 z Windows). Układ PMI8994 to potrafi, ale nic nie dowodzi, że płyta talkmana jest do 9 V zaprojektowana: nie ma schematu, a producent w sterowniku tego modelu 9 V nie włącza. To ryzyko sprzętowe, którego nie da się usunąć offline.
- Ładowanie baterii nie zyska na 9 V tyle, ile sugeruje nazwa: prąd baterii i tak ogranicza DT (2600 mA, ok. 11 W), a dziś ładowarka sieciowa daje na wejściu do 7,5 W (5 V x 1,5 A, `DWC3_IDEV_CHG_MAX`).
- Jeżeli 9 V, to z limitami Windows dla tej ładowarki: **wejście nie więcej niż 1500 mA**.

## 2. Dlaczego HVDCP i APSD są wyłączone i co zmienia włączenie

### Historia

`qcom,disable-apsd` i `qcom,disable-hvdcp` są w `dts/mmo/common/charger.dtsi` od pierwszego drzewa MMO (`4042ac3f974`, 12.04.2025, sonic011gamer). Commit nie podaje powodu; w raportach projektu nie znalazłem żadnej usterki, która by za tym stała. **Powodu nie da się udowodnić.** Widać natomiast, z czym flagi są spójne:

- wykrywanie BC1.2 robi u nas SoC (`qcom,internal-chg-detect` w węźle dwc3), więc APSD w PMIC byłoby drugim detektorem na tych samych D+/D-;
- Windows też trzyma HVDCP wyłączone (sekcja 1).

### Dlaczego nie wystarczy usunąć flag z DT

| Skutek | Miejsce |
|---|---|
| Zmiana `.dts` nie trafia do obrazu (`TALKMAN_COMPAT_DTBS=1`), trzeba by przerabiać przypięty DTB, a opcji nie dałoby się włączać w locie | `dts/mmo/compat` |
| APSD rusza przy każdym podłączeniu, także do komputera, równolegle z detekcją w dwc3 | `smbchg_hw_init`, `usbin_uv_handler` |
| Ładowarka zaczyna nadpisywać typ zasilacza w `usb_psy` | `handle_usb_insertion` / `_removal` (`!disable_apsd`) |
| PMIC sam prosi o 9 V, bez żadnego warunku temperatury poza sprzętowym JEITA | bit `HVDCP_EN` |
| Typ `USB_HVDCP` daje w dwc3 limit 1800 mA, więcej niż Windows (1500 mA) | `hvdcp_max_current` |
| Wyłączenie boostu OTG ponownie włącza `HVDCP_EN` | `smbchg_external_otg_regulator_disable` |

### Wybrana droga: negocjacja z PHY w SoC, PMIC bez zmian

Sterownik `qcusbfnss8994.sys` (ten sam SoC, te same rejestry `QSCRATCH` pod `0xf8800`) umie QC 2.0 z PHY SoC; na talkmanie jest to wyłączone wartością `HVDCP=0`. D+/D- z gniazda na pewno dochodzą do PHY SoC (działa USB), a czy dochodzą do PMI8994, nie wiemy. Sekwencja:

| Krok | Rejestr | `qcusbfnss8994` |
|---|---|---|
| źródło napięcia na D+, komparator na D- | `CHARGING_DET_CTRL` (`0xf8818`) bity 4 i 5, bit 2 = 0 | `FUN_00409290` |
| czekaj, aż ładowarka rozewrze zwarcie D+/D- | `CHARGING_DET_OUTPUT` (`0xf881c`) bit 0 -> 0, do 10 x 100 ms | `FUN_00409290` |
| 9 V: D+ do 3,3 V, D- na 0,6 V | `QSCRATCH_CTRL` (`0xf8804`) niskie 10 bitów = `0x189`, potem `CHARGING_DET_CTRL` bity 4 i 2 | `FUN_004091d0` |

Flagi `disable-apsd` i `disable-hvdcp` zostają, `0x13F4[5:3]` zostaje jak w Windows. Powrót do 5 V to wyzerowanie dwóch rejestrów SoC (D+ spada poniżej progu, ładowarka wraca do 5 V); to samo dzieje się przy resecie telefonu.

Znaczenia poszczególnych bitów wartości `0x189` nie mam z dokumentacji. Wartość i kolejność są przepisane ze sterownika Windows.

### Port USB-C (uc120, tryby 0-4)

- Telefon nigdy nie wystawia 9 V: boost OTG daje 5 V, a 9 V może przyjść tylko z zewnętrznej ładowarki, gdy jesteśmy odbiornikiem. Przed każdym włączeniem boostu i przed przejściem w hosta sesja QC jest zrywana.
- QC używa D+/D-, a CC i PD idą po liniach CC, więc elektrycznie się nie mieszają. Specyfikacje zabraniają jednak zmiany napięcia przez D+/D-, gdy partner ogłasza 1,5 A / 3 A na CC albo jest kontrakt PD. W takim przypadku QC nie startuje.
- W trybach 0 i 1 `uc120` nie czyta Rp, więc ładowarki C-C nie da się rozpoznać. Ładowarka bez QC i tak nie przejdzie testu zwarcia i rozwarcia D+/D-.
- Komputer: QC startuje tylko dla typu DCP z dwc3. Gdy dwc3 pomyli port z DCP (upływ czasu DCD), test zwarcia D+/D- odrzuca port z danymi, bo ma on osobne rezystory na D+ i D-.

## 3. Wariant włączany w czasie działania

### Założenia

| Cecha | Wartość | Skąd |
|---|---|---|
| Włączenie | `/sys/module/qpnp_smbcharger/parameters/hvdcp`, domyślnie `N`, nie przetrwa restartu | zlecenie |
| Prąd wejściowy przy QC | najwyżej 1500 mA | Windows, `BPCH` |
| Prąd baterii przy QC | najwyżej 2500 mA | Windows `StepCharging`, poniżej naszych 2600 mA |
| Start: temperatura baterii | 16,0 do 40,0 C | 16 C to strefa normalna Windows; 40 C z zapasem (NIE 1:1) |
| W trakcie: temperatura baterii | poniżej 45,0 C, co najmniej 16,0 C, żadnej flagi JEITA | 45 C = nasza strefa ciepła |
| Obudowa (`msm_therm`) | start poniżej 40 C, stop od 45 C | NIE 1:1, Windows nie ma progu |
| Napięcie baterii | poniżej 4,20 V | 4,22 V kończy pierwszy schodek Windows; dalej 9 V nic nie daje |
| Napięcie USBIN przy 9 V | 8,0 do 9,6 V | NIE 1:1 |
| Ekran | bez znaczenia | Windows |
| Po przerwaniu | zostaje 5 V do odpięcia | NIE 1:1 |
| Po przepięciu albo nieudanym wejściu w 9 V | zostaje 5 V do wyłączenia i włączenia opcji | NIE 1:1, żeby nie było pętli |
| Gdy VBUS nie wraca poniżej 5,5 V | wejście USB zawieszone do odpięcia | NIE 1:1 |
| Czuwanie | telefon nie usypia, dopóki jest 9 V | NIE 1:1, inaczej nikt nie pilnuje temperatury |

Cały wariant 9 V jest NIE 1:1 z Windows.
