# Ładowanie talkmana jak w Windows

**Stan 23.12.2026: na telefonie od 14:15.** Progi odczytane z rejestrów ładowarki zgadzają się z planem. Niesprawdzone: pełny cykl, ładowarka sieciowa, strefy zimna i ciepła. Reszta raportu opisuje stan sprzed wgrania.

Gałąź `k19-qc` (worktree `work/k19-port/qc`), bez pushu. Zawiera scalone `k19-usbc` (`2c474e2ac78`) i `k19-poprawki` (`7d3514828c3`). **Nic nie jest sprawdzone na telefonie.** 9 V (QC 2.0) porzucone, ustalenia o Windows są w `RAPORT-qc.md`.

## Tabela

„Dziś” to scalone `k19-usbc` + `k19-poprawki` przed tą pracą, odczytane z kodu i DTB, nie zmierzone. Progi temperatury z DT trafiają do sprzętu (poprawka po recenzji, niżej).

| Wielkość | Windows | Dziś | Po zmianie (domyślnie) |
|---|---|---|---|
| Wejście, ładowarka sieciowa (DCP) | 1500 mA | AICL startuje od 3000 mA | **najwyżej 1500 mA** |
| Wejście, USB-C Rp 3 A | 3000 mA | jak DCP (`uc120` sam daje najwyżej 1500) | 1500 mA; 3000 mA tylko z `usb_3a=1` i `uc120 max_input_ma=3000` |
| Wejście, USB-C Rp 1,5 A | 1500 mA | 1500 mA | 1500 mA |
| Wejście, komputer | tyle, ile zgłosi stos USB | bez zmian | bez zmian |
| HVDCP / APSD w PMIC | wyłączone / włączone | wyłączone / wyłączone | wyłączone / wyłączone |
| Prąd baterii, strefa normalna | 2500 mA do 4220 mV, potem 1600 mA | 2600 mA w DT, w rejestrze 2500 mA | **jak Windows** |
| Napięcie końcowe | 4400 mV (schodek 2) | 4400 mV | 4400 mV, nie podniesione |
| Prąd zakończenia | `iTerm` 200 mA (użyty w procentach baterii) | 100 mA (fuel gauge) | bez zmian: 100 mA |
| Licznik bezpieczeństwa ładowania | nie ustalono | 768 min w DTB wydania | **wyłączony** (jak w `charger.dtsi`), twardy stop JEITA włączony jawnie |
| Doładowanie po pełnym | do 4200 mV | do 4400 mV, próg 200 mV | bez zmian (luka, niżej) |
| Strefa chłodna | poniżej 16 C, 500 mA, 4100 mV, histereza 4 C | poniżej 15 C, 500 mA, napięcie z profilu | **do 16 C włącznie, powrót od 20 C, 500 mA, 4100 mV** |
| Strefa ciepła | od 48 C, 500 mA, 4100 mV | od 45 C, 500 mA, ok. 4,1 V (kompensacja sprzętowa od napięcia z profilu) | od 45 C (48 C z `warm_48=1`), powrót 4 C niżej, 500 mA; **napięcie może wyjść ok. 3,84 V** (ryzyko 7) |
| Stop, zimno | 0 C, powrót 4 C | 0 C, powrót od razu | **0 C, powrót od 4 C** |
| Stop, gorąco | 60 C | 55 C, powrót po zejściu flagi ciepła (ok. 45 C) | bez zmian (zatrzask sterownika) |
| Brak odczytu temperatury | nie ustalono | jak strefa normalna | 500 mA, 4100 mV (NIE 1:1) |
| Obudowa (`msm_therm`) | brak progu | tylko tłumienie z thermal-engine | to samo; 3 A dodatkowo poniżej 45 C (NIE 1:1) |
| Czuwanie z ładowarką | nie ustalono | przerwania sprzętowe | odczyt po każdym wybudzeniu; budzik RTC co 60 s tylko powyżej 900 mA wejścia lub z DC (NIE 1:1) |

## Ustalenia

### Napięcie baterii

- Windows ma trzy tabele: `BatteryChargingTable1` (4200 mV, strefy 4300 / 4250), `Jeita` (4100 mV poza strefą normalną) i `StepCharging` (4220 / 4400 mV).
- Dla wariantu talkmana (typ 1) `FUN_00414754` bierze wartości strefy z `Jeita`, a w strefie normalnej (`WorkJeitaZone=2`) nadpisuje je schodkami. W strefie normalnej obowiązuje więc 4220, potem 4400 mV. To wynik analizy statycznej.
- BV-T5E: profil `microsoft_bvt5e_3000mah` ma 4400 mV i nasze jądro już dziś tyle ustawia. Napięcia nie podniosłem.

