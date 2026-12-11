# Modem · plan odczytu i warunki ewentualnej zmiany

Plan bez modyfikacji NV, EFS, MCFG lub MBN. Bieżące ustalenia nie wyznaczają żadnej zatwierdzonej wartości do zmiany.

1. Na v22 uruchomić sondę opisaną w [procedurze telefonu](TEST-TELEFONU.md). Sonda wywołuje wyłącznie funkcje wyszukiwania usług QCCI. Instancja 128 to port qcril z badanego przebiegu, nie numer subskrypcji. Dwa wywołania per usługa wykonują oddzielne odczyty i mogą się różnić przy restarcie modemu.
2. Jeśli `lookup_128_rc=0` dla NAS/WDS oraz IMSA/IMSS, a qcril dalej przekracza timeout w tym samym oknie, sprawdzić transport, wersję IDL, inicjalizację i różnicę domen SELinux. Jeśli NAS/WDS działają na 128, a IMSA/IMSS są na innej instancji, zebrać także PDC oraz mapę instancji dla każdego gniazda w próbie DSDS. Jeśli NAS/WDS działają, a usługi IMS nie pojawiają się wcale, sprawdzić firmware i PDC. Jeśli wszystkie zapytania zawodzą, wynik dotyczy dostępu sondy.
3. Jeżeli jest już sprawdzony transport QMI dla tego modemu, odczytać z hosta listę profili i stan. Zmiennej `QMI_DEVICE` nadać rzeczywisty URI lub węzeł ustalony dla modemu Lumii, np. na podstawie `qrtr-lookup` na hoście mającym dostęp do QRTR modemu. Opcje potwierdzono w lokalnym `qmicli`. Transport QRTR/CDC-WDM na Lumii pozostaje niepotwierdzony. Typową ścieżką starego stosu jest QMUX przez SMD. Samo adb nie zapewnia połączenia qmicli z tym modemem.

   ```sh
   qmicli -d "$QMI_DEVICE" --pdc-list-configs=software
   qmicli -d "$QMI_DEVICE" --dms-get-capabilities
   qmicli -d "$QMI_DEVICE" --imsa-get-ims-registration-status
   qmicli -d "$QMI_DEVICE" --imsa-get-ims-services-status
   qmicli -d "$QMI_DEVICE" --ims-get-ims-services-enabled-setting
   ```

   W wyniku PDC zachować aktywny i oczekujący identyfikator oraz subskrypcję, jeżeli są udostępniane. Lokalna binarka qmicli ma funkcje PDC GET_SELECTED i odczytu active/pending ID. Jeśli narzędzie nie poda aktywnego ID konkretnej subskrypcji, status oznaczyć jako nieustalony. Brak sprzętowego transportu lub obsługi GET zatrzymuje próbę na tym etapie. Nie przełączać USB na DIAG dla tej próby bez odrębnego uzgodnienia.
4. Porównać aktywny identyfikator z katalogiem profili oraz hashami oryginałów:

   ```sh
   for profile in common/row/gen_3gpp eu/ee/consumer na/att/volte; do
       p="local-resources/extracted/modem-firmware/image/modem_pr/mcfg/configs/mcfg_sw/generic/$profile/mcfg_sw.mbn"
       sha256sum "$p"
       python3 -I android-19-port/volte/mbn_items.py "$p"
   done
   ```

## Ścieżki do odczytu i porównania

| Ścieżka w modemie | Cel odczytu |
|---|---|
| `/nv/item_files/ims/IMS_enable` | Obecność i surowy stan włączenia. |
| `/nv/item_files/ims/ims_operation_mode` | Tryb pracy IMS. |
| `/nv/item_files/modem/mmode/voice_domain_pref` | Domena głosu, z zachowaniem możliwości CS. |
| `/nv/item_files/modem/mmode/sms_domain_pref` | Domena SMS. |
| `/nv/item_files/ims/qp_ims_sms_config` | Ustawienia SMS i potencjalne dane operatora. |
| `/nv/item_files/ims/qp_ims_voip_config` | Ustawienia głosu i potencjalne dane operatora. |
| `/nv/item_files/ims/qp_ims_ut_config` | Powiązanie ustawień UT z operatorem. |

Odczyt samych plików wymaga potwierdzonego klienta OEM/DIAG z obsługą EFS2 GET/READ i mapowania ścieżek do subskrypcji. W archiwum dostępny był parser MBN, bez sprawdzonego klienta EFS2 dla Lumii. qmicli daje niezależne odczyty PDC i IMSS, a nie zawartość tych plików. Znaczenie prefiksu `0x07`, zgodność struktur i wartości Orange są niepotwierdzone.

## Kopia, akceptacja i wycofanie

- Najpierw porównać mapę partycji z kopią v22 w `flash-12l-20261126/backup10`. Przed jakąkolwiek zatwierdzoną próbą zmiany wykonać świeżą kopię tego egzemplarza w recovery przy niepracującym modemie. Przykład odczytu z TWRP, po ręcznym potwierdzeniu właściwego urządzenia i ścieżki:

  ```sh
  # L oznacza numer seryjny Lumii, DIR lokalny katalog kopii tylko dla właściciela.
  set -e
  mkdir -m 700 -p "$DIR"
  for p in modemst1 modemst2 fsg fsc; do
      target="/dev/block/bootdevice/by-name/$p"
      expect=$(adb -s "$L" shell "blockdev --getsize64 '$target'" | tr -d '\r')
      adb -s "$L" exec-out "dd if='$target' bs=1048576" > "$DIR/$p.img"
      test "$(wc -c < "$DIR/$p.img")" = "$expect"
  done
  (cd "$DIR" && sha256sum modemst1.img modemst2.img fsg.img fsc.img > SHA256SUMS && sha256sum -c SHA256SUMS)
  ```

  Jeżeli którejś partycji nie ma, zweryfikować wariant GPT i udokumentować różnicę. Zebrać także kopię bajtową każdego zatwierdzanego elementu EFS, z informacją czy wcześniej istniał, rozmiarem, hashem, subskrypcją i aktywnym ID. Kopie mogą zawierać dane identyfikujące urządzenie.
- Do osobnego zatwierdzenia podać dokładną listę plików, istniejące wartości, proponowane wartości, źródło ich zgodności z firmware i kontem operatora, warunek przerwania i metodę odtworzenia. Bez tych danych lista zmian pozostaje pusta. OEM-signed MBN-y pozostają w formie fabrycznej. Test nie używa profilu z innego operatora ani zmienionego IMEI/TAC lub modelu.
- Plan wycofania po ewentualnej zgodzie zaczyna się od przywrócenia tylko zatwierdzonego podzbioru plików z własnej kopii, z weryfikacją hashy po odczycie. Jeśli nie ma dostępu do EFS albo radio utraciło działanie, przygotować osobną procedurę recovery dla własnych obrazów i dokładnej mapy partycji, z weryfikacją długości i hashy przed i po. Przywracanie jest również zapisem i wymaga decyzji właściciela. Po wycofaniu sprawdzić SIM, LTE, dane, SMS i CSFB.
