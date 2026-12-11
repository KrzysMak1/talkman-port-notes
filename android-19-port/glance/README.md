# Glance dla Lumii 950 RM-1104 (Talkman)

**Wynik: analiza Windows, bez zmian w ROM-ie.** W `oempanel.sys` znalazłem ścieżki wejścia i wyjścia z Glance przypisane do Duke (`0xdd`). Składają one w czasie pracy pakiety DSI oraz operacje miniportu i PMIC. Udało się ustalić część pakietów i dwa opóźnienia. Do bezpiecznego portu brakuje potwierdzenia pełnego przebiegu na tej rewizji panelu, w tym kolejności operacji zasilania i przesyłania obrazu. Zgodnie z warunkiem zadania zatrzymałem się na analizie. Nie ma patchy, ponieważ żadne repozytorium projektu nie zostało zmodyfikowane.

## Źródła Windows

| Źródło | Ustalenie |
| --- | --- |
| Pełny obraz `original-Windows-RM1104-full.img` | GPT wskazuje DPP na `0x200000` i MainOS na `0x0a800000`. `0.DPP.fat` oraz `36.MainOS.ntfs` z `windows-display-20261125` są bajtowo zgodne z tymi zakresami obrazu. Sprawdzenie i sumy w [partition-provenance.txt](partition-provenance.txt). |
| `PLAT:/ACPI/dsdt.aml` i `ssdt.aml` | Początki plików w obrazie `0x074e0800` i `0x0750e000`. DSDT opisuje urządzenie `DISP` o `_HID` `MSHW1004` (offset pliku `0x1d137` dla identyfikatora). Bufor `PCFG` zawiera XML od `0x1f927` do terminatora `0x21256`, czyli od `0x07500127` w obrazie. Profil `LS062R1SX01` jawnie identyfikuje panel Hapanero, a `DSIInitSequence` i `DSITermSequence` są wewnątrz komentarza XML. Obie tablice ACPI mają poprawne długości i sumy kontrolne. [XML z PCFG](extract/Hapanero-PCFG.xml) |
| UEFI, BACKUP_UEFI, PLAT i EFIESP | Przeszukanie surowych partycji po znacznikach ASCII i UTF-16LE znalazło jeden `PanelName` i jeden `DSIInitSequence`, oba w powyższym PCFG. To sprawdzenie obejmuje jawne ciągi w obrazie. Moduły firmware spakowane wewnątrz UEFI pozostają poza wynikiem tego skanu. |
| `DPP:/MMO/Display` i `DPP:/MMO/Label` | Dwa pliki pomiarów fabrycznych `pureDispCalProd.bin` (1104 B) i `linearDispCalProd.bin` (544 B). `panel.ver` ma 16 B (`15 00 00 00 34 04 00 00 a1 01 00 00 ba 00 00 00`), a `panelmdcl.ver` zawiera wersję `WindowsPhonePanelActivity 2015.39.873.0`. Dane identyfikacyjne i kalibracyjne nie dają tabel przejścia Glance. |
| `MainOS:/Windows/System32/Drivers/ColorData.bin` i `SOFTWARE` | Wpis `0x00fe00dd` w katalogu rekordów na `0x1d8`. Suma bajtów rekordu `[0x1c608, 0x209cc)` wynosi `1310111` i zgadza się z `OEM\Nokia\Display\ColorAndLightProperties\ColorCalibrationChecksum`. To wiąże typ `0xdd` w sterowniku z kalibracją z tego obrazu. `SOFTWARE` zawiera również `OEM\Nokia\Display\Lpm` (komórka NK z sygnaturą na `0x10d73d4`), `APIVersion=1.0`, `OPR_Low=95`, `OPR_Med=400`. `QCOM\Drivers\DxKMD\Miniport\PanelOverride` podaje `1440×2560`. [Zrzut wartości](registry-lpm.txt) |
| `MainOS:/Windows/System32/config/SYSTEM` | Aktywny `ControlSet001\services\MmoPanel` (sygnatura NK na `0xed1fc`) wskazuje `oempanel.sys`. W `Parameters\Settings` (NK `0x4b9bfc`) są m.in. `HwPlatform=2`, `Flags=0`, `LIGHT_GlanceBrightness_Pct=10`. `DriverDataBase` wiąże `oempanel.inf` z `ACPI\MSHW1004`. [Wyciąg rejestru](registry-system-display.txt) |
| `MainOS:/Windows/System32/Drivers/qcdxkm8994.sys` | Nazwy pól konfiguracji `DSIInitSequence` (`0xd9430`), `DSITermSequence` (`0xd9480`), `DSIStatusSequence` (`0xd94d0`), `DSIEnterULPSPowerDown` (`0xd8080`) i `BacklightLowPower` (`0xd9840`). Są to nazwy pól obsługiwanych przez miniport. W rejestrze `PanelOverride` odczytałem tylko szerokość i wysokość. |
| `MainOS:/Windows/System32/GlanceService.exe` i `NlpmService.dll` | `GlanceService.exe` (MFT 6513) ma pusty główny strumień NTFS i zawartość w `WofCompressedData`. Odtworzyłem PE ARMv7 do `extract/` z 144 bloków XPRESS po 4096 B. Są odwołania do `LPMDisplayOpen`, `LPMDisplayClose`, `LPMDisplayPresentParameters`, od `0x27aba` w odtworzonym pliku. `NlpmService.dll` (MFT 15660) zawiera m.in. diagnostykę odczytu właściwości i aktualizacji bufora panelu (`0x42e20`, `0x40e84`, UTF-16LE). `MPAP_glancescreen_01.provxml` i `mxipupdate_glancescreen_01.provxml` zawierają konfigurację instalacji aplikacji Glance. [Lista plików MainOS z numerami MFT](mainos-display-files.txt) |

