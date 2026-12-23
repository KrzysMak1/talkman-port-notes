# PR-y właściciela -> LineageOS 19.1 (talkman), etap D7-pr

Stan: GOTOWE po recenzji (23.12, po południu). Praca offline, nic nie wgrano, nic nie przetestowane na telefonie. Bez commitów w android-19, bez zmian na GitHubie. Lista plików i sumy dla D9: rozdział "Paczka D7-pr".

## Zrobione
1. PR 24 (dzwonek głośnik + BT SCO): **błąd jest w 19.1**. HAL prosi o ścieżkę `<usecase> speaker-and-bt-sco[-wb]`,
   a `mixer_paths.xml` miał tylko martwe aliasy `... bt-sco[-wb]-and-speaker`. Dodane 14 ścieżek (deep-buffer,
   low-latency, ull/raw, voice/voice2/volte/vowlan; NB i WB), 6 martwych aliasów usunięte. W rozmowie głośnik
   tylko gra (bez SLIM_0_TX: nadajnik zostaje przy mikrofonie zestawu). Głośnik: ścieżka `speaker`
   (TAS2552 Volume 18 = 11 dB) bez zmian. Test `D7-pr/tests/bt_combo_test.py`: stary XML 14 błędów, nowy 0
   (kontrolki sprawdzone w D4-wspolne/src). Testy D2 (hal, fm, route, config) przechodzą.

## Wibracje: ustalenia z Windows (zapis roboczy)

Źródła: `qchwnhaptics8994.sys` (MainOS tego telefonu, analiza w ReVa + llvm-objdump), DSDT (`android-19-port/glance/extract/dsdt.aml`, urządzenie HWN1 `QCOM24A4`), rejestr SYSTEM tego telefonu.

- Sterownik bierze konfigurację z ACPI (`HAPC`), bo `HAPI` = [1,1,1] (trzecie pole != 0 wybiera ACPI; `FUN_00402460`). Gałąź rejestru `...\QCOM24A4\1\Device Parameters\Config` (VibType=0, VibVmax100=282, przyspieszenie 6 ms) NIE jest używana.
- `HAPC` wg kolejności pól w sterowniku: VibType=1 (ERM), VibVmax100=230 (2300 mV), PeakCurrentLimit=1 (800 mA), ShortCircuitDebounce=1 (8 cykli), InternalPWMFreq=1 (505 kHz), PWMCapacitance=1, SlewRate=1, LRASignalType=1 (dla ERM: fala prostokątna), pola LRA auto-res = 0 (brak rezonansu), AutoBrakingEnable=1, BrakePattern=0xFF, BrakeWithMaxVoltageEnable=0, DirectModeAccelerationEnable=1, DirectModeAccelerationDuration=20 (ms, limit 30), PlayRateCode=975 (4875 us).
- Start wibracji z bezczynności (`FUN_00403954`, gałąź r2==0): EN_CTL=0x80, VMAX=31 (3596 mV), PLAY=0x80, po 20 ms timer (`0x403264`) wpisuje VMAX docelowy.
- Siła: intensity 100 -> kod 17 = 1972 mV; intensity 1..99 -> trunc(i * 19,83 / 100) (99 -> kod 19 = 2204 mV). Tryb direct, hamowanie włączone.
- Przyciski dotykowe: `SYSTEM\Touch\Buttons` Duration=25 ms, Intensity=100, Vibrate=1.

### Wibracje: tabela Windows / dziś / po zmianie

