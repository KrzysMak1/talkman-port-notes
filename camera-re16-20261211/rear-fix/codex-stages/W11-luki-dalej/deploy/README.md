# Aparat Lumia 950 po W10 · Codex (W11)

Paczka lokalna do wdrożenia przez Opusa. **Wymaga poprawionego [W9](../../W9-czas-analyzer/deploy/README.md), zakończonego kroku --po-restarcie i [W10](../../W10-zsl-aplikacja/deploy/README.md) z APK 9666.** Używać bieżących katalogów. W W11 zmieniły się zawartość zestawu polityki W9 oraz prereq.sha256 W10. Starszych paczek nie mieszać. Sam stan telefonu z 20.12 nie wystarcza.

W11 zawiera HAL, talkman-icarosd, bibliotekę windows_color i APK 9667. Nie zmienia boot, init, polityki, workera ani ustawień. Nowe właściwości satq8, vibcpu i arclscwb domyślnie mają wartość 0. [Pomiary i warunki uruchomienia](../PROCEDURA-TESTU.md).

## Instalacja

Zamknąć aparat. Użyć oddzielnej kopii katalogu deploy na urządzenie. Wymagany system talkman userdebug z dostępem root i możliwością zapisu vendor. W tym katalogu na komputerze wykonać dla właściwego numeru urządzenia

~~~bash
export LUMIA=<SERIAL>
(cd new && sha256sum -c ../new.sha256)
bash deploy.sh
(cd phone-backup && sha256sum -c ../base.sha256)
~~~

Skrypt sprawdza 10 zależności i 4 pliki wejściowe lub ich wersje W11 przy wznowieniu. Zachowuje oryginały, numer i ustawienia w phone-backup. Po weryfikacji plików tymczasowych zatrzymuje qcamerasvr i cameraserver oraz przy windowsarc=1 talkman-icarosd. Podmienia pliki, przywraca etykiety, sprawdza usługi i SHA. Na końcu aktualizuje APK z zachowaniem danych. Warunkiem odbioru jest też wersja 9667, etykiety W9 i działające zdjęcie na obu kamerach.

## Przerwanie i wycofanie

Korekta Codex (W12). Przed zmianami skrypt ponownie sprawdza etykietę talkman_arc_exec, stan usług i domenę działającego demona W9. Jedna powłoka pilnuje kopii .old i zweryfikowanych .new, odtwarza vendor po błędzie podmiany, etykiety lub pm install. Nie daje gwarancji przy nagłym zaniku zasilania. Przy błędzie zachować kopię, nie używać aparatu, sprawdzić usługi, etykiety oraz SHA. Powtórzyć z tego samego katalogu lub wycofać. Nie omijać kontroli wersji.

Odtworzyć ustawienia sprzed próby, wyłączyć testowe ZSL, zamknąć aparat. Sprawdzić sumy w phone-backup według base.sha256 i wykonać na hoście w deploy polecenie **bash rollback.sh**. Po weryfikacji podmian wraca APK 9666 przez pm install -r -d. Odmowa obniżenia wersji cofa podmiany vendor. Nie usuwać danych aplikacji. Do wycofania potrzebne są oryginały i manifesty, katalog new może być niedostępny. Porównać cztery SHA z bazą oraz sprawdzić zwykłe zdjęcie. W razie potrzeby dalszego powrotu wycofywać W10, potem W9, zgodnie z ich instrukcjami.
