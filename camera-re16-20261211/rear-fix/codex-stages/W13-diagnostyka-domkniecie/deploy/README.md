# W13 • Sonnet (W13) • spust w trakcie CAF i diagpack

Paczka przygotowana offline 22.12.2026. Instalacja wyłącznie w sesji z telefonem, **po W12, L1 i L2**.

## Zawartość

| plik | baza (SHA w base.sha256) |
|---|---|
| vendor/lib/hw/camera.msm8992.so | **L2** (ee71b84e…) |
| vendor/bin/talkman-icarosd | W12 |
| vendor/bin/talkman-icaros-worker | W12 |
| vendor/lib/libtalkman_windows_af.so | W8 (ostatnia paczka z tym plikiem) |
| vendor/lib/libtalkman_sensor_ack.so | W6 |
| Aparat-Lumia-9669-w13.apk | 9668 (W12) |

SELinux, boot, init i właściwości bez zmian. Obie nowe opcje są domyślnie wyłączone: `persist.vendor.camera.talkman.re16.cafwait` i `…re16.diagpack`.

## Kolejność wgrania (stan telefonu z 21.12: W8)

Użyć poprawionych kopii W10 i W12 z `../deploy-poprawione/` (uwagi recenzji 5 i 6). Każdy katalog ma własne `phone-backup`.

1. W9 `deploy.sh`, restart, W9 `deploy.sh --po-restarcie` (katalog W9 bez zmian).
2. `deploy-poprawione/W10/deploy.sh`.
3. W11 `deploy.sh`.
4. `deploy-poprawione/W12/deploy.sh`, restart.
5. L1 vendor i boot, restart; potem L2 vendor i boot, restart (według ich README).
6. W tym katalogu: `(cd new && sha256sum -c ../new.sha256)`, `bash deploy.sh`, restart.

`WGRANIE-20261221/wgraj.sh` woła oryginalne W10/W12 i nie zna L2 ani W13. Jeśli go użyć, to z `KONIEC=W9R`, a resztę ręcznie jak wyżej.

**Bez L1/L2 paczka odmówi** (baza HAL jest z L2). HAL W13 zawiera też kod L2 (wyłączony domyślnie), więc pominięcie lampy wymagałoby przebudowania paczki na bazie W12 i decyzji, czy kod L2 ma wejść.

## Wycofanie

`bash rollback.sh` w tym katalogu (przywraca bazę z `phone-backup`, APK przez `pm install -r -d`), restart. Rollback L2/L1 i dalej dopiero po rollbacku W13: ich skrypty nie rozpoznają plików W13.

## Po wgraniu

1. Zdjęcie z obu kamer bez żadnych nowych opcji.
2. `camera-re16-20261211/phone/w13-sesja.sh` (zbiera dane; sceny S10 i S11 porównują spust w trakcie CAF bez poprawki i z nią).
3. `python3 ../tests/analiza/analiza.py KATALOG_SESJI -o analiza.txt`.

Lokalnie sprawdzone: `tests/transport.sh`, `tests/transport-w10.sh`, `tests/transport-w12.sh` na atrapie adb. Na urządzeniu nic nie uruchamiano.
