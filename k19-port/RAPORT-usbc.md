# USB-C (UC120) w jądrze 19.1 dla Lumii 950 (talkman)

Gałąź `k19-usbc` (worktree `work/k19-port/usbc`), od `f28c2422193`. Praca wyłącznie offline, bez pushu, bez adb i fastboot.

## Stan (22.12.2026, po dwóch recenzjach)

Przeniesione są wszystkie trzy części (CC i limit prądu, host/OTG, PD), domyślnie wyłączone. Uwagi z `RECENZJA-usbc.md` (K1, K2, W1-W6, drobne) są obsłużone, patrz sekcja 0. **Nic nie było sprawdzane na telefonie**: dowodem są testy na hoście i kompilacja. Poprawek po recenzji nikt niezależny jeszcze nie oglądał. DisplayPort, ANX7816 i dock nie są przenoszone.

| Tryb | Gotowość do testu na telefonie (moja ocena) |
| --- | --- |
| 0, 1 | gotowe |
| 2 | gotowy, ale bez kalibracji nic nie ustawia (celowo) |
| 3 | gotowy do testu z miernikiem, po etapach 1 i 2; zostają niewiadome o PHY (kasowanie INT, ponowne zgłoszenie odbiornika) |
| 4 | kod poprawiony i sprawdzony na hoście, ale PD nigdy nie szło na sprzęcie: dopiero po udanym etapie 3, zamiany ról wyłączone |

## 0. Poprawki po recenzji

Każdą uwagę sprawdziłem w kodzie przed zmianą. Każda poprawka ma test, który na starym kodzie nie przechodzi.

| Uwaga | Wynik | Commit | Test |
| --- | --- | --- | --- |
| K2: zapis `0xff` do INT gubi odpięcie | poprawione; potwierdzone w `ice5lp_2k.sys` tylko to, że Windows pisze `0xff` (odczyt rej. 2, obsługa, zapis `0xff`), nie jak FPGA kasuje. Teraz kasujemy tylko odczytane bity i czytamy ponownie (`0xff` tylko, gdy to nic nie dało) | `532e02aaf81` | `t_int_race`, `t_int_semantics`, `t_lost_interrupt` |
| K2: okresowa kontrola partnera | dodana, ale **rejestru „odbiornik jest” nie znam**; dowodem obecności jest urządzenie USB na porcie (opis niżej) | `532e02aaf81`, `6bde946e4b7` | `t_lost_detach`, `t_presence_check` |
| W1: dwc3 kasuje `ext_vbus` przed zmianą ID | potwierdzone i poprawione | `59f4c0ed3e8` | `test_dwc3.c` (kod wycięty z dwc3) |
| W4: brak reakcji na spadek VBUS | < 4,4 V przez 300 ms: VBUS off i blokada | `7a5a7f1c050` | `t_vbus_sags` |
| K1: rekurencja `sink_request` / `handle_msg` | potwierdzona (`recenzja/poc.c`: 40 poziomów w jednym kroku), usunięta; po poprawce 1 | `b6be823da9d` | `t_pd_src_cap_flood`, `t_pd_dr_swap`, `poc.c` |
| W2: pętle PD bez końca pod blokadą | potwierdzone (krok 16 s przy zalewie); każde oczekiwanie ma jeden termin, krok ma budżet 10 s / 32 komunikaty (potem PD off), przerywa je obniżenie trybu, uśpienie i restart | `96e0b37ad8a` | `t_pd_waits_bounded`, `t_pd_flood_endless`, `t_pd_wait_cut_short` |
| W6: zawijanie zegara 32 bit | potwierdzone; `ktime` i porównywanie wyłącznie upływu czasu (u32) | `66e1aaad7c8` | `t_clock_wraps`, zegar w `test_main.c` |
| W3: po cichu wartości nominalne | bez kalibracji nie ma limitu, ostrzeżenie w logu, `cal=0` w `status` | `22f4c293f90` | `t_no_calibration`, `t_calibration` |
| W5: stary limit po odpięciu docka | przy `usb present != 1` zapisywane 0 | `4215076c4d3` | `t_stale_limit`, `t_host_charge` |
| Drobne: kontrakt 900 mA a 1500 | kontrakt ogranicza też przy Rp domyślnym; moja pierwsza poprawka potrafiła przy tym **podnieść** limit wykryty przez ładowarkę (500 mA do 900), teraz porównuje z tym, co ładowarka faktycznie bierze | `9e8a56a49cd`, `0eb8dc8b5f3` | `t_contract_caps`, `t_draw_ma` |
| Drobne: Rd przy niewyłączonym booście | potwierdzone (dwie drogi: stop i ponowna inicjalizacja) | `da4fe6aeed9` | `t_stuck_boost_keeps_rp` |
| Drobne: uśpienie zeruje `blocked` | potwierdzone i poprawione | `95c54594d32` | `t_suspend_keeps_block` |
| Drobne: Request bez kontroli prądu | powyżej 500 mA: Reject | `a893919eee3` | `t_pd_request_current` |
| Drobne: po hard reset PHY zostaje źródłem | potwierdzone; bez VBUS oddaje Rp | `8ea5bf10c9c` | `t_hard_reset_releases_rp` |
| Drobne: pinctrl „sleep” = active (`make-talkman-usbc-dtb.py`) | **odrzucone**: tak samo jest w działającym DT citymana (`cityman-usbc-probe.dtsi`, `pinctrl-1` = grupy aktywne), a `spi_qsd` wybiera „sleep” po 1 s bezczynności (runtime PM, autosuspend `MSEC_PER_SEC`). Grupy uśpienia producenta to GPIO, CS bez podciągnięcia: pływałby przy FPGA. Dopisałem komentarz | `d2166b6f498` | brak (bez zmiany zachowania) |
| Raport: „boost gaśnie z obsługi przerwania” | **zdanie było błędne**, poprawione w sekcji 3 | - | - |
| `qcom,hsphy-init-host` | już jest w zapisanym DTB (`ssusb`, `0xd191a4`), więc strojenie HS PHY z `e90bddf6802` działa w trybie host bez zmiany DTB | - | - |

