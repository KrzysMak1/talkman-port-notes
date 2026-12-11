# Usługi init i domeny SELinux (ROM-12L-v9)

Usług: 143. MISSING-EXEC: 4, SECLABEL-UNKNOWN-DOMAIN: 0, NO-LABEL: 0, NO-TRANSITION: 5, SECLABEL-OK: 11, OK: 123

## MISSING-EXEC (4)

| Usługa | Plik | Etykieta | rc | wyłączona |
| --- | --- | --- | --- | --- |
| `cnss_diag` | `/vendor/bin/cnss_diag` | `None` | `hw/init.talkman.diag.rc` | nie |
| `perfd` | `/vendor/bin/perfd` | `None` | `hw/init.talkman.rc` | nie |
| `talkman-qcril-recover-rd` | `/odm/bin/init.talkman.qcril-recover.sh` | `None` | `init.talkman.qcril-recover.rc` | tak |
| `vendor_flash_recovery` | `/vendor/bin/install-recovery.sh` | `None` | `vendor_flash_recovery.rc` | tak |

## NO-TRANSITION (5)

| Usługa | Plik | Etykieta | rc | wyłączona |
| --- | --- | --- | --- | --- |
| `talkman-cci-perm` | `/vendor/bin/sh` | `u:object_r:vendor_shell_exec:s0` | `hw/init.talkman.rc` | nie |
| `talkman-lid-default` | `/system/bin/sh` | `u:object_r:shell_exec:s0` | `hw/init.talkman.sensors.rc` | tak |
| `talkman-rild-wait` | `/system/bin/sh` | `u:object_r:shell_exec:s0` | `zz-talkman-rild.rc` | tak |
| `talkman-uim-activate` | `/vendor/bin/sh` | `u:object_r:vendor_shell_exec:s0` | `zz-talkman-rild.rc` | tak |
| `vendor.drm-clearkey-hal-1-2` | `/vendor/bin/hw/android.hardware.drm@1.2-service.clearkey` | `u:object_r:vendor_file:s0` | `android.hardware.drm@1.2-service.clearkey.rc` | tak |
