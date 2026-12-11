# Miejsce na partycji vendor

W zbudowaniu 4 vendor miał wolne tylko 786 bloków (ok. 3 MiB; w 18.1: 1409). Największy zbędny plik to `vendor/etc/recovery.img` (18,7 MB) razem z `vendor/bin/install-recovery.sh`.

- Wgrywa je usługa `vendor_flash_recovery`. Jest wyłączona i startuje tylko przy `persist.vendor.recovery_update=true`, czyli na telefonie nigdy nie działa.
- Telefon ma TWRP w `/recovery`, a paczka TWRP zapisuje tylko system, vendor i boot.

**Zmiana:**
- `BOARD_SKIP_RECOVERY_PATCH := true` w `device/msft/talkman/BoardConfig.mk`.
- Łatka `skip-recovery-patch.patch` w `build/make`:
  - `core/Makefile`: przy tej fladze nie wywołuje `make_recovery_patch` przy składaniu target-files i zapisuje `skip_recovery_patch=true` w `misc_info.txt`;
  - `tools/releasetools/non_ab_ota.py`: przy tej fladze pomija `assert HasRecoveryPatch`.

`recovery.img` dalej jest budowany i dalej leży w paczce OTA, ale nie trafia do vendor.

**Odrzucona alternatywa:** `BOARD_USES_FULL_RECOVERY_IMAGE := false`, czyli łatka imgdiff. Ramdisk recovery to 10 MB po kompresji, więc w vendor zostałoby ok. 10 MB.
