# Paczka W7 dla Opusa

Codex (W7) · talkman userdebug · 20.12.2026

Na bazie W1 zachowaj kolejność **W2 → W3 → W6 → W4 → W7**. W4 zawiera W5. Zanim uruchomisz skrypt, przeczytaj [procedurę testu i powrotu](../PROCEDURA-TESTU.md). Na urządzeniu musi być boot W1 i APK 9664 W1. Domyślne urządzenie to `<SERIAL>`, wybór przez `LUMIA`. Zachowaj katalog w całości. Skrypty używają wspólnego `transfer.sh`. Zmieniają cztery pliki vendor, obraz rozruchowy i APK. Nie zapisują propów.

| Plik | Do czego służy |
|---|---|
| `prereq.sha256` | Trzy moduły W6 i para AF W4 wymagane na telefonie |
| `base.sha256` | Cztery oczekiwane pliki SELinux sprzed W7 |
| `files.txt` | Ścieżki podmieniane w vendor |
| `new.sha256` | Sześć plików do sprawdzenia z katalogu new |
| `check-phone.py` | Lokalna kontrola zrzutu procesów lub par CCI i TalkmanSensorACK po restarcie |

Kontrola lokalna bez urządzenia — `(cd new && sha256sum -c ../new.sha256)`.

Na urządzeniu testowym `bash deploy.sh` tworzy własną kopię `phone-backup/` przed zapisem i po weryfikacji wyniku restartuje telefon. Nie nadpisuj tej kopii. Po błędzie SHA po podmianie zachowaj połączenie, nie uruchamiaj usług ani rebootu. W tym samym katalogu `bash rollback.sh` przywraca stan sprzed W7. Skrypt wymaga działającego roota na uruchomionym Androidzie. Nie naprawia urządzenia, które nie startuje.

## Odzyskiwanie, gdy telefon nie uruchamia się po W7 (Opus 20.12, po recenzji)
Zapis boot przez `dd` nie jest atomowy. Jeśli Android nie wstanie (zanik zasilania w trakcie, złe jądro):
1. Przed wdrożeniem skopiuj cały `phone-backup/` poza katalog roboczy (np. `~/Lumia950/kopie/W7-phone-backup-$(date +%F)`).
2. Wejdź do LK2ND (fastboot) jak w E7 `PROCEDURA-TESTU.md` p. 3.
3. `fastboot boot phone-backup/boot.img` (jednorazowy start starego jądra), a po starcie Androida `bash rollback.sh`.
   Ostatecznie `fastboot flash boot phone-backup/boot.img` (tylko gdy rollback nie działa).
Po nieudanym deploy przed znacznikiem `pending` usuń ręcznie częściowy `phone-backup/`, inaczej ponowne deploy odmówi.