### Wejście

- PMI8994 i AICL pozwalają na 3000 mA, `dwc3` przepuszcza limit z CC (`cc_power_max`), DTB nie wymaga zmian. Ograniczał tylko sufit `uc120` (1500).
- `smbchg_wait_first_aicl_done` dla DCP ustawiał 3000 mA i zostawiał resztę AICL, także dla zwykłej ładowarki. W `RAPORT-qc.md` napisałem, że dziś wejście to 7,5 W. To było błędne.
- Windows nie tnie prądu z CC procentowo ani do 1500 mA (`FUN_004055e8`, `Force3ACharge=0`). Arbitrażu w `CAD.sys` nie przeanalizowałem.

### APSD zostaje wyłączone

BC1.2 robi u nas SoC (`dwc3`). APSD w PMIC byłoby drugim detektorem na tych samych D+/D-, a sterownik ładowarki zacząłby wtedy nadpisywać typ i obecność w `usb_psy`, którymi zarządza `dwc3`. Offline nie da się wykazać, że to nie psuje wykrywania portu. Powodu pierwotnego wyłączenia (pierwsze drzewo MMO) nie ma w historii.

### Progi JEITA z DT trafiają do sprzętu (sprostowanie)

Wcześniejsza wersja tego raportu twierdziła odwrotnie i było to błędne. `delayed_init_work` w `qpnp-fg` planuje `update_jeita_setting`, który zapisuje wszystkie cztery progi z DT do SRAM `0x454` około sekundę po `probe`. Skutki:

- `47e0e6846ba` (cool 15 C, cold 0 C) działa. Zdanie, że prawdopodobnie nie działa, wycofuję.
- Sprzętowe flagi i zatrzymania w zimnie i gorącu działają także w czuwaniu.
- Uzasadnienie w commicie `69d61fffa2c` było błędne; sprostowanie jest w commicie `8a5d717079a`. Budzik zostaje dla tego, co robi tylko program: zmiana schodka, histereza, napięcia stref.
- Komunikat `47e0e6846ba` mówi, że po spadku poniżej 0 C ładowanie wraca dopiero powyżej 15 C. W sterowniku nie znalazłem takiego zatrzasku dla zimna (jest tylko dla gorąca). Do sprawdzenia, bez wpływu na bezpieczeństwo.

### Prąd zakończenia zostaje 100 mA

Z `qcom,chg-inhibit-fg` ładowarka kończy na prądzie z fuel gauge (`fg-chg-iterm-ma` = 100), więc wpisane wcześniej `iterm-ma` = 200 nic nie zmieniało. W `qcbattmngr8994.sys` wartość `iTerm` (200) ma na ścieżce typu 1 jednego odbiorcę: `iTerm + 150` w obliczeniu procentów (`FUN_0042c67c`). Zapisu do ładowarki nie znalazłem (`qcpmic` nie analizowałem). Tej roli odpowiada już `fg-iterm-ma` = 200. `iterm-ma` wróciło do 100.

### Poprawki po recenzji

Wszystkie punkty potwierdziły się w kodzie, poza zastrzeżeniami przy 3 i 8.

| Nr | Przyczyna | Poprawka |
|---|---|---|
| 1 | `pm_wakeup_event` na urządzeniu: koniec czasu zdejmował też blokadę 3 A | osobne `wakeup_source` polityki |
| 2 | po śnie polityka czytała stare wartości; błąd odczytu i start (`-EINVAL`, czyli -2,2 C) wyglądały jak pomiar | `UPDATE_NOW` czyta także temperaturę i zwraca błąd; bez udanego odczytu 500 mA / 4100 mV; odczyt po wybudzeniu |
| 3 | `iterm-ma` bez skutku przy zakończeniu z fuel gauge | cofnięte do 100 (wyżej) |
| 4 | błędne twierdzenie o JEITA | sprostowane |
| 5 | DTB wydania miał licznik 768 min | 0, plus `jeita-temp-hard-limit = 1` |
| 6 | wyłączenie i włączenie ładowania bez przerwy | 200 ms |
| 7 | wyścig przy odpięciu; AICL pisał 3000 mA po spadku CC; 3 A zostawało w PMIC po restarcie; praca po `stop`; budziki przy komputerze | blokada przy odpięciu; kontrola CC przed zapisem; 1,5 A w `probe` i `shutdown`; flaga zatrzymania; bez budzika do 900 mA |
| 8 | patrz ryzyko 7 | tylko udokumentowane |

