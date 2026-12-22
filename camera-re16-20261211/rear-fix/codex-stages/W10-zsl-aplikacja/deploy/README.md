# W10 po W9 · Codex (W10)

Paczka lokalna dla Opusa, talkman userdebug. Domyślnie ZSL aplikacji jest wyłączone. Najpierw pełne [W9](../../W9-czas-analyzer/deploy/README.md) z jego restartem telefonu, etykietami i APK W7 9665. Zapisany stan W8 z 20.12 sam nie wystarczy. Nie pomijać niezgodności SHA. W10 nie podmienia boot, workera, init ani SELinux.

## Instalacja na telefonie przez Opusa

Zachować cały katalog deploy, osobny dla każdego egzemplarza. Zamknąć aparat. Potrzebny dostęp root przez transport urządzenia i możliwość zapisu /vendor. Z komputera w tym katalogu wykonać

```bash
export LUMIA=<SERIAL>
(cd new && sha256sum -c ../new.sha256)
bash deploy.sh
(cd phone-backup && sha256sum -c ../base.sha256)
```

Skrypt kontroluje prereq.sha256 oraz stan W9/W10 dla każdego pliku i W7/W10 dla APK. Zapisuje oryginały w phone-backup wraz z identyfikatorem i zrzutem ustawień aparatu. Przygotowuje pliki tymczasowe, kontroluje SHA, zatrzymanie i start usług oraz SHA po podmianie. Zatrzymuje qcamerasvr i cameraserver oraz talkman-icarosd przy windowsarc=1. HAL pracuje w cameraserver. Ustawia tryb 0755 dla demona, 0644 dla HAL i wykonuje restorecon. Na końcu instaluje APK przez aktualizację z zachowaniem danych. Zobacz [procedurę pomiarową](PROCEDURA-TESTU.md).

## Przerwanie i powrót

Po przerwaniu sprawdzić usługi i etykiety, zachować kopię. Trap próbuje posprzątać i wznowić usługi, utrata połączenia może pozostawić stan częściowy. Użyć ponownie tego samego katalogu do wznowienia lub wycofania.

Wyłączyć ZSL w aplikacji, przywrócić zapisane propy i zamknąć aparat. Wykonać `bash rollback.sh`. W10 kontroluje integralność kopii także bez katalogu new. Najpierw próbuje powrotu do 9665 przez install -r -d. Jeśli system odmówi obniżenia wersji, skrypt wychodzi przed zmianą vendor. Nie usuwać aplikacji ani danych automatycznie. Po powrocie sprawdzić wersję APK, SHA plików W9 i uruchomienie aparatu. Skrypty nie ustawiają propów.
