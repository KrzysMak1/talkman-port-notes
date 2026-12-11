# Usługi init i domeny SELinux (ROM-12L-v12)

Usług: 143. MISSING-EXEC: 4, SECLABEL-UNKNOWN-DOMAIN: 0, NO-LABEL: 0, NO-TRANSITION: 4, SECLABEL-OK: 11, OK: 124

## MISSING-EXEC (4)

| Usługa | Plik | Etykieta | rc | wyłączona |
| --- | --- | --- | --- | --- |
| `cnss_diag` | `/vendor/bin/cnss_diag` | `None` | `hw/init.talkman.diag.rc` | tak |
| `perfd` | `/vendor/bin/perfd` | `None` | `hw/init.talkman.rc` | tak |
| `talkman-qcril-recover-rd` | `/odm/bin/init.talkman.qcril-recover.sh` | `None` | `init.talkman.qcril-recover.rc` | tak |
| `vendor_flash_recovery` | `/vendor/bin/install-recovery.sh` | `None` | `vendor_flash_recovery.rc` | tak |

## NO-TRANSITION (4)

| Usługa | Plik | Etykieta | rc | wyłączona |
| --- | --- | --- | --- | --- |
| `talkman-cci-perm` | `/vendor/bin/sh` | `u:object_r:vendor_shell_exec:s0` | `hw/init.talkman.rc` | nie |
| `talkman-lid-default` | `/system/bin/sh` | `u:object_r:shell_exec:s0` | `hw/init.talkman.sensors.rc` | tak |
| `talkman-rild-wait` | `/system/bin/sh` | `u:object_r:shell_exec:s0` | `zz-talkman-rild.rc` | tak |
| `talkman-uim-activate` | `/vendor/bin/sh` | `u:object_r:vendor_shell_exec:s0` | `zz-talkman-rild.rc` | tak |