## Co wynika z `oempanel.sys`

Sterownik z `MainOS:/Windows/System32/Drivers/oempanel.sys` (MFT 9504, PE ARM Thumb) i `oempanel_etw.dll` (MFT 9447) są w `extract/`. Poniżej adresy kodu podaję jako VA z `llvm-objdump`. Dla podanych adresów w `.text` offset pliku to `VA − 0x400c00`. Przykładowo `0x4235b2` odpowiada offsetowi `0x229b2`. Napisy są opisane offsetami pliku. [Deasemblacja Thumb](extract/oempanel.disasm.txt)

| Przebieg | Dowód w sterowniku |
| --- | --- |
| Rozpoznanie typu | W tablicy skoków zaczynającej się na `0x42561c` indeks `0xdd−0xdc` kieruje do kodu, który ładuje `0x433118` (`Duke`, offset `0x32518`). W arytmetyce skoku Duke przy wejściu do Glance `0x4231f2 + 2 × 0x01e0 = 0x4235b2`. |
| Wejście | Napis `ScreenSaverEntryStart` na `0x315f0`, wywołanie generatora `0x422fa4` z `0x416fe8`. W gałęzi Duke `0x4235b2–0x423646` generator dopisuje pakiety DCS krótkie o typie `0x05`, polecenia `0x39` i `0x12`, oraz długi pakiet typu `0x39`, polecenie `0x30` i cztery bajty początku i końca zakresu wierszy z argumentów. `0x423632` wywołuje `0x41bce4`, który warunkowo przygotowuje adresowanie `0x2a` i `0x2b` przez `0x41bbd4`. Dalej są rekord wewnętrzny `0xf0` i `AppendPmicSet(0x54)` (`0x423642`). `0x415ed6–0x415ee2` kieruje rekord `0xf0` do funkcji miniportu, a `0x416010` kieruje operację PMIC do `0x42aed4`. `0x54` jest maską ustawień PMIC. |
| Stan poprzedzający wejście | `0x423098–0x4230bc` zależnie od stanu może dodać `0x28`, oczekiwanie na synchronizację i wywołanie generatora Duke `0x427778` przez `0x4279a0`. Ten generator zawiera m.in. `F0 5A 5A`, `B0 02`, `F2` z parametrem zależnym od danych bieżących oraz `F0 A5 A5`, po którym dopisuje 20 ms oczekiwania (`0x42795e–0x427996`). Wspólna ścieżka od `0x42372c` dołącza `0x53` i zmianę jasności `0x51`. Parametry zależą od gałęzi oraz wyliczonej jasności. |
| Wyjście | Napis `ScreenSaverExitStart` na `0x316d8`, wywołanie generatora `0x423830` z `0x417108`. Dla Duke `0x423842–0x423850` dopisuje przed poleceniami opóźnienie 42 ms (`0x2a` jako argument `FillDelaySequence` pod `0x419d30`). Widać zmianę jasności przez helper `0x422d68`, pakiet typu `0x15` z danymi `53 04` na tej gałęzi (`0x42392a–0x423986`), a następnie pakiety typu `0x05` z poleceniami `0x13` i `0x38` (`0x4239c6–0x423a4e`). Jednostkę opóźnienia potwierdza wykonanie rekordu typu 5 w `0x415c06` i mnożenie przez `10000` dla podstawy czasu 100 ns w `0x41536e–0x41537a`. |
| Dwa łącza i stany Windows | `0x40e9fa–0x40ea08` dla `0xdd` dodaje `0x30000` do flag przekazywanych dalej. `oempanel_etw.dll` rozróżnia `ELowPowerModeIdle`, `ELowPowerMode`, przejścia z/do off, idle i on (UTF-16LE od `0x3674`) oraz zawiera zdarzenia `SendCmdBuf`/`ReadCmdBuf` (`0x964`/`0xa54`). Same flagi i nazwy zdarzeń nie ustalają kolejności fizycznych transmisji po obu DSI dla konkretnego wejścia i wybudzenia. |

