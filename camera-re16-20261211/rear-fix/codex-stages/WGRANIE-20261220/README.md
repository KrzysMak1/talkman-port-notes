# Zbiorcze wgranie z 20.12.2026: praca offline od W1 (19.12)

Wgranie zastępuje to, co jest na telefonie od W1 (19.12 20:33). Etapy idą po kolei, a każdy uruchamia swój własny, przetestowany `deploy.sh`.

| Kolejność | Etap | Co wgrywa | Restart |
|---|---|---|---|
| 1 | W2 | HAL i icarosd: szacowanie MemAvailable dla jądra 3.10, ciepły worker ARC, log ZSL | usługi aparatu |
| 2 | W3 | HAL i cpp_snapshot: naprawa artefaktów tnrwin (CDS przy TNR) | usługi |
| 3 | W6 | HAL, icarosd i sensor_ack: izolacja CDS/TNR, dopasowanie RAW do aparatu, EXIF lampy przy ZSL, halarczoom, tempconnect, ccistamp | usługi |
| 4 | W4 (zawiera W5) | para AF: afzoom (okno AF przy zoomie) i afaedark (AF i AE w ciemności) | usługi |
| 5 | W7 | **boot.img** (shift CCI), SELinux `lumia_camera_app`, APK 9665 | **reboot** |
| 6 | W8 | AF, kolor i HAL: afwinbf, vibstep, arcwinscale | usługi |

Skrypty nie zmieniają żadnego propa `re16.*`. Nowe funkcje są domyślnie wyłączone. Już włączone na stałe propy zostają bez zmian.

W9 jest w toku i nie wchodzi do paczki.

## Przed wgraniem
1. Podłącz Lumię kablem USB (serial `<SERIAL>`). W7 restartuje telefon, a adb przez Wi-Fi znika po restarcie.
2. Sprawdź stan telefonu. To polecenie niczego nie zmienia:

   ```bash
   bash wgraj.sh --sprawdz
   ```

3. Po W7 skopiuj `../W7-latki-pending/deploy/phone-backup/` poza katalog roboczy. Instrukcja odzyskiwania przez LK2ND jest w `../W7-latki-pending/deploy/README.md`.

## Wgranie

```bash
bash wgraj.sh
```

Po błędzie skrypt się zatrzymuje. Wznowienie od danego etapu: `START=W6 bash wgraj.sh`. Wycofanie w odwrotnej kolejności: `bash wycofaj.sh`. `KONIEC=W7` zatrzymuje wycofywanie na danym etapie. Log zapisuje się w `wgranie-*.log`.

## Testy po wgraniu
Propy włączaj po jednym, według kolejności z `PROCEDURA-TESTU.md` każdego etapu:

1. W7: `ps -Z` dla aparatu (domena `lumia_camera_app`) i brak nowych AVC.
2. `arcworker=1`: czas drugiego i kolejnych zdjęć, LMK.
3. `zsl`.
4. `tnrwin=1`: ruch w podglądzie, bez bloków i zafarbu.
5. `afaedark=1`: ciemny kąt.
6. `afzoom=1`, potem `afwinbf=1`: tap-AF na tekście przy 1×, 2× i 4×.
7. `vibstep=1`: kolor.
8. `arcwinscale=1` i `halarczoom=1`: zoom w 4:3 i **16:9**, bez rozciągnięcia.
9. `tempconnect=1` i `ccistamp=1` z `ackdiag=1`.

Co działa, zostaje włączone na stałe (decyzja właściciela).
