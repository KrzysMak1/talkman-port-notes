# LTE+ w ROM-ie Lumii 950 (24.11.2026)

## Wniosek

Agregacja pasm (LTE+) **działa w modemie i jest zgłaszana przez RIL**. Brakowało tylko ikony, bo Android nie miał danych do swojego warunku. Wystarczyła zmiana konfiguracji operatora, bez modułów, bez zmian we frameworku i bez NV modemu.

## Dowody

- **RIL:** Qualcomm `libril-qc-qmi-1.so` z HAL radia **1.1** (`vendor/etc/vintf/manifest.xml` na telefonie).
- **Logi radia na Orange (MCC/MNC 26003),** zebrane przez `sprawdz-dowody.sh` z wcześniejszych prac nad siecią:
  - `DATA_REGISTRATION_STATE {.regState = REG_HOME, .rat = 19` (19 = LTE_CA), dwa razy;
  - w stanie Androida `isUsingCarrierAggregation=true`, ale `mCellBandwidths=[]`.
- **Warunek Androida 11** (`frameworks/opt/telephony/.../NetworkTypeController.java`, `getLteDisplayType`): LTE+ jest pokazywane, gdy (LTE_CA albo `isUsingCarrierAggregation`) **i** suma szerokości pasm > `lte_plus_threshold_bandwidth_khz_int` (domyślnie 20 000 kHz). RIL z HAL 1.1 nie podaje szerokości pasm (brak PhysicalChannelConfig i szerokości w `CellIdentityLte`), więc suma = 0 i warunek nigdy nie był spełniony.
- **SystemUI** (`MobileSignalController.java:244–276`, `NetworkControllerImpl.java:1227`): ikona `TelephonyIcons.LTE_PLUS` jest używana tylko przy `hide_lte_plus_data_icon_bool=false`. Domyślnie w AOSP jest `true` (`CarrierConfigManager.java:4312`).

## Zmiana

Plik `android/device/msft/talkman/overlay/packages/apps/CarrierConfig/res/xml/vendor.xml`: nowy blok bez filtra, czyli dla wszystkich operatorów. Kopia oryginału jest w `rom-current-20261124/tree-before/`.

```xml
<carrier_config>
    <boolean name="hide_lte_plus_data_icon_bool" value="false" />
    <int name="lte_plus_threshold_bandwidth_khz_int" value="-1" />
</carrier_config>
```

`vendor.xml` jest wczytywany po plikach operatorów, więc te wartości wygrywają. Przy progu −1 o LTE+ decyduje tylko zgłoszenie agregacji przez RIL. Przy zwykłym LTE (rat 14) nic się nie zmienia.

## Czego nie sprawdzono

- Ikony na telefonie. Telefon jest na Windows; sprawdzenie po wgraniu ROM-u w zasięgu LTE+.
- Sprawdzenie na telefonie: `adb -s <SERIAL> shell dumpsys telephony.registry | grep -i "OverrideNetworkType\|isUsingCarrierAggregation"`. Oczekiwane `LTE_CA` przy aktywnej agregacji.
- Czy modem agreguje we wszystkich miejscach. To zależy od sieci i od konfiguracji modemu, której nie zmieniamy.

`nas-ca.py` (dekoder odpowiedzi QMI NAS 0x00AC) i `sprawdz-dowody.sh` przygotował Codex przed przerwaniem przez limit. Nie są potrzebne do zmiany, ale `nas-ca.py` przyda się, gdyby trzeba było sprawdzić komórki CA bezpośrednio w modemie.
