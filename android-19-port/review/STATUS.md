# Status poprawek po recenzji Codex z 25.11.2026 (`codex-review-20261125.md`)

| # | Obszar | Stan |
| --- | --- | --- |
| 1, 5, 8, 9, 10, 11 | aparat, natywny HAL1 | **poprawione** (Codex): HAL1 tylko przez jawne `connectLegacy(0x100)`; aliasy HAL1 w osobnym, zablokowanym rejestrze, a wywołania HIDL poza blokadą; klient po rozłączeniu odrzuca wywołania; zwolnienie podglądu i cookie przy zamknięciu; AppOp aż do końca zdjęcia; alias nie ogłasza dostępności przed HAL3. `hal1/hal1.patch` odświeżony |
| 6, 12 | zapora bez eBPF | **poprawione** (Codex): cała polityka w jednym `iptables-restore` na rodzinę adresów; przy błędzie przywrócenie ostatniej potwierdzonej i ponowienie; to samo dla filtra VPN; `dumpsys netd` pokazuje generacje. Ograniczenie: IPv4 i IPv6 są zatwierdzane osobno. `no-ebpf/firewall.patch` odświeżony |
| 2 | wgranie: dowiązania `by-name` | **poprawione** (`flash_12l.py`): przed wgraniem `readlink -f` boot/vendor/system musi dać `mmcblk0p37/52/53` |
| 3 | wgranie: uszkodzona kopia | **poprawione:** `flash_12l.py` przed wgraniem sprawdza wszystkie obrazy wycofania (`rollback_12l.verify_files`: pełna dekompresja, rozmiar partycji, SHA-256) |
| 4 | updater nie sprawdza zapisu boot | **obejście:** skrypt aktualizacji AOSP zostaje bez zmian (sprawdzona ścieżka). `flash_12l.py` nie ogłasza już sukcesu, tylko „NOT VERIFIED YET”; o wyniku decyduje odczyt i `verify_12l.py` (porównuje boot.img) |
| 7 | kopia zamontowanego `/cache` | **poprawione:** każda kopiowana partycja musi być odmontowana; cache i persist skrypt odmontowuje sam |
| 13 | sukces z wcześniejszej komendy | **poprawione:** sprawdzane potwierdzenie ustawień TWRP, kod wyjścia `twrp install` i tylko nowa część `recovery.log` z nazwą tej paczki, zweryfikowanym podpisem i „script succeeded” |
| 14 | zawieszony transfer | **poprawione:** strażnik (brak postępu przez 120 s kończy transfer) w kopii i wycofaniu; wyjście adb wycofania idzie do pliku |
| 15 | powtórka nadpisuje kopię; krótkie odczyty | **poprawione:** zajęty folder jest odrzucany przed zapisem manifestu; `verify_12l` wymaga pełnego manifestu odczytu i pełnych rozmiarów fizycznych partycji |
| 16 | globalny `sync` | **poprawione:** `fsync` tylko plików w `/cache` (`dd conv=notrunc,fsync`); `timeout_period 3900` w usłudze init |
| 17 | wyłącznik i miejsce w `/cache` | **poprawione:** właściwość sprawdzana w każdym przebiegu; przy < 16 MiB wolnego w `/cache` zapis się kończy; logcat restartowany do 3 razy |

Testy na sucho: kompilacja skryptów, test `--check` z uszkodzoną kopią, odrzucenie zajętego folderu (manifest bez zmian), odrzucenie obcego manifestu przez `verify` oraz `sh -n` dla czarnej skrzynki.