**Kontrola obecności w roli źródła** (`source_recheck_s`, domyślnie 30):

- urządzenie USB wpięte wprost w port (także hub) było i nie ma go 3 s: VBUS off, PHY szuka od nowa. Jeśli odbiornik (np. przejściówka) dalej jest, VBUS wraca po chwili;
- odbiornik, na którym nigdy nie pojawiło się urządzenie USB (pusta przejściówka, lampka): co 30 s VBUS off i ponowne wykrycie, czyli **krótkie mignięcie co 30 s**. `source_recheck_s=0` to wyłącza, ale wtedy zgubione odpięcie pustej przejściówki zostawia VBUS na złączu;
- zakłada, że po ponownym uzbrojeniu (`CTRL_UNATTACHED`) PHY zgłosi obecny odbiornik jeszcze raz. **NIEPOTWIERDZONE**: jeśli nie, host po takim sprawdzeniu nie wróci do przepięcia (strona bezpieczna).

## 0b. Uwagi z drugiej recenzji (całe jądro)

| Uwaga | Wynik | Commit | Test |
| --- | --- | --- | --- |
| K2 nie do końca: dwie równe wartości INT pod rząd dawały zapis `0xff` po przetworzeniu | potwierdzone i poprawione. Zaraz po zapisie odczytanych bitów czytamy INT; `0xff` tylko, gdy nic nie zniknęło i dany bit nigdy dotąd nie skasował się od zapisania go. Dwie równe wartości to poza tym dwa zdarzenia | `576e27bf34c` | `t_int_two_messages` (na starym kodzie VBUS zostaje po odpięciu) |
| `vbus_switch=1` kończy się `-EBUSY` | potwierdzone: przypięty DTB ma na PMI8994 GPIO 5 `regulator-fixed` `usb_otg_vreg`. Sterujemy teraz tym regulatorem (`vbus-switch-supply` w wariancie DTB) | `8be45ef4f4a` | `t_switch`, `t_switch_after_last_look` |
| Uśpienie nakłada się na usuwanie xHCI | potwierdzone w kodzie (`id_work`/`sm_work` na `system_nrt_wq`, `dwc3_msm_pm_suspend` na nie nie czeka). Wyłączanie jest teraz w powiadomieniu PM, przed usypianiem urządzeń; czeka do 3 s na dwc3, inaczej odmawia uśpienia | `fc37bcaf9d6` | `t_pm`, test `dwc3_msm_host_stopped` |
| `CONFIG_USB_TYPEC_UC120=y` w `mmo_defconfig` | dodane; `build.sh` poprawiony | `2c474e2ac78` | buildy |

**Rola GPIO 5** (dowody): `tyc.dll` `DoSourceModeHardReset` ustawia pin na 0, czeka 660 ms i ustawia 1 (to czas VBUS off przy hard reset źródła); przy przejściu źródło -> odbiornik i przy odpięciu ustawia 0, w roli DFP 1. DT nazywa pin przełącznikiem OTG (`usb-otg-switch`, „OTG SWITCH EN”). Wniosek: przełącza VBUS. Czego **nie** wiem: czy siedzi szeregowo za boostem PMI8994, czy włącza osobne źródło 5 V. Port 950 XL miał działający host bez niego. Dlatego `vbus_switch` zostaje domyślnie `N`.

Skutek uboczny regulatora: jego zasilanie to `smbcharger_external_otg`, które zawiesza wejście USB ładowarki i ustawia próg adaptera na 9 V. Dlatego przełącznik włączamy dopiero po ostatniej kontroli przed VBUS; przy `vbus_switch=Y` `usb present` prawdopodobnie nie pokaże obcych 5 V w trakcie hosta (zostają ADC i zdarzenia CC). Przy awarii przełącznik gaśnie razem z boostem (wcześniej tylko przy odpięciu) i obejmuje go watchdog.

## 1. Sprzęt talkmana

Dowody pochodzą z samego telefonu RM-1104: ACPI z partycji PLAT (`work/android-19-port/glance/extract/{dsdt,ssdt}.aml`, DSDT `QCOMM MSM8992`, SSDT `MMO MSM8992`) i sterowniki z jego MainOS (`ice5lp_2k.sys`, `typecmux.sys`, `UMDF/tyc.dll`, analiza w Ghidrze; dekompilacje nie trafiają do repo).