Nie ustaliłem kompletu parametrów potrzebnych do przeniesienia sekwencji. W szczególności potrzebne są wartości runtime pól, które wybierają gałęzie przy `0x42309c`, `0x42372c` i `0x4238e0`, współrzędne widocznego obszaru i moment podania pierwszej klatki, konfiguracja DSI przy wejściu i wyjściu oraz warunki przywrócenia PMIC po rekordzie `0x54`. Potrzebny jest ślad działającego Windows dla przejść ON → Glance, Glance idle ↔ aktualizacja, Glance → ON i Glance → OFF, z treścią, czasem i łączem pakietów oraz zmianami LAB/IBB/SWIRE. Zebrane fragmenty nie wystarczają do zbudowania bezpiecznej listy bajtów dla MDSS. Ryzyka to pozostawienie aktywnego prostokąta w nieprawidłowym stanie, utrata klatki lub synchronizacji TE przy LP2, czarny ekran po wybudzeniu i niewłaściwa konfiguracja zasilania OLED.

## Obecna ścieżka Androida i zachowanie awaryjne

- `device/msft/talkman/BoardConfig.mk:44` wybiera `msm8992`. `hardware/qcom/display/Android.mk:9` dobiera implementację HWC z `msm8994`. `hardware/qcom/display/msm8994/libhwcomposer/hwc.cpp:479` mapuje `DOZE` i `DOZE_SUSPEND` na `FB_BLANK_VSYNC_SUSPEND`, a ioctl `FBIOBLANK` jest na linii 503. Faktyczny katalog HWC jest poza listą plików przydzielonych do zadania (`hardware/qcom-caf/msm8994/display` nie istnieje). Dla przyszłego portu zmiana w pliku spoza przydziału byłaby potrzebna, jeśli HWC ma rozróżniać oba stany. Wówczas w `hwc_setPowerMode` pozostawić `FB_BLANK_VSYNC_SUSPEND` dla `DOZE` i użyć `FB_BLANK_NORMAL` dla `DOZE_SUSPEND` wyłącznie po potwierdzeniu obsługi LP2 przez kernel dla aktywnego panelu. Gdy obsługa jest niedostępna, oba tryby dalej przekazują `FB_BLANK_VSYNC_SUSPEND`.
- `kernel/mmo/msm8994/drivers/video/msm/mdss/mdss_fb.c:70` i `:1652` mapują te wartości odpowiednio na `LP1` i `LP2`. `mdss_mdp_intf_cmd.c:1250` i `:1306` ustawiają przejścia i zdarzenia panelu, a `:1262` zatrzymuje zegary interfejsu przy LP1 → LP2. `mdss_dsi.c:871` i `:924` wywołują `low_power_config` przy wyjściu i wejściu. `mdss_dsi_panel.c:700` aktualizuje tylko `blank_state`. W używanym MDSS nie ma parsera `qcom,mdss-dsi-lp-mode-on/off`.
- `kernel/mmo/msm8994/arch/arm64/boot/dts/mmo/panels/dsi-panel-duke-wqhd-dualdsi-cmd.dtsi:75` i `:164` definiują zwykłe on/off obu DSI. Komentarz `set_idle_on` przy końcówce off (`:99`, `:188`) nie stanowi dowodu sekwencji Glance. W prekompilowanym Talkman DTB zawartość off kończy się na poprawnym pakiecie wyłączenia opisanym w `compat/README.md:3`.
- `device/msft/talkman/BoardConfig.mk:93` ustawia `TALKMAN_COMPAT_DTBS=1`. `kernel/mmo/msm8994/arch/arm64/boot/Makefile:29` wybiera oba snapshoty, a `:45` dołącza je do `Image.gz-dtb` po `sha256sum -c`. Sprawdziłem obydwie sumy i zdekompilowałem Talkman DTB. W obu węzłach Duke są właściwości on/off i synchronizacji DSI, brak właściwości LP panelu. Sama zmiana `.dtsi` nie trafia do tego obrazu. Po zweryfikowaniu sekwencji należałoby wprowadzić te same właściwości do źródła i obu węzłów Duke w `talkman-camera-duke.dtb`, zaktualizować jego wpis w `SHA256SUMS` i zweryfikować różnicę semantyczną całego DTB.
- Kod i dane startowe zachowują dotychczasową ścieżkę. `device/msft/talkman/overlay/frameworks/base/core/res/res/values/config.xml:229` pozostawia AOD jako opcję domyślnie wyłączoną. Brak eksperymentalnych pakietów DSI i zmian szyn zasilania oznacza, że badanie nie wprowadza nowej ścieżki startu ani wybudzenia. Docelowo obsługę należy włączać dopiero przy kompletnych, poprawnie sparsowanych danych dla aktywnego panelu i obu wymaganych łączy. Nie stwierdziłem potrzeby zmiany `mmo_defconfig` na tym etapie.

