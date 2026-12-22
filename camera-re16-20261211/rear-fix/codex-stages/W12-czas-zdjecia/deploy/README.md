# Aparat Lumia 950 po W11

Codex (W12) · 21.12.2026 · paczka offline dla Opusa

**Wymagany stan wejściowy** to [W9](../../W9-czas-analyzer/deploy/README.md) po restarcie i pozytywnej kontroli `--po-restarcie`, następnie [W10](../../W10-zsl-aplikacja/deploy/README.md) i [W11](../../W11-luki-dalej/deploy/README.md) z APK 9667. Używać aktualnych katalogów. Przed W9 sprawdzić SHA vendor_file_contexts. Na żadnym kroku nie przełączać na enforcing.

W12 wymienia HAL, demona, workera, trzy pliki SELinux i aplikację. Nie zmienia boot, init ani właściwości. Wszystkie przełączniki W12 są domyślnie wyłączone. Wyjątkiem w sensie dostępności jest przygotowanie zegarów, którego paczka w ogóle nie zawiera.

## Instalacja na komputerze operatora

1. Zachować kopię systemu pozwalającą odzyskać vendor także przy problemach z rozruchem. Zamknąć aparat. Użyć osobnego katalogu deploy na urządzenie. Wymagany talkman userdebug z root i zapisywalnym vendor. Ustawić zmienną LUMIA zgodnie z numerem urządzenia. Sprawdzić sumy platformy i system_ext według W9.
2. W katalogu deploy wykonać `(cd new && sha256sum -c ../new.sha256)`, następnie `bash deploy.sh` i `(cd phone-backup && sha256sum -c ../base.sha256)`. Skrypt porównuje siedem zależności, sześć plików vendor i APK, dopuszcza wznowienie z własnej sprawdzonej kopii. Przed zapisem ponawia kontrole W9 obejmujące typ talkman_arc_exec, usługi i domenę demona przy windowsarc=1. Błąd 6 przy tej kontroli oznacza zatrzymanie bez przesyłania plików.
3. Po sukcesie **ponownie uruchomić system**. Zweryfikować siedem SHA docelowych, wersję 9668 i certyfikat, ładowanie polityki oraz działanie qcamerasvr i cameraserver. Przy windowsarc=1 potwierdzić talkman-icarosd w u:r:talkman_arc:s0, plik demona w talkman_arc_exec i /data/vendor/camera/windows-arc.sock w talkman_arc_socket również po restorecon tego gniazda. Sprawdzić AVC. W9 --po-restarcie jest krokiem przed W10, jego manifest nie pasuje już po W12.
4. Zdjęcie bez opcji W12 z obu kamer, potem [procedura A/B](../PROCEDURA-TESTU.md). Nie łączyć starego CIL z nową polityką binarną.

## Przerwanie i wycofanie

Kopie .w12.new mają sprawdzane sumy. W jednej zdalnej powłoce skrypt zachowuje oryginalne inode jako .w12.old, podmienia pliki, sprawdza etykietowanie i SHA, następnie wykonuje pm install -r. Pułapka błędów przywraca vendor także po odmowie instalacji. Brak obsługi dowiązań twardych przerywa operację przed pierwszą podmianą. Zanik zasilania, utrata transportu podczas zatwierdzania APK oraz błędy po pomyślnej instalacji wymagają sprawdzenia obu manifestów i stanu usług. Przy kodzie 8 zachować kopie i ślady .old, nie restartować z niespójną polityką.

Przywrócić ustawienia sprzed próby i wyłączyć testowe opcje. Zamknąć aparat. Z oryginalnego katalogu, po sprawdzeniu phone-backup względem base.sha256, wykonać `bash rollback.sh`. APK 9667 wraca przez pm install -r -d bez czyszczenia danych. Po powodzeniu przywrócenia całego zestawu ponownie uruchomić system, zweryfikować base.sha256, prereq.sha256, etykiety, usługi i oba aparaty. Nie usuwać danych aplikacji w razie odmowy downgrade. Dalszy powrót w kolejności W11, W10, W9 według ich instrukcji.