| Element | talkman | cityman (port autora) | Dowód (talkman) |
| --- | --- | --- | --- |
| UC120 (`MSHW1006`, `\_SB.LICE`) | SPI10, CS0, tryb 0, 8 bit, do 5 MHz | tak samo (port: 1 MHz) | SSDT `_CRS` |
| Kontroler SPI10 | `0xf9966000`, GIC SPI 104 (BLSP2 QUP4) | tak samo | DSDT `SP10` |
| Piny SPI TLMM 53-56 | **wszystkie funkcja 2**, 2 mA, 54 pull-down | **53/54 funkcja 3**, 55/56 funkcja 2 (MSM8994) | DSDT PEP0 `\_SB.SP10` D0 |
| Zegar UC120 | PM8994 DIV_CLK3 włączony w D0 | tak samo | DSDT PEP0 |
| Przerwanie | TLMM 95, zbocze opadające | tak samo | SSDT `GpioInt` |
| Drugie przerwanie | TLMM 22 (rola NIEPOTWIERDZONA, nieużywane) | port go nie używa | SSDT `GpioInt` |
| Mux (`MSHW1009`) | PMI8994 GPIO 5, 8, 9, 10 | tak samo | SSDT `_CRS` (piny 1568/1592/1600/1608) |
| GPIO 8/9/10 | POL (orientacja), AMSEL (1 = USB, 0 = DP), EN | tak samo | `typecmux.sys`, funkcja przełączania trybu |
| GPIO 5 | tyc.dll: 1 w roli DFP, 0 w roli UFP | port go nie rusza | `tyc.dll` InitializeDfpRole/UfpRole, `typecmux.sys` tryby 5/6 |
| 5 V dla VCONN | BOOST1_B (`pmi8994_boost_5v`), włączany w roli DFP | tak samo | PEP `\_SB.CPSW`, `typecmux.sys` tryby 7/8 |
| Mapa rejestrów UC120 | kalibracja 18-27, CTRL 4, ROLE 5 (bity 0x01, 0x04, 0x20, 0x40), INT 2, CONN 7 | tak samo | `ice5lp_2k.sys` (wywołania zapisu rejestrów) |
| ANX7816 (`MSHW1007`) | I2C11, PMI8994 GPIO 6/7, INT TLMM 41 | tak samo | SSDT, PEP |

Format `TLMMGPIO` w PEP (pole 3 = numer funkcji) sprawdzony na I2C1/2/6/7/11: zgodny z działającym pinmuxem DTB. Indeksy `PMICGPIO` w PEP liczone od 0 (sprawdzone na BT: indeks 18 = GPIO 19).

**Jedyna istotna różnica dla USB to pinmux SPI** (funkcja 2 zamiast 3 na MOSI/MISO). Skopiowanie węzła DT z 950 XL nie zadziałałoby.

### NIEPOTWIERDZONE

- PMI8994 GPIO 5: przełącza VBUS (sekcja 0b), ale nie wiadomo, czy za boostem PMI8994, czy z osobnego źródła. Domyślnie **nie sterujemy nim** (`vbus_switch=N`).
- Ścieżka VCONN (czy UC120 przełącza CC sam, czy przez osobny klucz). Domyślnie **wyłączone** (`vconn=0`); do USB 2.0 z pasywną przejściówką nie jest potrzebne.
- Czy PMI8994 zgłasza `usb present` w trakcie własnego OTG.
- Znaczenie przerwań TLMM 22 i przerwań PMIC 4097/4098.

### Stan w gotowym DTB (ten trafia do obrazu)

- `spi@f9966000` istnieje, ale z referencyjnym węzłem Qualcomma `lattice,ice40-spi-usb` (płyta MTP), pinami 53/54/56 w funkcji 1 i 55 w funkcji 4 (CS2). `CONFIG_USB_ICE40_HCD` jest wyłączony, więc węzeł jest martwy, a UC120 nie ma dziś sterownika.
- Potrzebny osobny wariant DTB: węzeł `microsoft,uc120` i pinmux funkcji 2.

### Czego brakowało w dotychczasowym jądrze (poprawione na gałęzi)

- `smbcharger` `otg_oc_handler`: po 20 ms ponownie ustawiał `OTG_EN`, nie sprawdzając, czy regulator wyłączono w tym czasie. Po dodaniu `qcom,otg-without-usbid` (z portu autora) VBUS mógłby zostać włączony bez właściciela.
- PMIC trzyma `OTG_EN` po awarii lub twardym resecie; nic go nie gasiło.

## Słuchawki USB (zależą od trybu host)

| Element | Stan | Źródło |
| --- | --- | --- |
| `CONFIG_SND_USB_AUDIO`, `CONFIG_SND_USB`, `CONFIG_USB_HID` (przyciski) | włączone (`=y`) w `mmo_defconfig` i w konfiguracji z telefonu | `.config` |
| `usb_audio_policy_configuration.xml` | kopiowany do system i vendor, włączony przez `xi:include` w `audio_policy_configuration.xml` | `device.mk`, XML |
| HAL `audio.usb.default` | w pakietach | `device.mk` |
| `android.hardware.usb.host.xml` | kopiowany | `device.mk` |