## Testy na telefonie dla koordynatora

Polecenia zapisują punkt odniesienia dla obecnego Androida. Przed uruchomieniem odblokować ekran i odsłonić czujnik zbliżeniowy. Obserwować, czy SystemUI pokazuje zegar, aktualizuje minutę i wraca do ekranu blokady. Powłoka przy wyjściu przywróci poprzednie ustawienie AOD. Polecenia wymagające uprawnień, np. `dmesg`, można wykonać w powłoce z uprawnieniami root na `userdebug`.

```bash
old_aod=$(adb shell settings --user current get secure doze_always_on | tr -d '\r')
restore_aod() {
    if [ "$old_aod" = null ] || [ -z "$old_aod" ]; then
        adb shell settings --user current delete secure doze_always_on
    else
        adb shell settings --user current put secure doze_always_on "$old_aod"
    fi
}
trap restore_aod EXIT

snapshot() {
    adb shell cat /sys/class/graphics/fb0/show_blank_event
    adb shell dumpsys display | grep -Ei 'DOZE|mScreenState|mDisplayState|state (ON|OFF)'
    adb shell dumpsys power | grep -Ei 'Wakefulness|Display Power|mHoldingDisplaySuspendBlocker'
}

adb shell settings --user current put secure doze_always_on 0
adb shell input keyevent KEYCODE_SLEEP
sleep 10
snapshot
adb shell input keyevent KEYCODE_WAKEUP
sleep 2
snapshot

adb shell settings --user current put secure doze_always_on 1
adb shell input keyevent KEYCODE_SLEEP
sleep 10
snapshot
sleep 65
snapshot
adb shell input keyevent KEYCODE_WAKEUP
sleep 2
snapshot

adb shell logcat -d -b system -b main -t 1800 | grep -Ei 'doze|DisplayPower|FBIOBLANK|hwcomposer'
adb shell dmesg | grep -Ei 'mdss|dsi|underflow|pingpong|TE timeout|esd' | tail -120
```

