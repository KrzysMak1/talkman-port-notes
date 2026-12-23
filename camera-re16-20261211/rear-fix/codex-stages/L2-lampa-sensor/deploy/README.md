# L2 • Sonnet (L2) • po W12 i L1

Katalog lokalny. Instalacja wyłącznie w późniejszej sesji z telefonem, po wdrożeniu W12 i L1 (vendor i boot). Boot i vendor mają osobne skrypty i osobne kopie. Zachowaj strukturę całego katalogu deploy.

Zawartość:

- `boot/new/boot.img`: ramdysk, cmdline i nagłówek z L1, jądro L2 (DTB Hill bez zmian).
- `vendor/new/vendor/lib/hw/camera.msm8992.so` (baza W12) i `vendor/new/vendor/bin/talkman-hill-setup.sh` (baza L1).

Kolejność:

1. Na hoście w katalogu L2: `sha256sum -c SHA256SUMS`. Skrypty wymagają Python 3.8+, roota przez adb i numeru urządzenia w `LUMIA` (domyślnie <SERIAL>). Sprawdzają pliki bazy W12/L1 (`prereq.sha256`). Nie zmieniają propów i nie restartują.
2. `bash deploy/vendor/deploy.sh`. Przy niezgodności wersji skrypt odmawia i niczego nie nadpisuje. Jeżeli po L1 wgrano inny etap zmieniający te pliki (np. W13), odmowa jest oczekiwana: nie obchodź jej, paczkę trzeba przebudować na nowej bazie.
3. `bash deploy/boot/deploy.sh`. Tylko partycja `/dev/block/mmcblk0p37`, po sprawdzeniu SHA całej partycji L1. Kopia trafia do `boot/phone-backup`.
4. Restart dopiero po obu komunikatach OK.
5. Przy przerwaniu **nie restartuj**. Zachowaj `phone-backup`. Najpierw `bash deploy/boot/rollback.sh`, potem `bash deploy/vendor/rollback.sh` (tylko części faktycznie ruszone). Ta sama kolejność przy zwykłym wycofaniu do L1.
6. Kopie urządzenia archiwizuj lokalnie. Nie publikuj.

## Gdy Android nie wstaje po wgraniu boot

Nie wgrywaj ponownie. Kopia `boot/phone-backup/boot.img` to cała partycja z L1 (35 651 584 B). Przed użyciem sprawdź ją na hoście: `sha256sum boot/phone-backup/boot.img` musi dać tę samą sumę co `boot/l1-partition.sha256`.

**Droga A, LK2ND fastboot (nie wymaga Androida ani TWRP):**

1. Wyłącz telefon, włącz i **po** logo Windows trzymaj Volume Down, aż pojawi się ekran LK2ND (`18D1:D00D`). Nie trzymaj klawisza w trakcie logo (to menu Windows Phone) i nie używaj `adb reboot bootloader` (może dać lk1st).
2. `fastboot devices`, potem w katalogu `deploy`: `fastboot flash boot boot/phone-backup/boot.img` (nigdy `fastboot boot`).
3. `fastboot reboot`.

**Droga B, TWRP z działającym adb:**

1. Wejdź do TWRP (z LK2ND, jeśli recovery jest wgrane, albo `fastboot boot twrp.img`).
2. `adb -s "$LUMIA" get-state` ma dać `recovery`.
3. `bash boot/rollback.sh`. W recovery skrypt dopuszcza tylko to działanie, czeka na adb najwyżej 60 s i używa `/tmp` zamiast `/data`.
4. Jeżeli skrypt odmówi, nie pisz na partycję ręcznie przez `dd`; użyj drogi A.

Po starcie Androida: `bash boot/rollback.sh` potwierdzi stan partycji (przy zgodnej nic nie zapisze), potem w razie potrzeby `bash vendor/rollback.sh`. Drogi A i B nie były ćwiczone z tą paczką; A zadziałała 12.12 przy innym obrazie boot.

Samo wdrożenie niczego nie włącza: `persist.vendor.camera.talkman.re16.flashesensor` ma wartość domyślną 0.