Wniosek z samych plików (bez testu): zwykłe słuchawki lub przetwornik USB (klasa UAC) powinny działać po uruchomieniu trybu host, **nie widzę brakującego elementu konfiguracji**. Czego brakuje lub co ogranicza:

- tryb host (ten port, poziom 3 lub 4);
- **analogowe** przejściówki USB-C na 3,5 mm (tryb audio accessory) nie będą działać: HD3SS460 nie przełącza analogowego dźwięku, a sterownik nie obsługuje tego trybu (telefon ma własne gniazdo 3,5 mm);
- przy uśpieniu systemu VBUS jest wyłączany (wymóg bezpieczeństwa), więc bezczynne słuchawki znikną i pojawią się po wybudzeniu; w trakcie odtwarzania HAL trzyma wakelock;
- niesprawdzone na telefonie: uprawnienia SELinux do `/dev/snd` dla urządzeń USB, przełączanie tras, przyciski pilota.

Plików dźwięku nie edytowałem.

## 2. Co przeniesione

Commity na `k19-usbc` (od `f28c2422193`), w kolejności:

| Commit | Autor | Co to jest |
| --- | --- | --- |
| `a26994aab59` | L. Giannoccaro (`-x 613021ec9e0`) | xHCI: brak paniki przy odpinaniu huba |
| `bf0e64f65d9` | L. Giannoccaro (port) | UC120: stan CC i limit prądu wejścia (poziomy 1-2) |
| `18a3f8d3a66` | L. Giannoccaro (`-x 3eb6d274e71`) | ładowarka: ponowienie OTG bez USBID (właściwość DT) |
| `e90bddf6802` | L. Giannoccaro (`-x 935bda9530d`) | HS PHY: strojenie hosta w trybie host |
| `69527e1d62e` | L. Giannoccaro (`-x 72fcd995e6b`) | dwc3: `USB_OTG=2` = host bez własnego boosta |
| `35846b44c38` | KrzysMak1 | ładowarka: ponowienie OTG nie włącza wyłączonego boosta; kasowanie starego `OTG_EN` przy starcie |
| `0a1b79bafee` | L. Giannoccaro (port) | UC120: VBUS i host (poziom 3) |
| `6e75ed13d42` | L. Giannoccaro (port) | UC120: PD, DR_Swap, PR_Swap do odbiornika (poziom 4) |
| `075605f6875` | KrzysMak1 | dwie dziury w VBUS znalezione testami (boost, który się nie wyłączył; niemy PHY) |
| `0499bf81e1f` | KrzysMak1 | wariant DTB (`TALKMAN_USBC=1`) |
| `4cb72b979f7` | KrzysMak1 | kalibracja PHY jako parametr modułu |
| `82dfd5e7857` | KrzysMak1 | każde obce zasilanie w roli źródła gasi VBUS (czwarty błąd znaleziony testami) |
| `532e02aaf81` ... `2c474e2ac78` | KrzysMak1 | 20 commitów po recenzjach, tabele w sekcjach 0 i 0b |

Kod sterownika: `usbc/drivers/misc/uc120/` (`uc120_core.c`, `uc120_source.c`, `uc120_pd.c` bez interfejsów jądra, `uc120_main.c` strona jądra). Opcja `CONFIG_USB_TYPEC_UC120`: w Kconfig domyślnie `n`, w `mmo_defconfig` `=y` (sterownik z `mode=0`; bez wariantu DTB nie ma się do czego podpiąć).

### Parametry (`/sys/module/uc120/parameters/`)

| Parametr | Domyślnie | Znaczenie |
| --- | --- | --- |
| `mode` | **0** | 0 nic; 1 odczyt i log CC; 2 + limit prądu; 3 + VBUS i host; 4 + PD. Inne wartości działają jak 0 |
| `monitor_init` | N | w trybie 1 dodatkowo zainicjuj PHY (rejestry ulotne), żeby zgłaszał zdarzenia |
| `calibration` | z DT, inaczej nominalna | 10 bajtów progów tego egzemplarza, brane przy inicjalizacji. **Bez nich nie ma limitu prądu** (`cal=0`). Zapisany DTB talkmana ich nie zawiera |
| `source_recheck_s` | 30 | tryb 3: ponowne wykrycie odbiornika bez urządzenia USB; 0 = nigdy |
| `max_input_ma` | 1500 | sufit limitu; powyżej 1500 jest przycinany |
| `vconn` | N | VCONN dla kabli i przejściówek z Ra (ścieżka niepotwierdzona) |
| `vbus_switch` | N | w roli źródła włącza też `usb_otg_vreg` (PMI8994 GPIO 5), jak Windows. Tylko gdy bez tego nie ma VBUS na złączu |
| `present_fault` | Y | wyłącz VBUS, gdy ładowarka zgłosi `usb present` w roli źródła. `N` wyłącza wykrywanie obcego 5 V |
| `pr_swap`, `ask_pr_swap`, `dr_swap` | N | zamiany ról w trybie 4 |

Stan: `cat /sys/bus/spi/drivers/uc120/spi*/status`. Log: `dmesg | grep uc120`.

Zmiana z `mode=0` zgłasza także to, co już jest wpięte. Podniesienie trybu z 1-3 nie działa wstecz: trzeba przepiąć urządzenie.

