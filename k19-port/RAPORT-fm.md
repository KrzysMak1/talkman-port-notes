# FM w Lumii 950 (talkman) / LineageOS 19.1

Stan (2026-12-22): część możliwa bez telefonu zrobiona. **Nic nie sprawdzone na sprzęcie.**
FM jest domyślnie wyłączone.

## Odpowiedź: czy jest odbiornik

W projekcie płyty jest: **Silicon Labs Si47xx na I2C, nie Rome/QCA6174 i nie SLIMbus.** Że
układ jest przylutowany w tym egzemplarzu, dowiedzie dopiero odpowiedź na I2C.

| Co | Wartość | Dowód |
|---|---|---|
| urządzenie ACPI | `FMSL`, `_HID QCOM24B1` | `android-19-port/glance/extract/dsdt.aml`, 0x288a0 |
| magistrala | I2C 0x11, 400 kHz, `\_SB.IC11` = 0xf9967000 (i2c_5) | tamże, `I2cSerialBus` |
| przerwanie / reset | TLMM 9 (zbocze, aktywny niski) / TLMM 93 | tamże, `GpioInt`, `GpioIo` |
| zasilanie | `PPP_RESOURCE_ID_PMIC_GPIO_DV1` (wspólne z BT, u nas `bt_vreg` 3,3 V) | PEP `\_SB.FMSL`, 0x139f9 |
| sterownik | usługa `qcfmsltransport`, `ACPI\QCOM24B1\2&daba3ff&0` | rejestr SYSTEM z `36.MainOS.ntfs` |
| miniport | `qcfmslminiport.dll`, symbole `si47xx_*` | `Control\Tuner\Audio\FmRadio\MiniportDll` |
| zegar | zewnętrzny RCLK, domyślnie 32768 Hz | `POWER_UP 01 40 B0`, brak `REFCLK` |
| dźwięk | cyfrowe I2S, PRI MI2S GPIO 65/66/67, dalej ADSP i SLIMbus do WCD9330 | PEP `...ADCM.AUDD` komp. 3; `TopologyFmRx` w `qcaud8994` |
| antena | przewód słuchawek | właściwość `0x1107` w miniporcie |

Uwagi:
- `qcfmsl` w nazwie to Silicon Labs. Firmware Rome i port SLIMbus dla FM nie są potrzebne.
- Windows ma radio wyłączone przez OEM: `Microsoft\FMRadio\OEM\NotPresent = 1`. Relacje
  użytkowników, że po zmianie na 0 odbiór działa na 950, są sprzeczne i niezweryfikowane.

## Dlaczego obecny ROM nie mógł odbierać

Stos FM był włączony w obrazie (`CONFIG_RADIO_SILABS=y`, węzeł `silabs4705@11`, FM2,
`libqcomfm_jni`, `qcom.fmradio`), ale z czterema błędami (analiza statyczna):

1. DT: stan pinctrl resetu wskazuje GPIO 62 (płyta MTP), a na talkmanie 62 należy do
   wzmacniacza głośnika (`pmx_quat_mi2s_sd2`). Linia statusu GPIO 11 też pochodzi z MTP.
2. `/dev/radio0` to root 0600, FM2 (platform_app) go nie otworzy.
3. JNI FM2 czeka na `vendor.hw.fm.init=1` od usługi `vendor.fm`, której nie ma.
4. HAL audio nie obsługuje `handle_fm`.

## Zrobione

Jądro, `k19-port/fm`, gałąź `k19-fm` (od `f28c2422193`), bez pushu:
- `eff002318e5`: DTS talkmana (`common/talkman-fm.dtsi`): reset 93, bez linii statusu.
- `336a74f3f2c`: sterownik: `radio_silabs.enable` (domyślnie 0, otwarcie daje `ENODEV`), praca
  bez status-gpio, brak CTS to błąd, log `GET_REV` po włączeniu, odrzucona częstotliwość
  próbkowania nie przerywa strojenia (ponawiana przy następnym). Tylko odbiór, bez NVM.

`k19-port/D3-fm`:
- `dtb/make-talkman-fm-dtb.py`, `talkman-camera-{duke,hill}-fm.dtb` i `.diff`: osobne DTB,
  obecne bez zmian. Różnica tylko w węźle tunera i dwóch pinach resetu.
- `android/`: `init.talkman.fm.rc`, `talkman-fm-permissions.xml` (grupa `oem_2950`),
  `talkman-fm.mk`, `sepolicy/talkman_fm.te` (na później). Całość włącza
  `persist.vendor.talkman.fm=1`. **Jeszcze nie wpięte w drzewo urządzenia.**
- `tools/`: `fm-probe.c`, `fm-test.sh`, `build-fm-probe.sh`, statyczne `bin/{fm-probe,tinymix,tinycap}`.

