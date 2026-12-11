# Narzędzia do pierwszego uruchomienia 12L na Lumii 950

Oba narzędzia działają tylko z `adb -s <SERIAL>` (Lumia). Infinix nigdy nie jest celem.

## `check_12l.py`: kontrola po pierwszym starcie (tylko odczyt)

```bash
python3 check_12l.py --out check-12l-report.md
```

Wykonuje wyłącznie polecenia odczytu (`getprop`, `dumpsys`, `cat`, `ls`, `iptables -L`, `logcat -d`, `dmesg`) i niczego nie zmienia na telefonie. Każde sprawdzenie dostaje PASS, WARN albo FAIL z dowodem. Na końcu zapisuje raport w Markdown.

| Obszar | Co sprawdza |
| --- | --- |
| system | start zakończony, Android 12, urządzenie talkman, SELinux permissive, brak trybu ładowania, liczba tombstone |
| jądro | 3.10.108, `/dev/vndbinder`, cpuset, `/acct`, przyczyny PON, brak wyzwolenia ładowarki przy zwykłym starcie |
| usługi | radio, cameraserver, audioserver, netd, surfaceflinger, qseecomd, ARC (`talkman-icarosd`), AWB, vndservicemanager, keystore2, koniec oczekiwania na QSEE |
| sieć | `bpf.progs_loaded=1`, netd w trybie xt_qtaguid, łańcuchy iptables (zapora per aplikacja, oszczędzanie danych, doze), qtaguid, ping |
| radio | stan SIM, rejestracja, poziom sygnału, konfiguracja LTE+ |
| aparat | 2 kamery, `cameraserver` 32-bitowy, Aparat 9646, ARC |
| reszta | dźwięk, GPS, czujniki, bateria |

## `usb_insert_logger.py`: restart po wpięciu kabla do komputera

Tło jest w `rom-current-20261124/usb-reboot.md`: PMIC zgłasza UVLO i SMPL, pstore jest pusty, czyli to zanik zasilania.

```bash
python3 usb_insert_logger.py start
```

```bash
python3 usb_insert_logger.py fetch
```

```bash
python3 usb_insert_logger.py stop
```

- `start` wgrywa na telefon skrypt (`/data/local/tmp/usb-insert/`). Co 50 ms zapisuje napięcie, prąd, poziom i stan baterii, obecność, typ i limit prądu USB, limit wejścia oraz DC. Po każdej próbce wywołuje `sync`, żeby dane sprzed zaniku zasilania przetrwały.
- Na czas pomiaru włącza logi sterownika ładowarki (`debug_mask=0xff`). `stop` i każdy restart przywracają poprzednią wartość.
- **Test:** uruchomić rejestrator, odłączyć kabel, odczekać 10 s i podłączyć kabel do komputera. Najlepiej przez ADB po Wi-Fi, a jeśli przez kabel, to odłączyć go po `start`.
- `fetch`, także po restarcie, zbiera log, przyczyny PON, dmesg, pstore i `dumpsys battery` do katalogu `usb-insert-<data>`.

## `fetch_bootlog.py`: czarna skrzynka startu

```bash
python3 fetch_bootlog.py
```

- **Co zapisuje telefon:** usługa `talkman-bootlog` (od `post-fs`, przed QSEE i vold) w `/cache/talkman-bootlog/boot.0` (najnowszy), `boot.1`, `boot.2`:
  - ślady poprzedniego startu (pstore, last_kmsg);
  - `dmesg` co 5 s;
  - `logcat -b all` (8 × 1 MiB);
  - stan usług `init.svc.*` co 30 s;
  - na końcu `ps`, `getprop` i listę tombstone.
- **Kiedy kończy:** 2 min po `sys.boot_completed=1` albo po 1 h, jeśli start się nie kończy.
- **Wyłączenie:** `setprop persist.vendor.talkman.bootlog 0`.
- **Gdzie działa skrypt:** z Androida i z TWRP, bo `/cache` nie jest szyfrowany. Pobiera katalog i pokazuje, który start się zakończył, ostatni czas działania i usługi w stanie `restarting`.

## `monthly_update.py` — comiesięczne łatki Lineage (26.11.2026)

- `python3 monthly_update.py check` (domyślnie): sprawdza 273 repozytoria Lineage 19.1 względem upstream, niczego nie zmienia.
- `python3 monthly_update.py apply`:
  1. kopia wszystkich lokalnych zmian (`git diff --binary`, pliki nieśledzone) do `android-19-port/monthly/<data>/`;
  2. przełączenie tylko zmienionych repozytoriów (`git checkout --detach`, które przy konflikcie z naszymi zmianami odmawia i niczego nie rusza);
  3. kontrola, że nasze zmiany przetrwały;
  4. build `bacon`.

  Potem paczka TWRP i audyt jak dla v8. Bez stash, reset, commit i push; jądro, drzewo urządzenia i vendor (nie są repozytoriami git) nietknięte.
- Serwer aktualizacji (Updater) wymaga decyzji, gdzie hostować paczki; generator listy: `device/msft/talkman/updater/make_updater_json.py`.