### Czym różni się od sterownika autora

- VBUS włącza i wyłącza wyłącznie sterownik; dwc3 uruchamia host bez boosta. U autora boost włączał dwc3 z opóźnieniem, bez sprawdzenia napięcia.
- Brak zapisywalnego pliku rejestrów, brak sterowania muxem (USB 2.0 przez niego nie przechodzi), brak DisplayPort, brak wysyłania Hard Reset (u testera autora UC120 przestawał po nich odpowiadać).
- PD: oferujemy tylko 5 V 500 mA (autor: 900 mA), jako odbiornik prosimy o najwyżej 1500 mA; na VDM odpowiadamy NAK. Dok, który przed DR_Swap wymaga Discover Identity, może nie oddać nam roli hosta.
- Uśpienie: robione z powiadomienia PM, zanim cokolwiek uśnie. PHY zostaje skonfigurowany, VBUS, VCONN i host wyłączone, limit prądu wraca do dzisiejszego; blokada po awarii VBUS zostaje do odpięcia. Gdy dwc3 nie zdejmie hosta w 3 s, uśpienie jest odwoływane.

### Nieprzeniesione (świadomie)

| Commit | Powód |
| --- | --- |
| `80710195ab6`, `637847b0793` | domyślne 1500 mA bez odczytu Rp: łamie „limit nigdy powyżej Rp” |
| `27a016d0640` | `usb_otg` zapisywalne z userspace omija wszystkie kontrole VBUS |
| `f7b07c0a702` (AICL = 0) | poprawka ładowarki działająca przy `mode=0`, czyli zmienia dzisiejsze zachowanie. Warto rozważyć osobno: `git cherry-pick -x f7b07c0a702` |
| DisplayPort, `slimport`, dock | poza zleceniem |

**Co byłoby potrzebne do DisplayPort / docka:** sterownik ANX7816 (I2C11, PMI8994 GPIO 6/7, TLMM 41, DIV_CLK3), wyjście HDMI z MDSS skierowane do mostka, sterowanie muxem (AMSEL niski = DP), VDM w UC120 (Discover, Enter Mode, Configure, Attention, HPD) i stany P2/P3 z PEP. Uwaga: komentarz w `common/usbc.dtsi` „AMSEL=1 to DP” jest odwrotny względem `typecmux.sys`.

## 3. Bezpieczeństwo (punkt 3 zlecenia)

| Wymóg | Jak jest spełniony |
| --- | --- |
| VBUS tylko przy pewnym stanie | zdarzenie „podłączony odbiornik” od PHY, świeża odpowiedź PHY, `usb present = 0`, USBIN < 0,8 V, brak `VBUS_IN`; błąd któregokolwiek odczytu = brak VBUS |
| Obce zasilanie | sprawdzane przed i w trakcie (co 100 ms i w każdym oczekiwaniu PD) |
| Odpięcie | przerwanie tylko budzi wątek; boost gasi wątek w `uc120_poll()`, od razu po odczycie zdarzenia. Gdy przerwanie zginie, rejestr i tak jest czytany co 100 ms; gdy zginie samo zdarzenie, działa kontrola obecności |
| Zwarcie, przeciążenie | USBIN < 4,4 V przez 300 ms: VBUS off i blokada do odpięcia |
| Błąd SPI / bzdury z PHY | boost i VCONN off (bez SPI), host off, limit przywrócony, ponowna inicjalizacja; po 3 awariach w roli źródła brak VBUS do `mode=0` |
| Zawieszenie sterownika | osobny watchdog 3 s gasi boost, ponawia, gdy wyłączenie się nie udało |
| Boost nie chce się wyłączyć | Rp zostaje (żadnego Rd obok włączonego boosta), PHY nie jest inicjalizowany od nowa, watchdog ponawia |
| Uśpienie, restart, usunięcie, obniżenie trybu | VBUS, przełącznik i VCONN off; przed uśpieniem czekamy, aż host USB zniknie |
| Cudzy boost | jeśli regulator już włączony (np. przez debugfs), sterownik go nie dotyka i odmawia hosta |
| Limit wejścia | tylko z kalibracją i dla Rp 1,5 A lub 3 A albo z kontraktu PD (tylko w dół względem tego, co ładowarka bierze sama), najwyżej 1500 mA; po zniknięciu partnera nie wraca stara wartość |
| Brak zapisów trwałych | zapisy tylko do rejestrów 0, 2, 3, 4, 5, 13, 16, 18-27 (test to sprawdza); brak aktualizacji firmware |

### Czego to nie obejmuje

