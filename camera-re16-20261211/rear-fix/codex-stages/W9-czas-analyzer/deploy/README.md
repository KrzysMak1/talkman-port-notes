# W9 po W8 · Codex (W9)

Lokalna paczka dla talkmana z W7 (boot, APK 9665 i SELinux) oraz W8. Bez zmian boot, APK i ustawień. W9 **wymaga ponownego uruchomienia telefonu**. Skrypty są dla Opusa. W W9 wykonano wyłącznie test na plikach.

* `new.sha256` zawiera HAL z W8 po zmianach, demona W2 po zmianach, workera oraz cztery pliki wymienione też w `policy.sha256`. Te cztery to vendor_file_contexts, vendor_sepolicy.cil, precompiled_sepolicy i init/talkman-icarosd.rc. Stanowią jeden zestaw. Nie wgrywać samego rc ani samej polityki.
* `base.sha256` wskazuje oryginały. HAL i demon według W8, CIL i precompiled według W7. Worker i rc z zachowanej bazy, porównane z out przed buildem. Dla vendor_file_contexts podstawą jest out sprzed W9. Na telefonie ten ostatni SHA nie został potwierdzony. Przy rozbieżności zachować plik do porównania, nie omijać kontroli.
* `prereq.sha256` sprawdza AF, kolor, sensor_ack, stock-afd, seapp i MAC. Przed wgraniem osobno sprawdzić wersję APK, boot i etykietę klienta według W7. Przygotować możliwość odzyskania /vendor poza uruchomionym Androidem i zachować kopię W7. Nie zmieniać trybu SELinux.

## Wgranie przez Opusa

Zamknąć aparat. Użyć właściwego egzemplarza i osobnego katalogu kopii na urządzenie. W katalogu deploy na hoście z dostępem root do urządzenia wykonać

```bash
export LUMIA=<SERIAL>
(cd new && sha256sum -c ../new.sha256 && sha256sum -c ../policy.sha256)
bash deploy.sh
(cd phone-backup && sha256sum -c ../base.sha256)
```

### Aktualizacja Codex (W11)

Skrypt sprawdza też cztery odciski polityki platformy i system_ext z out. Po kopii hosta wgrywa pliki .w9.new i weryfikuje sumy przed podmianą. Jedna powłoka na urządzeniu tworzy dowiązania do oryginałów, robi serię mv i sprawdza komplet przed sync. Przy błędzie przywraca oryginały. Nie zatrzymuje ani nie uruchamia usług. Nie otwierać aparatu do końca procedury.

Po sukcesie uruchomić system ponownie i wykonać `bash deploy.sh --po-restarcie`. Sprawdza running, etykietę pliku i domenę procesu (gdy windowsarc=1). Przy starej etykiecie przywraca ją dopiero z załadowaną polityką W9 na zapisywalnym vendor. Kod 7 oznacza konieczność kolejnego restartu i powtórzenia tej kontroli. Kod 6 wymaga weryfikacji etykiety, usług i AVC. Przed W10 zaliczyć [próby W9](../PROCEDURA-TESTU.md).

**Po utracie zasilania, połączenia lub błędzie transakcji nie restartować z niepełnym zestawem.** Seria mv nie jest atomowa przy awarii zasilania. Porównać siedem SHA z base i new, w razie mieszanego zestawu odtworzyć wszystkie oryginały z phone-backup przed restartem. Zweryfikować kopie .w9.old przed ich usunięciem.

## Powrót do W8

Odtworzyć zapisane wartości propów, zamknąć aparat. W tym samym katalogu uruchomić

```bash
(cd phone-backup && sha256sum -c ../base.sha256)
bash rollback.sh
```

Wymagany komplet oryginałów i oba manifesty. Pliki new/ mogą być niedostępne. Przywracany jest też poprzedni typ vendor_file demona. Po potwierdzeniu sum ponownie uruchomić telefon, sprawdzić bazę W8, domenę camera demona i zdjęcie kontrolne. W stanie W8 może wrócić znany AVC connectto. Przy braku startu systemu odtworzyć siedem oryginałów z phone-backup w trybie odzyskiwania z zachowaniem ścieżek, praw, właściciela root i etykiet W8. Nie mieszać z wycofaniem boot ani APK.

W11 pozostawia typ vendor_file demona na czas pierwszego rozruchu. Dokończenie etykiet przez --po-restarcie jest obowiązkowe. Kod 8 oznacza napotkanie pozostawionej kopii .w9.old lub niepotwierdzone odtworzenie. Przerwać procedurę i porównać zestaw według zasad odzyskiwania powyżej.