| Parametr | Windows (dowód) | 19.1 dziś | Po zmianie |
|---|---|---|---|
| Typ silnika | ERM (HAPC[0]=1; rejestr 0x4C w init 0x402814) | ERM (haptics.dtsi) | bez zmian |
| Częstotliwość rezonansowa, auto-rezonans | brak (ERM, pola LRA=0, 0x4F=0) | brak | bez zmian |
| Siła 100 % | kod 17 = 1972 mV (`0x4039f4 subs r3,#2`) | 2300 żądane = kod 19 = 2204 mV | 1972 mV |
| Siła 1..99 % | trunc(i*19,83/100) kodów | liniowo 116..2300 mV | wzór sterownika, ograniczony do 17 kodów (Windows 89..99 % daje 18..19: NIE 1:1) |
| Przyspieszenie (overdrive) | 3596 mV (kod 31) przez 20 ms przy każdym starcie z bezczynności (0x403afc, timer 0x403264) | brak | tak samo; timer w HAL, nie w sterowniku (NIE 1:1 co do dokładności czasu) |
| Tryb | direct (0x4E bity 5:4 = 0) | direct | bez zmian |
| Fala / PWM | prostokąt, 505 kHz | to samo (DT) | bez zmian |
| Limit prądu / zwarcie | 800 mA, 8 cykli | 800 mA, 8 cykli (DT) | bez zmian |
| Hamowanie | włączone, wzór 0xFF | włączone, DT [00 11 11 11] -> 0x54 (słabsze) | BEZ ZMIAN (wymaga jądra; follow-up) |
| Okres odtwarzania | kod 975 = 4875 us | 5263 us (DT) | BEZ ZMIAN (jądro) |
| Przycisk paska nawigacji | 25 ms, 100 % (`Touch\Buttons`) | CLICK 20 ms | CLICK (siła średnia) 25 ms |
| Powiadomienie (toast) | `v0.2w0.3v0.2w0.1v0.2` (EventSounds) | domyślny wzór AOSP | wzór Windows [0,200,300,200,100,200] w overlay (domyślny i "fallback"; fallback: NIE 1:1, Windows ma jeden skrypt) |
| Klawiatura | brak skryptu wibracji w `Keypress` | wg aplikacji klawiatury | bez zmian |
| Pozostałe efekty Androida (TICK, THUD, POP, HEAVY, DOUBLE) | brak odpowiedników | tylko CLICK | długości dobrane: NIE 1:1 z Windows |
| Minimalny impuls `on()` | brak | brak | 20 ms: NIE 1:1 z Windows |

## Wibracje, Power HAL, reszta PR 27

- Wibracje: HIDL 1.3 z PR 27 w drzewie, przerobiony na model Windows (`vibrator/VibratorCore.*`). Test `vibrator/tests/run.sh`: 28 testów, 0 błędów (ASan/UBSan, TSan); `windowsDrive` nie przechodzi na starym mapowaniu.
- Power HAL: `power/**`, `configs/powerhint.xml`, sepolicy (`get_prop` dwóch właściwości aparatu). `power/tests/run.sh`: 0 błędów; stary HAL z tymi testami: 25 nieudanych kontroli.
- `device.mk`: nowy pakiet wibracji, usunięte deklaracje stepcounter/stepdetector. Jeśli D9 włącza licznik, musi przywrócić te dwie linie i oba XML w swojej paczce (D7 kasuje je z telefonu).
- Narzędzia: `tools/perf` przeniesione (14 testów OK); `tools/haptics` przycięte do odtwarzania efektów (3 testy OK), bo strojenie dotyczyło odrzuconego modelu.
- Nie przeniesione: liczniki kroków, DMP, hunki extract i proprietary-files (D9); zram/LZ4 i `-O2` (zależą od jądra); overlay SystemUI (usuwa tylko nieużywany zasób).
- Napięcia: praca ciągła spada z 2204 do 1972 mV. Impuls startowy 3596 mV przez 20 ms jest ponad dotychczasowe maksimum; dowód z Windows: `FUN_00403954` i timer `0x403264`.

## PR 6 / 10 / 16