- **Panika jądra lub twardy reset**: boost może zostać włączony do następnego startu jądra (kasuje go sonda ładowarki z nowym DTB); przez czas bootloadera zostaje.
- **Obce 5 V bez zmiany na CC** (hub z własnym zasilaniem niezgodny z Type-C): wykrywalne tylko, jeśli PMI8994 zgłosi `usb present` przy włączonym boostcie, a tego nie wiem. Napięciem nie da się tego odróżnić (oba około 5 V; próg 5,5 V łapie tylko przepięcie).
- Jeśli natomiast PMI8994 liczy **własny** boost jako `usb present`, host wyłączy VBUS od razu (bezpieczna strona), a jedyne obejście, `present_fault=N`, usuwa też wykrywanie obcego zasilania. Rozstrzygnie to etap 3.
- Jeśli PHY kasuje cały rejestr INT przy dowolnym zapisie, odpięcie z okna między odczytem a zapisem nadal ginie; wtedy chroni tylko kontrola obecności (3 s z urządzeniem, do 30 s bez).
- Jeśli PHY kasuje INT tylko zapisem `0xff` (albo przy pierwszym w życiu potwierdzeniu danego bitu), zostaje okno jednego transferu SPI między ponownym odczytem a zapisem `0xff`.
- Tryby 3 i 4 działają także bez kalibracji (blokowany jest tylko limit prądu); progi wykrywania odbiornika są wtedy nominalne.
- Przy `mode>0` zegar DIV_CLK3 zostaje włączony także w uśpieniu (żeby nie resetować PHY); pobór prądu w uśpieniu trzeba zmierzyć.
- `mode=0` nie jest bitowo „jak dziś”: poprawki xHCI, dwc3 i wyścigu OTG są skompilowane zawsze, a nowy DTB ustawia piny 53-56 na SPI i włącza kasowanie `OTG_EN` przy starcie. Sam sterownik przy `mode=0` nie robi żadnego transferu SPI (test `t_mode0`).

## 4. DTB

Obraz bierze gotowy `arch/arm64/boot/dts/mmo/compat/talkman-camera-duke.dtb` (powstał skryptami z `work/camera-bringup` i późniejszych rund, opis w `compat/README.md`), a `TALKMAN_HILL_FLASH=1` wyprowadza z niego wariant Hill. `Image.gz-dtb` powstaje po `sha256sum -c SHA256SUMS` dla zapisanych plików. Pliki wyprowadzone nie mają własnej sumy; skrypt przerywa, gdy wejście nie pasuje do wzorca.

`TALKMAN_USBC=1` uruchamia `compat/make-talkman-usbc-dtb.py` (po kroku Hill). Zapisane DTB i sumy bez zmian. Pliki do wglądu w `testy-usbc/dtb/`: `talkman-usbc.dtb`, `hill.dts`, `usbc.dts`, `usbc.dtc.diff`. Różnice: `qcom,otg-without-usbid` w ładowarce; `phandle` dla `usb-otg-switch` i `vbus-switch-supply` w węźle UC120; SPI4 `pin-func` 2 dla 53-56 z pull-down na MISO; `spi@f9966000` z `qcom,use-pinctrl`, bez BAM i `qcom,shared`; węzeł ice40 zastąpiony `uc120@0`.

## 5. Testy na hoście

`sh work/k19-port/testy-usbc/run.sh` (ASan i UBSan). Wynik na `2c474e2ac78`:

| Program | Co sprawdza | Wynik |
| --- | --- | --- |
| `test_uc120` | `uc120_core.c`, `uc120_source.c`, `uc120_pd.c` z atrapą PHY na SPI, partnera, ładowarki, ADC, boosta i dwc3; w tym 1215 przypadków błędu SPI | 3306 kontroli, 0 błędów |
| `test_dwc3` | kod VBUS i `dwc3_msm_host_stopped` wycięte z `dwc3-msm.c` i `dwc3_otg.c` | 15, 0 błędów |
| `test_main` | funkcje wycięte z `uc120_main.c`: zegar, kalibracja, regulatory i watchdog, przełącznik, uśpienie, prąd, liczenie urządzeń USB | 763, 0 błędów |
| `test_smbchg` | enable/disable boosta i `otg_oc_handler` wycięte z `qpnp-smbcharger.c` | 5, 0 błędów (na kodzie sprzed `35846b44c38`: 2 błędy) |

Atrapa po recenzji: INT jest rejestrem, w którym nowe zdarzenie ląduje obok niepotwierdzonych (trzy warianty kasowania: tylko zapisane bity, cały rejestr, tylko `0xff`), zegar jest 32-bitowy z zawijaniem, boost może nie utrzymać napięcia, partner może zalewać komunikatami PD lub nie odpowiadać, zdarzenie odpięcia może zginąć.

`python3 -I testy-usbc/mutate.py`: 33 zabezpieczenia usuwane po jednym, testy wyłapują wszystkie 33 (baza przechodzi).

Czego testy nie obejmują: przerwania, PM i probe w `uc120_main.c`, reszty dwc3 i ładowarki, prawdziwego zachowania PHY. Atrapa PHY opiera się na założeniach z kodu autora i na sekwencjach z `ice5lp_2k.sys`.

## Buildy

`build-host/run-ubuntu -C android-19 /bin/bash .../testy-usbc/build.sh off|on` (gcc 4.9, `TALKMAN_COMPAT_DTBS=1 TALKMAN_HILL_FLASH=1`, `-j6`), oba na `2c474e2ac78`, rc=0, `sha256sum -c` zapisanych DTB: OK. `off` = `mmo_defconfig` z wyłączoną opcją i zapisany DTB; `on` = `mmo_defconfig` jak w repo i `TALKMAN_USBC=1`.