Zostające po wyłączeniu licznika zabezpieczenia: regulacja napięcia i zakończenie z fuel gauge, twardy stop JEITA (teraz ustawiany przez DT), OVP i regulacja temperatury układu PMIC, zatrzymanie programowe w polityce, wyłączenie Androida przy 60 C. Licznika przedładowania nie było już wcześniej (brak `precharging-timeout-mins`).

## Co zrobiono

| Plik | Zmiana |
|---|---|
| `drivers/power/qpnp-smbcharger-win.h` (nowy) | stałe i same decyzje: strefy, schodki, limity, warunki 3 A |
| `drivers/power/qpnp-smbcharger.c` | sufit prądu wejścia i baterii w jedynych funkcjach zapisu; napięcie z profilu pamiętane osobno od ustawionego; praca co 10 s, odczyt po wybudzeniu i budzik co 60 s; restart ładowania po podniesieniu napięcia; trim napięcia tylko przy pełnym napięciu profilu |
| `drivers/power/qpnp-fg.c` | `UPDATE_NOW`: także temperatura, z błędem odczytu |
| `drivers/misc/uc120` | `max_input_ma` do 3000, domyślnie nadal 1500 |
| `charger.dtsi`, `make-talkman-hill-dtb.py` | cool 160; bez licznika bezpieczeństwa; twardy stop JEITA |

Commity: `2b89e2ef207`, `b1b7f532735`, `abb6e703792`, `a49e1c22292`, `69d61fffa2c`; po recenzji `37ce59b312b`, `8a5d717079a`, `223090d17f1`, `5d95d3f1043`, `c5248eba734`.

Stan w locie: `cat /sys/module/qpnp_smbcharger/parameters/charge_policy` pokazuje strefę, schodek, prąd, napięcie i limit wejścia.

## Testy

- `testy-charge/run.sh`: 1111 + 39 + 8 + 6 sprawdzeń sterowników i 8 DTB, 0 błędów, ASan i UBSan. Kod pochodzi z nagłówka i z funkcji wyciętych ze sterowników, sprzęt jest atrapą.
- Nowe testy puszczone na `69d61fffa2c` nie przechodzą: 12 (polityka), 5 (wejście), 4 (fuel gauge), 3 (DTB).
- `testy-charge/mutate.py`: 77 usuniętych zabezpieczeń, wszystkie wykryte.
- Build `out-qc/on` i `out-qc/off` (`uc120`) przechodzi; jedyne ostrzeżenia to dwa stare o `sched_setattr`.
- DTB wobec buildu `testy-usbc`: różnią się tylko `charging-timeout-mins`, `jeita-temp-hard-limit`, `cool-bat` i `cold-bat` (dwa ostatnie także przez `k19-poprawki`).
- `testy-usbc` (gałęzi `k19-usbc`) na `k19-qc`: 2 błędy w `t_current_limit_param`, który oczekuje sufitu 1500 (zmiana z `b1b7f532735`). Na kopii z oczekiwaniem 3000: 3306, 15, 763 i 5 sprawdzeń, 0 błędów. Oryginału nie zmieniałem.
- Nietestowane na hoście: wywołanie zerowania limitu w `probe`, rejestracja `.resume` i `.shutdown`, inicjalizacja `wakeup_source`, prawdziwa współbieżność poza wyścigiem przy odpięciu, zamrażana kolejka prac przy usypianiu.

| Plik | SHA-256 |
|---|---|
| `out-qc/on/.../Image.gz-dtb` | `141a958adc5890d93a847e0441edab90b6f86f47810648838734648ee03cb679` |
| `out-qc/off/.../Image.gz-dtb` | `e8530c6e5a32128167e0f9e78b592765688fe81f431fd06256bf6ed514441522` |
| `talkman-camera-hill.dtb` (on i off) | `cfd2f8e45adee4eee5d12e1c05c240e86d0bd517662401f38199409521c93504` |
| `out-qc/on/.../talkman-usbc.dtb` | `8f7968968244e159f58372462e09caa5f5f3fe0fdd25f5a789819f113414ce7b` |

## Luki i ryzyka

