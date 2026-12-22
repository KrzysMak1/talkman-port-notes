# W6 dla Opusa · Codex (W6)

Mini-paczka po W1 → W2 → W3, na urządzenie testowe talkman. W4 jest oddzielną parą AF i zawiera W5. Nie instalować starszej pary W5 na W4. W6 nie zmienia AF, Chromatix, workera, boot, APK ani polityki. Wymaga workera W1 zgodnego z ARC v2 oraz snapshot W3. Skrypt sprawdza sumy trzech wymienianych plików, nie całego obrazu.

| Plik | Oczekiwana baza | W6 |
|---|---|---|
| vendor/lib/hw/camera.msm8992.so | W3 b25696a8 | 9e27f6a4 |
| vendor/bin/talkman-icarosd | W2 7c10cd51 | 0d339d97 |
| vendor/lib/libtalkman_sensor_ack.so | W1 816d272b | 39632ea9 |

Pełne sumy są w new.sha256. Przed wgraniem zamknąć aparat i zachować oryginalne phone-backup każdej wersji. Nie przenosić kopii między telefonami. Skrypty dla Opusa po zgodzie na test urządzenia, z katalogu deploy. Domyślne LUMIA=<PHONE-IP>:5555 i MODE=restart.

```bash
(cd new && sha256sum -c ../new.sha256)
bash deploy.sh
```

Powtórne wgranie pomija zgodne pliki. MODE=reboot uruchamia ponownie telefon po podmianie. Nieznana baza przerywa operację. Przed pierwszym mv skrypt przesyła i weryfikuje wszystkie zmieniane pliki. Przy błędzie próbuje usunąć .w6tmp i wznowić usługi w trybie restart. Przerwanie między mv może zostawić zestaw mieszany. Po utracie połączenia sprawdzić sumy oraz stan qcamerasvr, camera-provider-2-4, cameraserver i talkman-icarosd. Powtórzyć instalację z oryginalną kopią albo wycofać zmiany.

Weryfikacja obejmuje zmianę kamer i próbę 0→1→0 dla każdego propa osobno, z nową sesją. Zobacz [raport](../RAPORT.md) i [testy odłożone](../../../../KOLEJKA-1do1.md). Skrypt nie zmienia właściwości. W razie błędów odtworzyć wcześniejsze propy i uruchomić `bash rollback.sh` w tym samym katalogu. Wycofywać w kolejności W6 → W3 → W2. Nie usuwać kopii do zakończenia testów.

Pliki z ../pending/ stanowią odrębne propozycje integracji. Nie nakładać ich skryptem wdrożeniowym. Łatka SELinux wymaga kompilacji polityki i testu enforcing. Łatka CCI wymaga osobnego boot z bazą W1. Łatka aplikacji porządkuje stałą, nie wymaga wymiany APK do testów W6.