| Wariant | Plik (`work/k19-port/out-usbc/...`) | SHA-256 |
| --- | --- | --- |
| opcja wyłączona, zapisane DTB | `off/arch/arm64/boot/Image.gz-dtb` | `<SHA>` |
| `CONFIG_USB_TYPEC_UC120=y`, `TALKMAN_USBC=1` | `on/arch/arm64/boot/Image.gz-dtb` | `<SHA>` |
| wariant DTB talkmana | `testy-usbc/dtb/talkman-usbc.dtb` (identyczny z `on/arch/arm64/boot/talkman-usbc.dtb`) | `<SHA>` |

To są obrazy z samej gałęzi (bez zmian dźwięku i FM), **nie do wgrania zamiast obrazu z dźwiękiem**. Pliku `boot.img` nie składałem.

## 6. Niepotwierdzone

- Jak FPGA kasuje rejestr INT (Windows pisze `0xff`) i czy po ponownym uzbrojeniu zgłasza obecny odbiornik jeszcze raz. Od tego drugiego zależy kontrola obecności.
- Czy któryś rejestr UC120 pokazuje obecność odbiornika jako stan. Sterownik Windows ma tylko w autoteście odczyt rejestrów 9 i 11 przy trybie testowym CC; nie używam tego.
- Czy ADC USBIN mierzy napięcie boosta (jeśli pokazuje mniej niż 4,4 V, host będzie się wyłączał po 300 ms).
- Stan UC120 po starcie z UEFI i to, czy sekwencja inicjalizacji ze sterownika Windows wystarcza pod Linuksem (bitstream ładuje się sam; sterownik go nie dotyka).
- DIV_CLK3: czy wyjście zegara dochodzi do układu przy naszym DTB (PEP tylko włącza bufor; konfigurację pinu PM8994 zostawia UEFI).
- Topologia za PMI8994 GPIO 5 (domyślnie nie sterujemy), ścieżka VCONN, TLMM 22.
- Czy dwc3 zawsze zdejmuje hosta w 3 s (jeśli nie, telefon nie zaśnie, dopóki nie odpiąć urządzenia lub nie ustawić `mode=0`).
- Czy PMI8994 widzi własny boost jako `usb present` i czy ADC USBIN mierzy go poprawnie.
- Wydajność prądowa boosta OTG (dlatego w PD oferujemy 500 mA).
- Czy PHY ponownie zgłosi odbiornik po uśpieniu (jeśli nie: przepiąć).
- Czy kalibracja z `work/windows-display-20261125/0.DPP.fat` pochodzi z tego egzemplarza.
- Czy sterownik SPI bez BAM i z `qcom,use-pinctrl` działa na tej płycie (na 950 XL działa).

## 7. Procedura testu na telefonie (tylko na polecenie właściciela)

Nie wykonywałem żadnego z tych kroków.

### Przygotowanie

1. Jądro: scalić `k19-usbc` z gałęzią, którą telefon ma w chwili testu (sprawdzić to przed scaleniem). `k19-dzwiek` i `k19-fm` nie mają z nią wspólnych plików. `mmo_defconfig` ma już `CONFIG_USB_TYPEC_UC120=y`; zbudować z `TALKMAN_USBC=1` (wariant DTB).
2. Mieć gotowy i sprawdzony powrót do obecnego `boot.img`.
3. Dostęp po Wi-Fi: `adb tcpip 5555`, `adb connect <adres>`, `adb root`. Port USB będzie zajęty.
4. Miernik USB-C wpięty w szereg (napięcie i prąd) jest wymagany od etapu 3.
5. Skróty: `P=/sys/module/uc120/parameters`, stan `cat /sys/bus/spi/drivers/uc120/spi*/status`, log `dmesg | grep -E 'uc120|spi_qsd|smbcharger|dwc3'`.

Restart zawsze wraca do `mode=0`.

**STOP w każdym etapie** (`echo 0 > $P/mode`, odpiąć kabel, restart; jeśli na porcie dalej jest napięcie, wyłączyć telefon): grzanie lub zapach; samoczynny restart; telefon przestaje się ładować; w logu `VBUS OFF FAILED`, `watchdog: VBUS still on`, `overvoltage`, powtarzające się `PHY stopped making sense`.

### Etap 0: nowy obraz, `mode=0`

- Telefon startuje, aparat i dźwięk jak przed wgraniem.
- Ładowanie z ładowarki i z komputera, prąd jak przed wgraniem (`cat /sys/class/power_supply/battery/current_now`), adb po kablu działa.
- `status` pokazuje `mode=0 phy=off`, w logu `UC120 Type-C PHY, mode 0`, brak błędów SPI.
- STOP: brak `spi*.0` pod sterownikiem, błędy `spi_qsd`, inne ładowanie niż dotąd.

### Etap 1a: sam odczyt (`echo 1 > $P/mode`)

- Żadnych zapisów do układu. W logu `as found: status .. mask .. ctrl .. role .. conn ..` i `read only: ...` przy zmianach.
- Zapisać wartości bez kabla i z ładowarką.
- Same `00` są możliwe (układ niezainicjowany). Same `ff` oznaczają zły pinmux lub SPI: STOP.

### Etap 1b: odczyt z inicjalizacją