- PR 6 (NMEA): PRZENIESIONY w prostszej formie. Błąd w 19.1: ścieżka modemowa (`libloc_api_v02.so`, `LocApiV02::reportNmea` podaje `strlen`; `LocEngReportNmea` kopiuje dokładnie tyle bajtów bez NUL), a `Gnss.cpp` czytał do `length+1`. ASan na starej pętli: heap-buffer-overflow. Nowe `gnss/1.0/default/NmeaSentence.h` nie czyta poza `length`, dokleja `\n` po `\r` (ścieżka AP). Testy `gnss/1.0/default/tests/run.sh`; build `gnss@1.0-impl.talkman` OK.
- PR 10 (pojemność baterii): JUŻ JEST. `health/HealthImpl.cpp` przypina `bms/charge_full_design` i filtruje ±20 %; `device.mk` buduje `health@2.1-impl-talkman`. PR dotyczy tylko 24.
- PR 16 (tekst diagnostyczny GNSS): ODRZUCONY dla 19.1. Błąd (`std::max` zamiast `min`) jest w kodzie, ale nieosiągalny: GPS dla msm8992 to `hardware/qcom/gps/msm8994`, jego `loc_get_extension` nie zwraca `GPS_DEBUG_INTERFACE`, więc `GnssDebug` nie powstaje (`Gnss::getExtensionGnssDebug`).

## Żyroskop (PR 27)

- `sensors_hal.c`: `GYRO_CONFIG_1` 0x01 -> 0x07 (±2000 °/s), 131 -> 16,4 LSB/(°/s), rozdzielczość 0,001064 rad/s. Test `D7-pr/tests/gyro_test.sh` (prawdziwy HAL, symulowany układ): nowy 0 błędów, stary 8 (ucina na 250 °/s). Harness ALS z D5 nadal przechodzi.
- Kompromis: zliczenie 8 razy grubsze niż dotąd.

## Tabela PR

| PR | Wynik | Dlaczego |
|---|---|---|
| 2 | już jest | 19.1 jest źródłem tych wartości (krzywa jasności, IDC); jasność obejmuje D5. |
| 3 | już jest | W `camera/` 19.1 nie ma odwołań do `msft/cityman`. |
| 4 | już jest | 24 przywraca HAL czujników z 19.1; w 19.1 nie ma eksportów GPIO ani deklaracji HiFi i temperatury. |
| 5 | już jest | `WCNSS_qcom_cfg.ini`: `gNumRxAnt=2`, `gEnable2x2=1`. |
| 6 | PRZENIESIONY | Odczyt 1 bajt za buforem NMEA w 19.1 (ASan). |
| 7 | już jest | 19.1 jest źródłem routingu głośnika mono i podwójnego toru. |
| 8 | tylko 24 | Kontrola nagłówków aparatu przy migracji HAL. |
| 9 | tylko 24 | Skrypt `manifests/setup.sh`. |
| 10 | już jest | `health/HealthImpl.cpp` przypina pojemność z `bms`. |
| 11 | tylko 24 | 19.1 nie ma HAL `radio/config`. |
| 12 | już jest | `config_deviceLightCapabilities=67`. |
| 13 | tylko 24 | Pakowanie lokalnego źródła PN547 dla drzewa 24. |
| 14 | tylko 24 | Przenoszenie HAL aparatu 19.1 na R1. |
| 15 | już jest | `hwc_vsync.cpp` ma płaską tablicę `pfd_all`. |
| 16 | odrzucony | Błąd w kodzie nieosiągalny na msm8994. |
| 17 | tylko 24 | Skrypt przygotowania źródeł. |
| 18 | tylko 24 | 19.1 ma oba tryby od początku; kolory prowadzi D6. |
| 19 | nie przenosić | Jądro 19.1 przyjmuje `QUAT_MI2S_RX` jako echo reference (`msm_routing_ec_ref_rx_put`, case 9). |
| 20 | tylko 24 | `device.mk` 19.1 nie żąda tych modułów RIL. |
| 21 | tylko 24 | Wybór stosu NFC (APEX) w Androidzie 17. |
| 22 | przeniesiony (w ramach PR 27) | Usunięte deklaracje kroków; D9 może je przywrócić z licznikiem. |
| 23 | tylko 24 | Adapter wibracji 24; 19.1 dostaje HAL 1.3. |
| 24 | PRZENIESIONY | Brak ścieżek `speaker-and-bt-sco` w 19.1. |
| 25 | tylko 24 | Wybór jądra w skrypcie przygotowania. |
| 26 | już jest | Recovery ma `health@2.0-impl-default.recovery` z `base_vendor.mk`. |
| 27 | częściowo | Żyroskop, Power HAL, wibracje, deklaracje, narzędzia; bez kroków i opcji jądra. |

