# Konteksty właściwości SELinux dla Talkmana

Łatka obejmuje 92 z 137 właściwości oznaczonych w zrzucie jako `default_prop` lub `vendor_default_prop`. Katalog jest już w `BOARD_VENDOR_SEPOLICY_DIRS`. Talkman deklaruje `PRODUCT_SHIPPING_API_LEVEL := 23`, więc kontrola prefiksów vendor z `system/sepolicy/build/soong/selinux_contexts.go`, uruchamiana od API 29, dopuszcza istniejące nazwy Qualcomm. `BUILD_BROKEN_VENDOR_PROPERTY_NAMESPACE` jest wyłączone. Polityka Qualcomm stanowiła punkt odniesienia dla podziału typów. W konfiguracji Talkmana aktywne są polityki urządzenia i LineageOS.

| Właściwości ze zrzutu | Typ | Nowy dostęp |
| --- | --- | --- |
| 48 ustawień `persist.camera.*` | `vendor_talkman_camera_prop` | Odczyt dla `camera`, `hal_camera_default` i `cameraserver` z providerem passthrough. `vendor_init` może ładować wartości z `vendor.prop`. |
| `camera.show_roi.pdaf` | `vendor_talkman_camera_pdaf_prop` | Odczyt i zapis dla `camera`, zgodnie z AVC. |
| `audio_hal.period_size`, `persist.speaker.prot.enable`, `ro.qc.sdk.audio.fluencetype` | `vendor_talkman_audio_prop` | Odczyt dla `hal_audio_default`. |
| `qcom.bluetooth.soc`, `persist.bt.enableAptXHD`, `persist.vendor.bt.a2dp_offload_cap`, `persist.vendor.btstack.a2dp_offload_cap` | `vendor_talkman_bluetooth_prop` | Odczyt dla `hal_bluetooth`, `bluetooth`, `hal_audio_default` i `audioserver`. |
| `persist.hwc.mdpcomp.enable` | `vendor_talkman_display_prop` | Odczyt dla `hal_graphics_composer_default`. |
| `ro.vendor.extension_library` | `vendor_talkman_perf_prop` | Odczyt dla `thermal-engine`, `camera`, `hal_camera_default`, `cameraserver`, `hal_audio_default` i `hal_graphics_composer_default`. |
| `persist.qcril.disable_retry` | `vendor_talkman_qcril_prop` | Odczyt dla `rild`. |
| `vidc.debug.perf.mode`, `vidc.enc.dcvs.extra-buff-count` | `vendor_talkman_video_prop` | Odczyt dla `mediacodec`, `hal_camera_default` i `cameraserver`. |
| 19 stanów `init.svc.vendor.*` oraz `init.svc.vendor.ril-daemon` | `vendor_talkman_service_status_prop` oraz `vendor_talkman_rild_status_prop` | Odczyt obu typów dla `init-talkman-bootlog-sh` i stanu RIL dla `shell` używanego przez `talkman-rild-wait.sh`. Stany nadal publikuje `init`. |
| 9 kluczy `ro.odm.build.*` i `ro.odm.product.cpu.abilist*` | Istniejący `build_odm_prop` | Dostęp już nadany przez AOSP dla metadanych ODM. |
| `vendor.wlan.driver.version`, `vendor.wlan.firmware.version` | `vendor_talkman_wifi_version_prop` | Odczyt i zapis dla `hal_wifi_default`, który publikuje obie wersje. AVC wskazuje zapis wersji firmware. |

## Pozostałe 45 właściwości

- Do Androida, LineageOS i aplikacji systemowych należą `bootreceiver.enable`, `lineage.updater.uri`, `persist.adb.nonblocking_ffs`, `ro.adb.nonblocking_ffs`, `ro.allow.mock.location`, `ro.com.google.clientidbase`, `ro.facelock.*`, `ro.hwui.*`, `ro.iorapd.enable`, `ro.kernel.version`, `ro.lineage.*`, `ro.lineagelegal.url`, `ro.modversion`, `ro.postinstall.fstab.prefix`, `ro.product.locale`, `ro.support_one_handed_mode`, `ro.system.product.cpu.abilist*` i generowane przez AOSP `ro.wifi.channels`. `ro.talkman.color_profile` czyta kontroler wyświetlacza w `system_server`. Ich etykiety należą do polityki platformy.
- Ze starszych ustawień frameworka lub konfiguracji o niepotwierdzonym właścicielu vendor pozostały `media.aac_51_output_enabled`, `persist.media.treble_omx`, `persist.dbg.ims_volte_enable`, `ro.min_freq_0`, `ro.min_freq_4`. Zachowano ich dotychczasowy kontekst.

Odmowy odczytu pokazują typ pliku właściwości, więc same nie identyfikują klucza. Dla `qti`, `atfwd`, `ims`, `cnd`, `netmgrd`, `qmux`, `wcnss_service`, `hal_gnss_default`, `hal_graphics_allocator_default`, `location` i `untrusted_app` nie potwierdzono odczytu oznaczonych kluczy uzasadniającego dodatkowe reguły.

## Walidacja

Oryginalne drzewo `android-19` jest w tej sesji tylko do odczytu. Zmiany są w kopii roboczej i w [łatce](talkman-property-contexts.patch), która przechodzi `patch --dry-run -p1` względem `android-19`. Kopie 15 plików zapisano w `fixes-20261129-orig/sepolicy/`.

```sh
build-host/run-ubuntu -C android-19 /bin/bash -c 'source build/envsetup.sh && lunch lineage_talkman-userdebug && m selinux_policy'
```

W oryginale polecenie zwróciło kod 1 podczas `lunch`. Soong nie mógł zapisać w `android-19/out`. Niezależne sprawdzenie `checkpolicy`, `sepolicy-analyze neverallow`, `checkfc -p` i `property_info_checker` przeszło pomyślnie ([log](check-policy.log)).

Na zapisywalnej kopii polecenie uruchomiono z tym samym produktem i celem. Soong użył w kopii istniejącej funkcji `SetupLitePath`, ponieważ piaskownica odrzuca `setsockopt` gniazda logowania ścieżek.

```sh
build-host/run-ubuntu -C android-19-port/talkman-policy-build.kDXecY /bin/bash -c 'source build/envsetup.sh && lunch lineage_talkman-userdebug && m selinux_policy'
```

Z wymuszonymi `neverallow` wynik wyniósł **1**. Porównanie z `secilc` na wyjściu sprzed łatki wykazało te same 10 kolidujących reguł. Dotyczą uruchamiania skryptów przez `init`, uprawnień do `gps_conf_file` i wcześniejszych dostępów do `wc_transport_prop`, `bluetooth_prop`, `contexthub_prop` oraz `system_prop`. [Log bazowy](strict-neverallow-baseline.log) · [Log buildów](selinux-policy-build.log).

Po przywróceniu standardowego `BoardConfig.mk` i odświeżeniu grafu Kati build `m selinux_policy` zakończył się kodem **0** i komunikatem `build completed successfully (28 seconds)`. Standardowa konfiguracja `userdebug` ma `SELINUX_IGNORE_NEVERALLOWS := true`, więc wynik nie potwierdza przejścia pełnej kontroli `neverallow`.
