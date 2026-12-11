# Wykaz AVC v15

Źródło to `../inputs/regress-v15-result.json`, wpis `checks[name=selinux].value.by_source`. Liczba grup w wykazie to 355. Liczniki są podane osobno dla dmesg i logcat, ponieważ wpisy mogą się dublować. Zera oznaczają brak grupy w danym źródle. Ocena „adresowana” oznacza oczekiwany wynik. Potwierdzenie wymaga logu z nowego obrazu.

| scontext tcontext tclass | dmesg | logcat | Decyzja |
| --- | ---: | ---: | --- |
| `u:r:atfwd:s0 u:object_r:boot_status_prop:s0 file` | 3 | 3 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:atfwd:s0 u:object_r:default_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:audioserver:s0 u:object_r:vendor_default_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:camera:s0 u:object_r:boot_status_prop:s0 file` | 3 | 3 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:camera:s0 u:object_r:default_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:camera:s0 u:object_r:vendor_file:s0 file` | 1 | 0 | Pozostaje. Typ ogólny. Potrzebna ścieżka i docelowy typ przed dodaniem reguły. |
| `u:r:camera:s0 u:r:camera:s0 process` | 2 | 0 | Pozostaje. Potrzebna konkretna operacja i uzasadnienie uprawnienia dla danej domeny. |
| `u:r:cameraserver:s0 u:object_r:vendor_default_prop:s0 file` | 3 | 3 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:cnd:s0 u:object_r:default_prop:s0 file` | 3 | 0 | Adresowana przy zwykłym starcie. Usługa ma disabled, ręczny start pozostaje audytowany. |
| `u:r:cnd:s0 u:object_r:system_prop:s0 file` | 3 | 0 | Adresowana przy zwykłym starcie. Usługa ma disabled, ręczny start pozostaje audytowany. |
| `u:r:cnd:s0 u:object_r:wifi_hal_prop:s0 file` | 3 | 0 | Adresowana przy zwykłym starcie. Usługa ma disabled, ręczny start pozostaje audytowany. |
| `u:r:crash_dump:s0 u:object_r:wifi_hal_prop:s0 file` | 2 | 2 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:fsck:s0 u:object_r:sysfs_batteryinfo:s0 dir` | 1 | 0 | Adresowana. Tylko search, potwierdzone dla katalogu power_supply. |
| `u:r:hal_audio_default:s0 u:object_r:audio_prop:s0 file` | 3 | 3 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:hal_audio_default:s0 u:object_r:default_prop:s0 file` | 3 | 3 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:hal_gnss_default:s0 u:object_r:default_prop:s0 file` | 3 | 3 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:hal_gnss_default:s0 u:object_r:system_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:hal_gnss_default:s0 u:object_r:vndbinder_device:s0 chr_file` | 4 | 0 | Pozostaje. Potrzebna identyfikacja klienta i granicy IPC vendor/system. |
| `u:r:hal_graphics_allocator_default:s0 u:object_r:default_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:hal_graphics_composer_default:s0 u:object_r:bootanim_system_prop:s0 file` | 3 | 3 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:hal_graphics_composer_default:s0 u:object_r:default_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:hal_graphics_composer_default:s0 u:object_r:system_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:hal_health_default:s0 u:object_r:sysfs:s0 file` | 35 | 49 | Częściowo adresowana. Potwierdzona ścieżka MSM BCL. Grupa v15 może obejmować też inne ścieżki. |
| `u:r:hal_lineage_livedisplay_sysfs:s0 u:object_r:sysfs_graphics:s0 dir` | 2 | 1 | Pozostaje. Dostęp do wyświetlacza lub LED wymaga osobnego potwierdzenia funkcji i wyglądu. |
| `u:r:hal_memtrack_default:s0 u:r:hal_allocator_default:s0 dir` | 1 | 1 | Pozostaje. Trzeba ustalić plik procfs i zakres inspekcji procesów innych HAL-i. |
| `u:r:hal_memtrack_default:s0 u:r:hal_allocator_default:s0 file` | 2 | 2 | Pozostaje. Trzeba ustalić plik procfs i zakres inspekcji procesów innych HAL-i. |
| `u:r:hal_memtrack_default:s0 u:r:hal_dumpstate_impl:s0 dir` | 1 | 1 | Pozostaje. Trzeba ustalić plik procfs i zakres inspekcji procesów innych HAL-i. |
| `u:r:hal_memtrack_default:s0 u:r:hal_dumpstate_impl:s0 file` | 2 | 2 | Pozostaje. Trzeba ustalić plik procfs i zakres inspekcji procesów innych HAL-i. |
| `u:r:hal_memtrack_default:s0 u:r:hal_gatekeeper_default:s0 dir` | 1 | 1 | Pozostaje. Trzeba ustalić plik procfs i zakres inspekcji procesów innych HAL-i. |
| `u:r:hal_memtrack_default:s0 u:r:hal_gatekeeper_default:s0 file` | 1 | 1 | Pozostaje. Trzeba ustalić plik procfs i zakres inspekcji procesów innych HAL-i. |
| `u:r:hal_wifi_default:s0 u:object_r:persist_file:s0 dir` | 1 | 1 | Pozostaje. Potrzebna ścieżka, tryb dostępu i właściciel pliku w persist. |
| `u:r:hal_wifi_default:s0 u:object_r:persist_wifi_file:s0 file` | 3 | 3 | Pozostaje. Potrzebna ścieżka, tryb dostępu i właściciel pliku w persist. |
| `u:r:hal_wifi_default:s0 u:r:kernel:s0 system` | 1 | 1 | Pozostaje. Potrzebna konkretna operacja i uzasadnienie uprawnienia dla danej domeny. |
| `u:r:ims:s0 u:object_r:default_prop:s0 file` | 6 | 3 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:init-power-sh:s0 u:object_r:sysfs_devices_system_cpu:s0 file` | 1 | 0 | Pozostaje. Potrzebna ścieżka i operacja. Zbiorczy dostęp mógłby objąć inne kontrolery lub zmienić zarządzanie zasilaniem. |
| `u:r:init-power-sh:s0 u:object_r:sysfs_kgsl:s0 file` | 2 | 0 | Pozostaje. Potrzebna ścieżka i operacja. Zbiorczy dostęp mógłby objąć inne kontrolery lub zmienić zarządzanie zasilaniem. |
| `u:r:init-power-sh:s0 u:object_r:sysfs_performance:s0 file` | 2 | 0 | Pozostaje. Potrzebna ścieżka i operacja. Zbiorczy dostęp mógłby objąć inne kontrolery lub zmienić zarządzanie zasilaniem. |
| `u:r:init-power-sh:s0 u:object_r:sysfs_thermal:s0 file` | 1 | 0 | Pozostaje. Potrzebna ścieżka i operacja. Zbiorczy dostęp mógłby objąć inne kontrolery lub zmienić zarządzanie zasilaniem. |
| `u:r:init-power-sh:s0 u:r:init-power-sh:s0 capability` | 2 | 0 | Pozostaje. Potrzebna konkretna operacja i uzasadnienie uprawnienia dla danej domeny. |
| `u:r:init-qcom-devwait-sh:s0 u:object_r:system_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:aac_drc_prop:s0 file` | 8 | 10 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ab_update_gki_prop:s0 file` | 6 | 6 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:adbd_config_prop:s0 file` | 5 | 4 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:adbd_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:apexd_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:apexd_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:apk_verity_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:audio_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:audio_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:bluetooth_a2dp_offload_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:bluetooth_audio_hal_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:bluetooth_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:boot_status_prop:s0 file` | 22 | 17 | Adresowana. Odczyt sys.boot_completed, bez globalnego zrzutu właściwości. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:bootanim_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:bootanim_system_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:bootloader_boot_reason_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:boottime_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:boottime_public_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:bpf_progs_loaded_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:build_bootimage_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:build_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:camera2_extensions_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:camera_calibration_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:camera_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:camerax_extensions_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:charger_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:charger_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:charger_status_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:codec2_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:cold_boot_done_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:contexthub_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:cppreopt_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:cpu_variant_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_adbd_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_apexd_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_bootanim_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_bugreport_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_console_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_default_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_dumpstate_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_fuse_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_gsid_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_interface_restart_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_interface_start_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_interface_stop_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_mdnsd_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_mediatranscoding_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_odsign_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_restart_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_rildaemon_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_sigstop_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_snapuserd_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_start_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ctl_stop_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:dalvik_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:dalvik_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:dalvik_runtime_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:dck_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:debugfs_restriction_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:debuggerd_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:default_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_activity_manager_native_boot_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_boot_count_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_configuration_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_connectivity_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_input_native_boot_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_lmkd_native_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_media_native_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_netd_native_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_profcollect_native_boot_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_reset_performed_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_runtime_native_boot_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_runtime_native_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_statsd_native_boot_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_statsd_native_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_storage_native_boot_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_swcodec_native_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_sys_traced_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_config_window_manager_native_boot_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:device_logging_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:dhcp_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:drm_service_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:dumpstate_options_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:dumpstate_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:dynamic_system_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:exported3_system_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:exported_bluetooth_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:exported_overlay_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:exported_pm_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:fastbootd_protocol_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ffs_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ffs_control_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:firstboot_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:framework_watchdog_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:graphics_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:gsid_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:hal_dumpstate_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:hdmi_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:heapprofd_enabled_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:hwservicemanager_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:hypervisor_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:incremental_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:init_perf_lsm_hooks_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:init_service_status_private_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:init_svc_debug_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:keyguard_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:keystore_crash_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:keystore_listen_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:kmsg_device:s0 chr_file` | 17 | 18 | Adresowana. Dostęp wyłącznie do odczytu kmsg. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:last_boot_reason_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:linkerconfig_file:s0 dir` | 20 | 29 | Adresowana. Zamiast skanowania montowań odczyt statfs katalogu bootlogu. Usunięto końcowe listy. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:llkd_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:lmkd_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:lmkd_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:localization_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:logdr_socket:s0 sock_file` | 4 | 3 | Adresowana. Dopuszczone sprawdzenie istnienia gniazda przez getattr. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:logpersistd_logging_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:lower_kptr_restrict_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:lowpan_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:lpdumpd_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:media_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:media_rw_data_file:s0 dir` | 3 | 6 | Adresowana. Zamiast skanowania montowań odczyt statfs katalogu bootlogu. Usunięto końcowe listy. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:media_variant_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:mirror_data_file:s0 dir` | 12 | 18 | Adresowana. Zamiast skanowania montowań odczyt statfs katalogu bootlogu. Usunięto końcowe listy. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:mm_events_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:mmc_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:mnt_user_file:s0 dir` | 23 | 33 | Adresowana. Zamiast skanowania montowań odczyt statfs katalogu bootlogu. Usunięto końcowe listy. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:mock_ota_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:net_464xlat_fromvendor_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:net_connectivity_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:net_dns_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:net_radio_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:netd_stable_secret_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:nfc_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:nnapi_ext_deny_product_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:odsign_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:oem_unlock_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:ota_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:overlay_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:packagemanager_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:pan_result_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:perf_drop_caches_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:persist_debug_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:persist_file:s0 dir` | 18 | 25 | Adresowana. Zamiast skanowania montowań odczyt statfs katalogu bootlogu. Usunięto końcowe listy. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:persist_vendor_debug_wifi_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:persistent_properties_ready_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:pm_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:power_debug_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:powerctl_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:proc_cmdline:s0 file` | 2 | 0 | Adresowana. Odczyt konkretnego typu procfs. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:proc_uptime:s0 file` | 7 | 8 | Adresowana. Odczyt konkretnego typu procfs. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:profcollectd_node_id_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:provisioned_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:qcom_ims_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:qemu_hw_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:qemu_sf_lcd_density_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:qseecomtee_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:radio_atfwd_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:radio_cdma_ecm_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:radio_control_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:radio_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:rebootescrow_hal_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:recovery_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:recovery_update_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:restorecon_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:retaildemo_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:rollback_test_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:safemode_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:sendbug_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:serialno_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:setupwizard_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:shell_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:sqlite_log_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:storage_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:storagemanager_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:surfaceflinger_color_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:surfaceflinger_display_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:suspend_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:system_adbd_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:system_boot_reason_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:system_data_file:s0:c512,c768 dir` | 16 | 24 | Adresowana. Zamiast skanowania montowań odczyt statfs katalogu bootlogu. Usunięto końcowe listy. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:system_jvmti_agent_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:system_lmk_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:system_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:system_trace_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:systemsound_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:talkman_rild_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:talkman_rmnet_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:telephony_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:test_boot_reason_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:test_harness_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:theme_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:time_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:tombstone_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:traced_enabled_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:traced_lazy_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:traced_perf_enabled_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:usb_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:usb_control_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:usb_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:user_profile_data_file:s0 dir` | 12 | 18 | Adresowana. Zamiast skanowania montowań odczyt statfs katalogu bootlogu. Usunięto końcowe listy. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:user_profile_root_file:s0 dir` | 13 | 20 | Adresowana. Zamiast skanowania montowań odczyt statfs katalogu bootlogu. Usunięto końcowe listy. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:userspace_reboot_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:userspace_reboot_exported_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:userspace_reboot_log_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:userspace_reboot_test_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vehicle_hal_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vendor_fm_radio_app_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vendor_persist_camera_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vendor_security_patch_level_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vendor_talkman_audio_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vendor_talkman_bluetooth_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vendor_talkman_camera_pdaf_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vendor_talkman_camera_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vendor_talkman_display_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vendor_talkman_perf_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vendor_talkman_qcril_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vendor_talkman_video_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vendor_talkman_wifi_version_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vendor_timekeep_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:verity_status_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:virtual_ab_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vold_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vold_post_fs_data_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vold_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:vts_status_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:wc_transport_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:wifi_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:wifi_hal_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:wifi_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:zram_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:zram_control_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:zygote_config_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:object_r:zygote_wrap_prop:s0 file` | 4 | 2 | Adresowana. Usunięto enumerację obszarów właściwości przez getprop. |
| `u:r:init-talkman-bootlog-sh:s0 u:r:init-talkman-bootlog-sh:s0 capability` | 20 | 25 | Adresowana. Grupa cache, zapis jako właściciel i usunięcie globalnych skanów. |
| `u:r:init:s0 u:object_r:qmuxd_socket:s0 sock_file` | 23 | 30 | Pozostaje. Operację powinien wykonać daemon w odrębnej domenie. Potrzebna weryfikacja startu radia. |
| `u:r:init:s0 u:object_r:settings_service:s0 service_manager` | 0 | 1 | Pozostaje. IPC z domeną init wymaga przeniesienia wywołania do właściwej domeny procesu. |
| `u:r:init:s0 u:object_r:shell_exec:s0 file` | 2 | 1 | Pozostaje. Potrzebny osobny typ wykonawczy lub przejście domeny dla konkretnego programu init. |
| `u:r:init:s0 u:object_r:sysfs:s0 file` | 2 | 2 | Pozostaje. Potrzebna ścieżka i operacja. Zbiorczy dostęp mógłby objąć inne kontrolery lub zmienić zarządzanie zasilaniem. |
| `u:r:init:s0 u:object_r:system_file:s0 file` | 1 | 1 | Pozostaje. Potrzebny osobny typ wykonawczy lub przejście domeny dla konkretnego programu init. |
| `u:r:init:s0 u:object_r:vendor_file:s0 file` | 28 | 37 | Pozostaje. Potrzebny osobny typ wykonawczy lub przejście domeny dla konkretnego programu init. |
| `u:r:init:s0 u:r:init:s0 socket` | 57 | 70 | Pozostaje. Operację powinien wykonać daemon w odrębnej domenie. Potrzebna weryfikacja startu radia. |
| `u:r:init:s0 u:r:qmux:s0 unix_stream_socket` | 25 | 36 | Pozostaje. Operację powinien wykonać daemon w odrębnej domenie. Potrzebna weryfikacja startu radia. |
| `u:r:init:s0 u:r:servicemanager:s0 binder` | 1 | 1 | Pozostaje. IPC z domeną init wymaga przeniesienia wywołania do właściwej domeny procesu. |
| `u:r:init:s0 u:r:system_server:s0 binder` | 2 | 2 | Pozostaje. IPC z domeną init wymaga przeniesienia wywołania do właściwej domeny procesu. |
| `u:r:kernel:s0 u:object_r:debugfs_ipc:s0 dir` | 2 | 1 | Pozostaje. Dostęp do debugfs wymaga ustalenia ścieżki i zastosowania. |
| `u:r:location:s0 u:object_r:default_prop:s0 file` | 3 | 3 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:location:s0 u:object_r:system_prop:s0 file` | 3 | 3 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:mediacodec:s0 u:object_r:default_prop:s0 file` | 3 | 3 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:mediaprovider_app:s0:c152,c256,c512,c768 u:object_r:rootfs:s0 file` | 1 | 1 | Pozostaje. Typ ogólny. Potrzebna ścieżka i docelowy typ przed dodaniem reguły. |
| `u:r:netmgrd:s0 u:object_r:default_prop:s0 file` | 3 | 3 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:netmgrd:s0 u:object_r:netd_service:s0 service_manager` | 0 | 1 | Pozostaje. Potrzebna identyfikacja klienta i granicy IPC vendor/system. |
| `u:r:netmgrd:s0 u:r:netmgrd:s0 netlink_generic_socket` | 4 | 4 | Pozostaje. Potrzebna konkretna operacja i uzasadnienie uprawnienia dla danej domeny. |
| `u:r:qmux:s0 u:object_r:default_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:qmux:s0 u:object_r:radio_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:qmux:s0 u:object_r:socket_device:s0 dir` | 2 | 2 | Pozostaje. Wymaga ustalenia operacji, właściciela gniazda i dozwolonych klientów. |
| `u:r:qmux:s0 u:object_r:socket_device:s0 sock_file` | 2 | 2 | Pozostaje. Wymaga ustalenia operacji, właściciela gniazda i dozwolonych klientów. |
| `u:r:qmux:s0 u:r:qmux:s0 capability` | 2 | 0 | Pozostaje. Potrzebna konkretna operacja i uzasadnienie uprawnienia dla danej domeny. |
| `u:r:qti:s0 u:object_r:default_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:radio:s0 u:object_r:rild_qmuxd_socket:s0 sock_file` | 14 | 18 | Pozostaje. Wymaga ustalenia operacji, właściciela gniazda i dozwolonych klientów. |
| `u:r:rild:s0 u:object_r:default_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:rild:s0 u:object_r:radio_core_data_file:s0 file` | 11 | 10 | Pozostaje. Potrzebna ścieżka, właściciel danych i operacja przed rozdzieleniem danych system/vendor. |
| `u:r:servicemanager:s0 u:r:init:s0 binder` | 1 | 1 | Pozostaje. IPC z domeną init wymaga przeniesienia wywołania do właściwej domeny procesu. |
| `u:r:system_server:s0 u:object_r:build_bootimage_prop:s0 file` | 3 | 3 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:system_server:s0 u:r:init:s0 binder` | 1 | 1 | Pozostaje. IPC z domeną init wymaga przeniesienia wywołania do właściwej domeny procesu. |
| `u:r:system_server:s0 u:r:init:s0 fifo_file` | 1 | 1 | Pozostaje. IPC z domeną init wymaga przeniesienia wywołania do właściwej domeny procesu. |
| `u:r:talkman-sh:s0 u:object_r:system_file:s0 file` | 2 | 0 | Pozostaje. Typ ogólny. Potrzebna ścieżka i docelowy typ przed dodaniem reguły. |
| `u:r:talkman-sh:s0 u:object_r:vendor_file:s0 dir` | 1 | 0 | Pozostaje. Typ ogólny. Potrzebna ścieżka i docelowy typ przed dodaniem reguły. |
| `u:r:tee:s0 u:object_r:mmc_block_device:s0 dir` | 1 | 0 | Adresowana. Etykiety sysfs eMMC, istniejące uprawnienia sysfs i wąski odczyt TEE. |
| `u:r:tee:s0 u:object_r:mmc_block_device:s0 file` | 3 | 0 | Adresowana. Etykiety sysfs eMMC, istniejące uprawnienia sysfs i wąski odczyt TEE. |
| `u:r:thermal-engine:s0 u:object_r:default_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:thermal-engine:s0 u:object_r:sysfs:s0 dir` | 2 | 0 | Pozostaje. Potrzebna ścieżka i operacja. Zbiorczy dostęp mógłby objąć inne kontrolery lub zmienić zarządzanie zasilaniem. |
| `u:r:thermal-engine:s0 u:object_r:sysfs:s0 file` | 3 | 0 | Pozostaje. Potrzebna ścieżka i operacja. Zbiorczy dostęp mógłby objąć inne kontrolery lub zmienić zarządzanie zasilaniem. |
| `u:r:thermal-engine:s0 u:object_r:sysfs_batteryinfo:s0 lnk_file` | 1 | 0 | Adresowana. Potwierdzony odczyt symlinku battery. |
| `u:r:timekeep:s0 u:object_r:vendor_data_file:s0 file` | 3 | 0 | Pozostaje. Typ ogólny. Potrzebna ścieżka i docelowy typ przed dodaniem reguły. |
| `u:r:timekeep:s0 u:object_r:vendor_file:s0 dir` | 1 | 0 | Pozostaje. Typ ogólny. Potrzebna ścieżka i docelowy typ przed dodaniem reguły. |
| `u:r:toolbox:s0 u:object_r:property_socket:s0 sock_file` | 2 | 0 | Pozostaje. Wymaga ustalenia operacji, właściciela gniazda i dozwolonych klientów. |
| `u:r:toolbox:s0 u:object_r:radio_control_prop:s0 property_service` | 1 | 0 | Pozostaje. Zapis wymaga ustalenia właściwego procesu i klucza. Typ obszaru nie uzasadnia zgody. |
| `u:r:toolbox:s0 u:object_r:radio_prop:s0 property_service` | 1 | 0 | Pozostaje. Zapis wymaga ustalenia właściwego procesu i klucza. Typ obszaru nie uzasadnia zgody. |
| `u:r:toolbox:s0 u:object_r:system_prop:s0 property_service` | 1 | 0 | Pozostaje. Zapis wymaga ustalenia właściwego procesu i klucza. Typ obszaru nie uzasadnia zgody. |
| `u:r:toolbox:s0 u:r:init:s0 unix_stream_socket` | 2 | 0 | Pozostaje. IPC z domeną init wymaga przeniesienia wywołania do właściwej domeny procesu. |
| `u:r:ueventd:s0 u:object_r:mmc_block_device:s0 dir` | 1 | 0 | Adresowana. Etykiety sysfs eMMC, istniejące uprawnienia sysfs i wąski odczyt TEE. |
| `u:r:ueventd:s0 u:object_r:mmc_block_device:s0 file` | 2 | 0 | Adresowana. Etykiety sysfs eMMC, istniejące uprawnienia sysfs i wąski odczyt TEE. |
| `u:r:untrusted_app:s0:c161,c256,c512,c768 u:r:untrusted_app:s0:c161,c256,c512,c768 netlink_route_socket` | 2 | 4 | Pozostaje. Potrzebna konkretna operacja i uzasadnienie uprawnienia dla danej domeny. |
| `u:r:vendor_boringssl_self_test:s0 u:object_r:vendor_file:s0 dir` | 1 | 0 | Pozostaje. Typ ogólny. Potrzebna ścieżka i docelowy typ przed dodaniem reguły. |
| `u:r:vendor_init:s0 u:object_r:apexd_prop:s0 file` | 1 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:vendor_init:s0 u:object_r:audio_data_file:s0 dir` | 1 | 0 | Pozostaje. Potrzebna ścieżka, właściciel danych i operacja przed rozdzieleniem danych system/vendor. |
| `u:r:vendor_init:s0 u:object_r:camera_data_file:s0 dir` | 1 | 0 | Pozostaje. Potrzebna ścieżka, właściciel danych i operacja przed rozdzieleniem danych system/vendor. |
| `u:r:vendor_init:s0 u:object_r:cnd_data_file:s0 dir` | 1 | 0 | Pozostaje. Potrzebna ścieżka, właściciel danych i operacja przed rozdzieleniem danych system/vendor. |
| `u:r:vendor_init:s0 u:object_r:default_prop:s0 property_service` | 1 | 0 | Pozostaje. Brak nazwy w polu property= i potwierdzonego właściciela klucza. |
| `u:r:vendor_init:s0 u:object_r:dhcp_data_file:s0 dir` | 2 | 0 | Pozostaje. Potrzebna ścieżka, właściciel danych i operacja przed rozdzieleniem danych system/vendor. |
| `u:r:vendor_init:s0 u:object_r:diag_logs:s0 dir` | 1 | 0 | Pozostaje. Potrzebna ścieżka, właściciel danych i operacja przed rozdzieleniem danych system/vendor. |
| `u:r:vendor_init:s0 u:object_r:init_service_status_private_prop:s0 file` | 1 | 0 | Pozostaje. Prywatny stan usługi należy do init. Etykiety init.svc.* zachowano. |
| `u:r:vendor_init:s0 u:object_r:mmc_block_device:s0 file` | 4 | 2 | Adresowana. Etykiety sysfs eMMC, istniejące uprawnienia sysfs i wąski odczyt TEE. |
| `u:r:vendor_init:s0 u:object_r:nfc_data_file:s0 dir` | 1 | 0 | Pozostaje. Potrzebna ścieżka, właściciel danych i operacja przed rozdzieleniem danych system/vendor. |
| `u:r:vendor_init:s0 u:object_r:nfc_device:s0 chr_file` | 1 | 0 | Pozostaje. Potrzebna identyfikacja urządzenia i operacji init. |
| `u:r:vendor_init:s0 u:object_r:nfc_device:s0 lnk_file` | 1 | 0 | Pozostaje. Potrzebna identyfikacja urządzenia i operacji init. |
| `u:r:vendor_init:s0 u:object_r:perfd_data_file:s0 dir` | 2 | 0 | Pozostaje. Potrzebna ścieżka, właściciel danych i operacja przed rozdzieleniem danych system/vendor. |
| `u:r:vendor_init:s0 u:object_r:qcom_ims_prop:s0 file` | 1 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:vendor_init:s0 u:object_r:radio_core_data_file:s0 dir` | 2 | 0 | Pozostaje. Potrzebna ścieżka, właściciel danych i operacja przed rozdzieleniem danych system/vendor. |
| `u:r:vendor_init:s0 u:object_r:radio_core_data_file:s0 file` | 3 | 0 | Pozostaje. Potrzebna ścieżka, właściciel danych i operacja przed rozdzieleniem danych system/vendor. |
| `u:r:vendor_init:s0 u:object_r:radio_prop:s0 file` | 1 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:vendor_init:s0 u:object_r:ramdump_data_file:s0 dir` | 1 | 0 | Pozostaje. Potrzebna ścieżka, właściciel danych i operacja przed rozdzieleniem danych system/vendor. |
| `u:r:vendor_init:s0 u:object_r:sysfs_batteryinfo:s0 lnk_file` | 1 | 0 | Pozostaje. AVC v13 wskazuje setattr na symlinku battery. Najpierw trzeba rozstrzygnąć, czy potrzebna jest zmiana właściciela samego symlinku. |
| `u:r:vendor_init:s0 u:object_r:sysfs_leds:s0 lnk_file` | 1 | 0 | Pozostaje. Dostęp do wyświetlacza lub LED wymaga osobnego potwierdzenia funkcji i wyglądu. |
| `u:r:vendor_init:s0 u:object_r:system_data_file:s0 file` | 3 | 0 | Pozostaje. Potrzebna ścieżka, właściciel danych i operacja przed rozdzieleniem danych system/vendor. |
| `u:r:vendor_init:s0 u:object_r:system_prop:s0 file` | 4 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:vendor_init:s0 u:object_r:wc_transport_prop:s0 file` | 1 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:vendor_init:s0 u:object_r:wifi_data_file:s0 dir` | 1 | 0 | Pozostaje. Potrzebna ścieżka, właściciel danych i operacja przed rozdzieleniem danych system/vendor. |
| `u:r:vold:s0 u:object_r:mmc_block_device:s0 dir` | 4 | 0 | Adresowana. Etykiety sysfs eMMC, istniejące uprawnienia sysfs i wąski odczyt TEE. |
| `u:r:vold:s0 u:object_r:mmc_block_device:s0 file` | 2 | 0 | Adresowana. Etykiety sysfs eMMC, istniejące uprawnienia sysfs i wąski odczyt TEE. |
| `u:r:wcnss_service:s0 u:object_r:default_prop:s0 file` | 3 | 0 | Pozostaje. Obszar właściwości nie identyfikuje klucza, a getprop -Z nie wskazuje wywołującego. |
| `u:r:wcnss_service:s0 u:r:kernel:s0 system` | 1 | 0 | Pozostaje. Potrzebna konkretna operacja i uzasadnienie uprawnienia dla danej domeny. |
| `u:r:wcnss_service:s0 u:r:wcnss_service:s0 netlink_generic_socket` | 6 | 0 | Pozostaje. Potrzebna konkretna operacja i uzasadnienie uprawnienia dla danej domeny. |

Dodatkowy wpis w `../inputs/avc-v15.txt` spoza powyższego zestawu to `u:r:camera:s0 u:object_r:hal_configstore_ISurfaceFlingerConfigs:s0 hwservice_manager` z operacją `find`. Pozostaje. Kamera może nadal pytać o opcjonalną usługę. Łatka usuwa abort dostawcy i nie rozszerza dostępu klienta. Odmowę `init → settings_service` z tego pliku uwzględniono już w tabeli.