## Paczka D7-pr

Katalog: `k19-port/D7-pr/deploy/` (`deploy.sh [check|deploy|rollback]`, `rollback.sh`, `switch.sh`, zmienna `LUMIA`). Test na atrapie adb: `D7-pr/tests/deploy_test.sh`, 37/37.
Stan telefonu od 23.12 13:16: W13b + D4 + D2. Kolejność dalej: D5, potem D7. D9 dopiero po D7 (jego baza = kolumna "po D7"). D6 i D8 nie mają wspólnych plików.
`deploy.sh` sprawdza bazę (po D5), `prereq.sha256` (pliki W13b, D2 i D5, których D7 nie podmienia) i `prereq-boot.sha256` (jądro D4; `D7_SKIP_BOOT=1` pomija).
Przełączanie: pliki idą do `.d7stage` na tej samej partycji (poza katalogami czytanymi przez init, libvintf i PackageManager), dostają właściciela i etykietę z `attrs.txt`, a `switch.sh` na telefonie najpierw usuwa stare (w tym fragment VINTF 1.0), potem przenosi nowe i po błędzie cofa. Po błędzie: "NIE RESTARTUJ, uruchom rollback.sh".
`rollback` działa też z recovery (montuje `vendor` i `system` w `/mnt/d7*`); `deploy` tylko z systemu. Przy wgranym D9 rollback odmawia ("najpierw cofnij D9"); przy innych obcych plikach także, chyba że `D7_FORCE=1`.
Po wgraniu restart (sepolicy, VINTF, zasoby).

Sumy SHA-256 (pełne także w `base.sha256` i `new.sha256`):