`k19-port/build-fm.sh` buduje zwykły obraz oraz `out-fm/arch/arm64/boot/Image.gz-dtb-fm`
(to samo jądro z DTB FM).

## Testy (tylko na komputerze)

- Build jądra: kod 0, `sha256sum -c` przypiętych DTB: OK, brak ostrzeżeń silabs.
- Oba warianty DTB dają identyczny zestaw zmian; DTB ze źródeł ma reset 0x5d i jedno przerwanie.
- `init.talkman.fm.rc`: `host_init_verifier` kod 0; XML parsuje się; uprawnienie nie ma drugiej
  definicji `<permission>` (duplikat zatrzymałby `system_server`).
- `fm-probe`: kompilacja z `-Werror`, na hoście sprawdzone tylko ścieżki błędów argumentów i
  otwarcia. `tinymix`/`tinycap`: tylko zbudowane, nieuruchomione.
- `fm-test.sh`: `sh -n` i ścieżka „brak sterownika”.

Sumy (`D3-fm/SHA256SUMS`, `D3-fm/tools/SHA256SUMS`):

```
47c22f03534fea7fea230ca6dddf6df86642e7c61ed8c8912d0f6fc54c9232aa  out-fm/.../Image.gz-dtb
0f6b8b6be64aac6696dd5edc0e20db91a7d3f7f5960298f09d520a2d39b9b1e5  out-fm/.../Image.gz-dtb-fm
152bf4b33da013451081cea8754c530fca0a1eac6ecf50bcf5b0c6e1b5144ce5  talkman-camera-duke-fm.dtb
5e8ef3ee8259416de0edf8e9687d5f3d05641ceaeb9f60935b4d78cee15aa044  talkman-camera-hill-fm.dtb
```

## Test na telefonie (w tej kolejności)

Potrzebne: jądro `Image.gz-dtb-fm` w obrazie boot, root, słuchawki przewodowe.
Skopiować `tools/fm-test.sh` i pliki z `tools/bin/` do `/data/local/tmp/fm/`.

1. `sh fm-test.sh` : w logu `silabs_radio: Si47NN, GET_REV ...` = **układ jest**. Błąd I2C lub
   `no CTS` = sprawdzić zasilanie/reset, dopiero potem uznać brak układu.
2. `sh fm-test.sh 87600` (kHz lokalnej stacji): RSSI oraz 15 s nagrania `fm.wav`.
3. Dopiero po 1 i 2: wpiąć `talkman-fm.mk`, `setprop persist.vendor.talkman.fm 1`, sprawdzić FM2.

## Tor dźwięku: do zrobienia przez agenta audio (nie ruszałem tych plików)

- `hardware/qcom/audio/hal`: przenieść `audio_extn/fm.c` z
  `hardware/qcom-caf/msm8996/audio/hal` (parametry `handle_fm`, `fm_volume`, `fm_mute`),
  wywołać z `audio_extn` przy `set_parameters`, dodać `USECASE_AUDIO_PLAYBACK_FM`
  (PCM 5 = `SLIMBUS_0 Hostless`, 6 = `Primary MI2S TX_Hostless`; zgodne z `msm8994.c`).
- `mixer_paths.xml`: `play-fm` już jest (`SLIMBUS_0_RX Port Mixer PRI_MI2S_TX`,
  `PRI MI2S LOOPBACK Volume`). Dla głośnika dodać trasę `QUAT_MI2S_RX Port Mixer PRI_MI2S_TX`.
  Pusta ścieżka `capture-fm` obok `audio-record capture-fm` do sprawdzenia przy nagrywaniu.
- `audio_policy`: urządzenie wejściowe FM tuner (`AUDIO_DEVICE_IN_FM_TUNER`), jeśli FM2 ma
  nagrywać lub używać pętli programowej.
- Kolejność: częstotliwość próbkowania I2S układ przyjmie tylko przy działających zegarach.
  Po pierwszym uruchomieniu toru trzeba nastroić (lub przestroić) stację.

Bez tych zmian FM2 nastroi stację, ale nie będzie jej słychać.

## Ryzyka i sprawy otwarte

- Układ może nie być przylutowany w wariancie płyty lub egzemplarzu (`NotPresent=1`).
- GPIO 9 występuje też w `spi0_cs2`, a 93 w stanach `tsif1`/tylnej kamery; dziś nikt ich nie
  wybiera. Nie zmieniałem.
- Napięcie `va` = 3,3 V i `vdd` = 1,8 V (S4) przejęte z istniejącego węzła; DSDT potwierdza
  tylko przełącznik DV1.
- `k19-fm` nie zawiera zmian z innych gałęzi k19; przed wydaniem trzeba je scalić, a DTB FM
  wygenerować z finalnego DTB tym samym skryptem.
- `talkman-fm.mk` zakłada katalog `device/msft/talkman/fm`.
- Pliki Microsoftu leżą tylko w `k19-port/windows-fm` (lokalnie).
