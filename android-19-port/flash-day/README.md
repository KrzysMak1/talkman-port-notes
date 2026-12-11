# Dzień wgrania 12L: kopia, wgranie, sprawdzenie, wycofanie

Wszystko wymaga zgody właściciela i działa tylko z `adb -s <SERIAL>`.

**Kolejność względem `powrot-do-androida-20261124.md`:**
- krok 0 (Windows) i krok 1 (przywrócenie Androida 18.1 z obrazu 20.11) bez zmian;
- potem ten zestaw zamiast „Na końcu zaktualizować drzewo ROM”;
- testy aparatu 2–9 z przewodnika dotyczą 18.1. Na 12L Aparat 9646 jest już w systemie, a przełączniki ARC/LTM trzeba wtedy sprawdzić na nowo.

## Kroki

0. **Kabel i bateria:** bateria co najmniej 60%. Kabel do komputera **wpiąć raz, przed wejściem do TWRP**, i nie wyjmować do końca.
   - Wpięcie kabla może zrestartować telefon (spadek zasilania, `rom-current-20261124/usb-reboot.md`).
   - Restart w trakcie instalacji nie rusza TWRP ani danych. Wystarczy powtórzyć krok 3.
1. **Właściwości z Androida 18.1** (jeszcze w systemie):

   ```bash
   python3 backup_12l.py props --out ../../flash-12l-YYYYMMDD/props
   ```

2. **Kopia partycji w TWRP** (ok. 30–40 min, userdata 27 GB):

   ```bash
   python3 backup_12l.py backup --out ../../flash-12l-YYYYMMDD/backup
   ```

   - Kopiuje boot, recovery, system, vendor, cache, persist, misc, metadata, userdata i obie GPT, z SHA-256.
   - Potem sprawdzenie kopii, tylko odczyt:

   ```bash
   python3 rollback_12l.py --backup ../../flash-12l-YYYYMMDD/backup --check
   ```

3. **Wgranie** (bez czyszczenia danych):

   ```bash
   python3 flash_12l.py --backup ../../flash-12l-YYYYMMDD/backup
   ```

   - Odmówi bez pełnej kopii, przy innej sumie paczki albo innych rozmiarach partycji.
   - Ustawienia TWRP jak 25.10: podpis sprawdzany, bez czyszczenia, bez restartu.
4. **Odczyt i porównanie** (jeszcze w TWRP):

   ```bash
   python3 backup_12l.py backup --out ../../flash-12l-YYYYMMDD/readback --parts boot,system,vendor
   ```

   ```bash
   python3 verify_12l.py verify --readback ../../flash-12l-YYYYMMDD/readback
   ```

   - Oczekiwany wynik: PASS dla system, vendor i boot.
   - Wzorzec jest odtworzony z paczki (`verify_12l.py reference`, zrobione).
   - Sprawdzone na sucho: obrazy z budowania dają PASS, jeden zmieniony bajt daje FAIL z numerem bloku.
5. **Start 12L:** restart do systemu z TWRP.
   - **Pierwszy start może trwać 15–30 min:** kompilacja wszystkich aplikacji pod nowy ART. Nie przerywać wcześniej.
   - Po starcie (w `android-19-port/tools`):

   ```bash
   python3 check_12l.py
   ```

   ```bash
   python3 fetch_bootlog.py
   ```

6. **Gdy system nie wstaje** (logo powyżej 30 min albo pętla restartów):
   - wejść do TWRP (system 12L nie rusza recovery);
   - pobrać czarną skrzynkę z `/cache/talkman-bootlog`:

   ```bash
   python3 ../tools/fetch_bootlog.py
   ```

   - potem albo poprawka i ponowne wgranie, albo wycofanie.
7. **Wycofanie do 18.1** z danymi sprzed wgrania:

   ```bash
   python3 rollback_12l.py --backup ../../flash-12l-YYYYMMDD/backup --overwrite-phone
   ```

   - Zapisuje boot, system, vendor, cache i userdata metodą z 30.10 (`exec-in` → `gzip -d | dd`).
   - Po każdej partycji liczy SHA-256 na telefonie i porównuje z kopią.
   - Nigdy nie zapisuje recovery, persist, modemu ani GPT.
   - Pełny obraz eMMC z 20.11 zostaje ostatnią linią wycofania.

## Ryzyka wgrania 11 → 12 bez czyszczenia danych

| Ryzyko | Stan | Uzasadnienie / co zrobione |
| --- | --- | --- |
| Inne klucze podpisu, czyli pętla restartów z „mismatched certificates” | **niskie** | Na telefonie 18.1-20261025 ma `ro.build.tags=test-keys` (napis `release-keys` jest tylko w nadpisanym fingerprincie). Certyfikat OTA paczki 25.10 i 12L jest ten sam (`A4:0D…`, testkey), certyfikat `platform` w obu drzewach też (`C8:A2…`). |
| Szyfrowanie /data | **brak** | Na Lumii `ro.crypto.state=unsupported`, więc nic do migracji. TWRP widzi `/data`, a fstab jest bez zmian i niczego nie formatuje. |
| Klucze keystore → keystore2 | średnie | 12L przenosi stare klucze przy pierwszym użyciu (legacy migrator, Keymaster 3.0 programowy przez km_compat). Ryzyko dotyczy aplikacji z własnymi kluczami, np. bankowych. Nie da się tego sprawdzić bez telefonu. |
| Trwałe właściwości z 18.1 | średnie | `persist.*` z `/data` mają pierwszeństwo przed wartościami z ROM-u. Przełączniki z testów A/B 18.1 (ARC, LTM, aparat) zostaną. Krok 1 je zapisuje. Po starcie porównać z ROM-em: `check_12l.py` pokazuje `windowsarc`, reszta w `persist-props.txt`. |
| Aparat z `/data` (aktualizacja) | niskie | 9646 w systemie ma wyższy `versionCode` niż 9643/9645 wgrywane przez `install.py`, więc system wygrywa. Lista pakietów jest w kroku 1. |
| Długi pierwszy start | pewne | Kompilacja dex. Czarna skrzynka czeka do 1 h, a `state.txt` co 30 s pokazuje postęp. |
| Powrót 12 → 11 bez kopii | **niemożliwy** | 12L nieodwracalnie przenosi bazy (pakiety, ustawienia, keystore2). Dlatego userdata jest w kopii obowiązkowo, a wycofanie zapisuje ją w całości. |
| Restart przy wpięciu kabla | znany | Patrz krok 0. Pakiet zapisuje tylko system, vendor i boot, więc przerwana instalacja niczego poza nimi nie psuje. |

## Pliki

- `backup_12l.py`: kopia, tylko odczyt.
- `flash_12l.py`: wgranie.
- `verify_12l.py`: porównanie na komputerze.
- `rollback_12l.py`: wycofanie.
- `phone.py`: wspólne funkcje adb, w tym pomocnik SHA-256 z 30.10, bo TWRP 3.7.0 nie ma `sha256sum`.
- `../tools/fetch_bootlog.py`: czarna skrzynka.