| Rodzaj | Plik | Przed (po D5) | Po D7 |
|---|---|---|---|
| mod | `vendor/etc/mixer_paths.xml` | `52d1a9b756e103f1bcd18d76a788ad8f3ecc90be09aa693525db4ec67e781eaf` | `36c6b9fcb01dea77930405d4b88abe84e995204f02475cc88f19ca098f25a72a` |
| mod | `vendor/lib/hw/sensors.talkman.so` | `b5ab2f3e4c2c733d806f39591932bd342e34ab1eb3d34f6eec3fa3a8d3af5d1e` | `c9bfde4e4b7fd006d28f352f0c91d4a06fedb9a79277d02a4169bcdcaeafd7f8` |
| mod | `vendor/lib64/hw/sensors.talkman.so` | `4aee13f4f0346ba893442c820e8ad60c74d37aa610151ecd4035a0b7478df71f` | `55c453eeedf91d0f9c898f7b3fdf94a8891647ba70d4a115c643a556c3bc20b2` |
| mod | `system/framework/framework-res.apk` | `3c0c8f8fafd83e5680aad0830a7b87ac5567983d72c146883a2ee701473e2c8b` | `468bb156c7c3a29ac5dbf8d08601063dfbabc5e705390aebe8bf32ce98a6a94b` |
| mod | `vendor/etc/selinux/precompiled_sepolicy` | `8192f53efc7018b9890e061750ccfb593b3a4fd36d73fbe7e3394c869f3e5b40` | `28e390705207776b5b707ea9feb2b1daa0db91825d2bfffdb847cc664de79caa` |
| mod | `vendor/etc/selinux/vendor_sepolicy.cil` | `084f05f6a8b4061b7db2e5f0ff4223fc3ad97afab274f2cd006516c135e1e2f1` | `f53e38133ad0b7f4c9b6aed4cd25ad22d933c6e49882505058ccf9ded68b4c8a` |
| mod | `vendor/etc/selinux/vendor_file_contexts` | `5641eb7603e63a0ac2d466ed5e9b106797051f670bae778e4385be3ffa9513c2` | `795993a4bc63b097ce7bd84b0d866f075c5e38509eee94cef6e3b12157885b80` |
| mod | `vendor/etc/selinux/vendor_property_contexts` | `95a0eb4d294ad231708471e982f87cf095401303a32d3a788c8c35a4f3759a39` | `c5edb6c21b92bde44db42cda1773645b427fd0bd36588ddf4e71449267c58732` |
| mod | `vendor/bin/hw/android.hardware.power@1.0-service.talkman` | `7b5c73a64913782de1cadc780413e4e6c00d7a799d4c4a8ef649edd74c9b1043` | `ba68cf8a0a4ffbcbe5697ac135c360a37754437f95348dfdf80b2a9e05000010` |
| mod | `vendor/etc/powerhint.xml` | `f4711f2f954ab93fab8acff2235d73ab61e05339dfd13fc5bf7edb745fabd697` | `b8768d0868d31974ca15644de9ea81be484c8dbe921442aa0a32a5cab2912753` |
| mod | `vendor/lib/hw/android.hardware.gnss@1.0-impl.so` | `337b67b7b5ab7e8324b98639f6c2366af9b2c2f5d5bfdd18e4d387e0224a3db4` | `45e0fa94d59477b8ad672b1eb18a498006bc1defe3dffbbd32c06a1c77dc1728` |
| mod | `vendor/lib64/hw/android.hardware.gnss@1.0-impl.so` | `d85c3fcfc30c9c14ea0275c095650b1a889c97af0485a7be30bebbeec3b556eb` | `945bb2a3f4383f78b8fa5fe102a3d075eadf9b1dbfd5adc110ae58d5780691b8` |
| add | `vendor/bin/hw/android.hardware.vibrator@1.3-service.talkman` | `-` | `2343d234b352a20655f69281fba7b1dfbcc4180d3e4151983e2a83638fe30a58` |
| add | `vendor/etc/init/android.hardware.vibrator@1.3-service.talkman.rc` | `-` | `93070f6c2d872da16b4741629b88896389c2bbd7377dfb86f445ae4125c89411` |
| add | `vendor/etc/vintf/manifest/android.hardware.vibrator@1.3.xml` | `-` | `65bdff75b4771ba3a28d1346dd4de0838ab1db53cde4221370dd759c7432cca8` |
| del | `vendor/bin/hw/android.hardware.vibrator@1.0-service.talkman` | `0077e683be6490f6dbdfacd0f7db0128ddffe4b3c26bf70caeae4abc46538433` | `-` |
| del | `vendor/etc/init/android.hardware.vibrator@1.0-service.talkman.rc` | `37cb75850563f007af80be4d79b36fb1a982a18dffb67839a4ed04775d83ef0e` | `-` |
| del | `vendor/etc/vintf/manifest/android.hardware.vibrator@1.0.xml` | `e76c8a032abb0f369325eb3404eaf92a12210564efff1ce54916dedab2c7e79f` | `-` |
| del | `vendor/lib/hw/vibrator.talkman.so` | `57a683da70b6a87a6cdf100a829f9cb84859942bbe4100929c513ea3f71fdb0f` | `-` |
| del | `vendor/lib64/hw/vibrator.talkman.so` | `da31603f27ba937034be88dab9f31891b43023e53303827d402feede6abbf7f8` | `-` |
| del | `system/etc/permissions/android.hardware.sensor.stepcounter.xml` | `dfbb4e8b499d63bf387dfac27f2e4ef91e85318bb1cb82a834b671c667eaf8b8` | `-` |
| del | `system/etc/permissions/android.hardware.sensor.stepdetector.xml` | `246de98eb3ee0a26ddb568aeefba42ca154ca31a4e112f1c11fcec49ce56b5ef` | `-` |

Bez zmian (identyczne z telefonem): rc Power HAL, `vintf/manifest.xml`, `compatibility_matrix.xml`, pozostałe pliki sepolicy.

Pochodzenie plików "po D7": zamrożone w `D7-pr/built/` (`make-deploy.py` czyta tylko stąd, nie z `out/`). `sensors.talkman.so` z `D7-pr/build-sensors.py D7-pr/sensors-src` (D5 + żyroskop, BEZ kodu D9; ta sama metoda ze źródeł D5 daje bibliotekę D5 bajt w bajt). Wibrator z builda 23.12 13:20, reszta z builda ok. 09:00.