`show_blank_event` odczytuje stan MDSS (0 OFF, 1 ON, 2 LP1, 3 LP2, `mdss_panel.h:99`). W obecnym HWC oczekiwany stan dla stabilnego AOD to 2, nawet gdy Android raportuje `DOZE_SUSPEND`. Po przyszłej zmianie wykonać test ponownie. Sprawdzić zegar w LP1, zachowanie obrazu w LP2, odświeżenie po przejściu LP2 → LP1 i powrót do ON bez błędów `FBIOBLANK`, DSI, zawieszenia lub czarnego ekranu. Powtórzyć co najmniej 20 cykli, w tym wybudzanie podwójnym stuknięciem, powiadomienie w AOD, powrót z kieszeni i uśpienie z wyłączonym AOD. Potwierdzić pełne wygaszenie oraz ponowny start. Na obrazie bez danych LP potwierdzić działanie jak w punkcie odniesienia.

Pobór zmierzyć przy odłączonym USB, po ustabilizowaniu stanu i przy porównywalnych jasności, temperaturze panelu i treści zegara. W lokalnej powłoce telefonu uruchomić poniższą próbkę osobno dla OFF, obecnego AOD oraz przyszłego LP i od razu uśpić ekran. Obliczyć medianę z końcowych 60 s w żądanym stanie. Przy ocenie różnicy względem Windows porównać wyniki z niezależnym pomiarem na zasilaniu bateryjnym. Stan LP1/LP2 sam w sobie nie potwierdza spadku poboru.

```sh
(
    sleep 30
    for i in $(seq 1 90); do
        printf '%s ' "$(date +%s)"
        for p in /sys/class/power_supply/battery/current_now \
                 /sys/class/power_supply/bms/current_now \
                 /sys/class/power_supply/battery/voltage_now; do
            [ -r "$p" ] && printf '%s=%s ' "$p" "$(cat "$p")"
        done
        printf '\n'
        sleep 1
    done
) > /data/local/tmp/glance-power.txt 2>&1 &
```

## Weryfikacja na hoście

- Bajtowe porównanie DPP i MainOS z pełnym obrazem przeszło. Sumy SHA-256 i położenie tablic ACPI są w `partition-provenance.txt`.
- Odczyt NTFS i FAT, identyfikacja PE ARMv7, rekonstrukcja `GlanceService.exe`, walidacja JSON i XML oraz kontrola sum ACPI przeszły. `iasl` jest niedostępny. XML z bufora AML wydobyłem bezpośrednio z `PCFG`.
- `llvm-objdump` i sprawdzenie bajtów potwierdziły mapowanie `0xdd` na Duke, adres gałęzi wejściowej i typy rekordów opóźnienia oraz PMIC. Sprawdziłem zgodność rekordu `ColorData.bin` z sumą w rejestrze.
- `sha256sum -c SHA256SUMS` potwierdził oba DTB, `dtc` odczytał węzły Talkman. Nie kompilowałem Androida ani jądra. Nie używałem telefonu. Wskaźniki `.git` jądra i device tree prowadzą do nieobecnych katalogów projektów, więc porównanie z HEAD było niedostępne. Żaden z tych plików nie był edytowany w tym zadaniu.