- Wpisać kalibrację. Na komputerze, z pliku `MMO/ice5lp_2k_cal.bin` partycji DPP tego telefonu (11 bajtów, pierwszy to wersja 2):
  `python3 -c 'print(",".join(str(b) for b in open("ice5lp_2k_cal.bin","rb").read()[1:11]))'`
  i na telefonie `echo <10 liczb> > $P/calibration`. Nie zapisywać tych wartości w repo.
- `echo 0 > $P/mode; echo Y > $P/monitor_init; echo 1 > $P/mode`. Oczekiwane: `PHY initialised (try 1), mode 1`, a w `status` `cal=1`. `cal=0` znaczy, że kalibracja nie weszła (w trybie 2 nie będzie limitu).
- Kolejno, w obu orientacjach wtyczki: nic; komputer; ładowarka przez kabel A-C (oczekiwane `Rp 1`); ładowarka USB-C (`Rp 2` lub `3`); przejściówka OTG (`sink attached ... (log only)`).
- STOP: `PHY does not answer`; ładowanie urywa się na stałe (krótka przerwa przy inicjalizacji jest możliwa); **kabel A-C pokazuje `Rp 2` lub `3`** (zła kalibracja: nie przechodzić dalej); zdarzenia nie odpowiadają wpięciom (sprawdzić zegar).

### Etap 2: limit prądu (`echo 2 > $P/mode`)

- Wymaga kalibracji (`cal=1`); parametr wpisać po każdym restarcie, przed podniesieniem trybu z 0.
- Ładowarka USB-C 1,5/3 A: `limit_ma=1500`, `cat /sys/class/power_supply/usb/current_max` = 1500000, prąd ładowania nie mniejszy niż wcześniej.
- Kabel A-C i komputer: `limit_ma=0`, `current_max` bez zmian względem etapu 0.
- Odpięcie: `limit_ma=0`. Następnie od razu komputer: prąd jak w etapie 0.
- 20 przepięć, uśpienie (wygaszenie ekranu) w trakcie ładowania i po wybudzeniu z powrotem 1500.
- STOP: `limit_ma` różne od 0 przy kablu A-C lub komputerze; grzeje się ładowarka, kabel lub telefon; telefon nie ładuje.

### Etap 3: host (`echo 3 > $P/mode`), dopiero po 1 i 2

- Bez niczego w porcie: miernik 0 V, `vbus=0`.
- Przejściówka USB-C do USB-A (bez własnego zasilania) i mysz lub klawiatura. Oczekiwane: `VBUS enabled: ~5000000 uV ...`, `USB host`, urządzenie w `dmesg`, na mierniku 4,75-5,25 V. Zanotować `usb present` z tej linii i napięcie z ADC (poniżej 4400000 host sam się wyłączy: `VBUS not held up`).
- Sama przejściówka, bez urządzenia: po około 30 s w logu `no USB device: checking the sink is still there`, krótkie zniknięcie VBUS i powrót. **Jeśli VBUS nie wraca**, PHY nie zgłasza odbiornika ponownie: zapisać to (host po odpięciu urządzenia od przejściówki wymaga wtedy przepięcia).
- Wyjąć mysz z przejściówki (przejściówka zostaje): po 3 s `USB device gone`, VBUS off i z powrotem; włożyć ponownie, mysz działa.
- Odpięcie: `VBUS off`, na mierniku 0 V w ciągu sekundy.
- Następnie: 10 przepięć w obu orientacjach; zamiana przejściówki na ładowarkę (telefon się ładuje, `vbus=0`); uśpienie z myszą (VBUS gaśnie, po wybudzeniu wraca; jeśli nie, przepiąć); `echo 0 > $P/mode` z myszą (VBUS gaśnie); restart z wpiętą myszą (brak VBUS po starcie).
- Uśpienie z myszą kilka razy: w logu nie ma `USB host still up` ani błędów xhci; telefon zasypia.
- Tylko jeśli log mówi `VBUS enabled`, a miernik pokazuje 0 V (host gaśnie z `VBUS not held up`): odpiąć, `echo Y > $P/vbus_switch`, powtórzyć. Gdy VBUS jest bez tego parametru, **nie włączać go** (mogłyby się spotkać dwa źródła 5 V).
- Potem pendrive, na końcu słuchawki USB-C (cyfrowe).
- **Nie używać** hubów z własnym zasilaniem ani kabli rozdzielających zasilanie.
- STOP: jakiekolwiek napięcie na pustym porcie lub dłużej niż sekundę po odpięciu (nie czekać, aż zgasi je kontrola obecności: to znaczy, że zdarzenie odpięcia ginie); `VBUS off: external power` przy zwykłej myszy (prawdopodobnie PMI8994 liczy własny boost; nie wyłączać `present_fault` przed decyzją właściciela); napięcie poza 4,4-5,5 V; powtarzające się ponowienia OTG w logu ładowarki.

### Etap 4: PD (`echo 4 > $P/mode`), osobna decyzja

- Ładowarka USB-C PD: `PD sink contract 5 V <=1500 mA`. Potem dok zasilany: `DR_Swap from the partner`, host, ładowanie.
- `pr_swap`, `ask_pr_swap`, `dr_swap` włączać po jednym.
- STOP: ładowanie cyklicznie się urywa, `hard reset received` w pętli, UC120 przestaje odpowiadać (wtedy wyjąć baterię na 10 s).