**Zmienione sumy po recenzji (dla D9): tylko jedna**, `vendor/bin/hw/android.hardware.vibrator@1.3-service.talkman`: `b0d21b0d41a90bbd…` -> `2343d234b352a206…`. Baza, lista plików i pozostałe sumy bez zmian; pliki, na których stoi D9 (sepolicy, `sensors.talkman.so`), są takie same.

## Build i testy

- Build (flock, `-j6`): wibrator 1.3, power, GNSS impl, `sensors.talkman`, `selinux_policy`, `framework-res`, mixer, powerhint: udany. `checkvintf --check-compat`: COMPATIBLE.
- `framework-res.apk` różni się od wersji z D5 tylko dwiema tablicami wzorców wibracji i podpisem.
- Sepolicy różni się od stanu po W12 tylko wpisami wibratora i dwoma `get_prop` dla Power HAL.
- Testy po zmianach, wszystkie rc=0: wibrator 28/0, power 0 błędów, GNSS 0, żyroskop 0, BT 14 ścieżek/0, D2 (hal, fm, route, config), haptics 3, perf 14, ALS z D5, paczka 37/37. Na starym kodzie padają: GNSS (ASan), żyroskop (8), BT (14), power (25), wibrator (`windowsDrive`, trzy wzorce szybkich restartów, próg postoju, poziom w legacy).

## Działa od razu / za opcją

Od razu: dzwonek na głośnik i BT, żyroskop ±2000 °/s, Power HAL, wibracje wg Windows z HIDL 1.3, wzór powiadomień, poprawka NMEA.
Właściwości (w `vendor/build.prop` albo `setprop` jako root i restart `vendor.vibrator-1-3`):
`ro.vendor.talkman.vib.kick_ms` 0..30 (domyślnie 20; 0 = bez impulsu 3596 mV), `min_pulse_ms` 0..100 (20), `effect_scale_pct` 50..200 (100), `legacy=1` (stare mapowanie).

## Ryzyka

- Nic nie było na telefonie. Siła i długości wibracji nie były odczute.
- 3596 mV przez 20 ms: tak robi Windows, ale timer jest w HAL, nie w sterowniku; impulsy krótsze niż 20 ms idą w całości na 3596 mV (najwyżej 30 ms). Impuls tylko po co najmniej 100 ms postoju (NIE 1:1 z Windows), więc najwyżej 17 % czasu przy domyślnych 20 ms (23 % przy `kick_ms=30`). Gdyby usługa padła w trakcie, poziom w rejestrze zostaje do jej restartu (silnik i tak staje po czasie `enable`).
- Zegar impulsu: warunek na `CLOCK_MONOTONIC` (cofnięcie zegara ściennego go nie wydłuża); bez testu na hoście, sprawdzone importami binarki (brak `system_clock`).
- Skrypt paczki w recovery sprawdzony tylko na atrapie: montowanie partycji i `chcon` w prawdziwym recovery niepotwierdzone.
- Hamowanie i okres odtwarzania nadal z DT, inne niż w Windows (wymaga jądra).
- Żyroskop: zliczenie 8 razy grubsze (0,061 °/s), więc możliwy większy szum przy małych ruchach.
- `deploy.sh` kasuje pliki; kopie są w `phone-backup/` obok skryptu, `rollback.sh` je przywraca.

## Do sprawdzenia na telefonie

1. `deploy.sh check`, potem `deploy`, restart; `logcat | grep -i 'avc\|vibrator\|power'`, `lshal | grep vibrator` (1.3).
2. Wibracje: klawisze nawigacji, długie naciśnięcie, powiadomienie; czy nie za mocne lub za słabe (`kick_ms=0` do porównania).
3. Dzwonek przy sparowanym zestawie BT: słychać głośnik i słuchawkę; w rozmowie bez zmian.
4. Żyroskop: szybki obrót powyżej 250 °/s nie jest ucięty; w spoczynku ok. 0.
5. GNSS: NMEA w aplikacji testowej kończy się `\r\n`, brak śmieci i restartów usługi.
6. Ładowanie, wybudzanie, aparat (zmienił się Power HAL).