1. **Doładowanie:** Windows po pełnym naładowaniu doładowuje do 4200 mV (`DeltaVRechargeThreshold=250`, `DeltaVRechargeReduct=200`), my do 4400 mV. Nie prześledziłem do końca, jak Windows liczy próg, więc nie zgadywałem.
2. **Czuwanie przy porcie komputera (do 900 mA):** nie ma budzika, więc zmiana schodka czeka na wybudzenie. Android przy ładowarce budzi się sam co 60 s (`HealthLoop`), więc w praktyce różnica powinna być mała; niesprawdzone. Do tego czasu ładowanie stoi na 4,22 V.
3. Schodki opierają się na świeżym odczycie fuel gauge przed każdym spojrzeniem (czas odczytu niezmierzony, cykl fuel gauge ok. 1,5 s). Trwały błąd odczytu zostawia 500 mA i 4100 mV.
4. Przy ładowarce powyżej 900 mA telefon budzi się co 60 s.
5. Licznik bezpieczeństwa jest wyłączony; uszkodzone ogniwo, które nie dochodzi do końca, będzie doładowywane bez limitu czasu.
6. Wolniej niż dziś: słabsze wejście (1500 mA) i 1600 mA powyżej 4,22 V.
7. **Strefa ciepła, podwójne obniżenie napięcia.** Kompensacja sprzętowa jest w jednostkach kodu napięcia (4350 mV = 43, 4100 mV = 30, różnica 13 z DT). Gdy bit `HOT_SL_FV_COMP` jest włączony, programowe 4100 mV daje kod 17, czyli 3840 mV. Bitu nasze jądro nie ustawia ani nie kasuje, więc bez telefonu nie wiadomo. Kierunek jest bezpieczny (niedoładowanie; ładowanie stoi powyżej ok. 3,84 V, możliwe też zgłoszenia `BAT_OV`). Propozycja po sprawdzeniu: gdy sprzęt zgłasza ciepło i bit jest włączony, programować napięcie z profilu i zostawić odjęcie sprzętowi (nigdy powyżej tego, co jest dziś). Strefa chłodna tego problemu nie ma.
8. Sterownik i `charger.dtsi` są wspólne z cityman, a wartości pochodzą z talkmana. `.dtsi` włącza tam też twardy stop JEITA (tylko w obrazach bez `TALKMAN_COMPAT_DTBS`).
9. Górne granice 45 / 55 C są ostrzejsze niż w Windows (48 / 60 C), celowo.

## Test na telefonie (po kolei)

**Przerwać i wyjąć kabel**, gdy bateria ma 45 C lub więcej, gniazdo albo obudowa parzy, miernik pokazuje VBUS poniżej 4,5 V, telefon się restartuje albo obudowa się wybrzusza.

1. Po starcie: `charge_policy` istnieje, `usb_3a` i `warm_48` są `N`, w `dmesg` brak błędów ładowarki.
2. Tylko odczyt progów w fuel gauge (temperatura = bajt minus 30): `cd /sys/kernel/debug/fg_memif; echo 4 > count; echo 0x454 > address; cat data`. Oczekiwane bajty 2e 4b 1e 55 (16, 45, 0, 55 C).
   Rejestry ładowarki, tylko odczyt: `cd /sys/kernel/debug/spmi/spmi-0; echo 1 > count; echo 0x210FA > address; cat data` (bit 5 = 0: twardy stop włączony; bit 3: kompensacja napięcia w cieple), potem `0x210F5` (kod kompensacji, oczekiwane 0x0d).
3. Komputer: ładowanie jak dotąd.
4. Ładowarka sieciowa z miernikiem USB: wejście nie więcej niż 1,5 A, `zone=normal step=cc1`.
5. Pełny cykl od ok. 20 %: przejście na `cc2` przy ok. 4,17 V i 1,62 A, ładowanie rusza dalej, koniec przy 4,4 V i 100 mA, procenty bez skoków.
6. To samo w czuwaniu przez noc, osobno z ładowarką i z uśpionym komputerem: procenty i „pełny” w okolicy 4,22 V, przejście na `cc2`, w `dmesg` brak `transaction timed out` z `qpnp-fg` po wybudzeniach.
   Po nocy na komputerze i po restarcie: `0x213F2`, bity 4:0 (kod limitu wejścia) nie wyżej niż 0x10, czyli 1500 mA.
7. Strefy tylko obserwować przy naturalnej temperaturze. Baterii nie grzać ani nie mrozić na siłę. W cieple odczytać `0x210F4` (kod napięcia) i napięcie baterii (ryzyko 7).
8. Dopiero po 1-6: `uc120` w trybie 2 z kalibracją, `max_input_ma=3000`, `usb_3a=1`, ładowarka Type-C 3 A. Pilnować `input limit 3000 mA` w `dmesg`, miernika, temperatury baterii i `msm_therm`. Po odpięciu i podpięciu komputera `charge_policy` ma pokazać `icl_max=1500`.

Wyłączenie 3 A: `echo 0 > /sys/module/qpnp_smbcharger/parameters/usb_3a`. Reszty polityki nie da się wyłączyć w locie, tylko starym jądrem.
