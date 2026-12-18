# Tylko lokalnie (nie publikować) - E7

Dwa rodzaje materiału: (A) pochodna od kodu Microsoft/Qualcomm, (B) dane egzemplarza właściciela.

## A. Pochodne od Microsoft (qccamflash8992.sys)
| Plik | Co zawiera | Dlaczego pochodna |
|---|---|---|
| `calib/model-owner.json`, `calib/model-default.json` | spektralny MODEL lampy: krzywe CIE/czułości sensora (B+8, B+0xc), widma LED na poziom prądu (B+0x68..0x70), skala strumienia | tablice wyjściowe oryginalnego algorytmu B (0x42ba28/0x42c034) uruchomionego w emulacji; `model-default` = domyślny NVM sterownika (0x408dec) |
| `calib/btable-owner.txt`, `calib/btable-default.txt` (+ `.report.json`), `deploy/new/data/…/hill_btable.txt` | tablica prądów 3 LED (algorytm B) | liczone z modelu; `btable-owner` dodatkowo = dane egzemplarza (B) |
| `E6c-flash-emu/inputs/`, `ghidra/`, `cache/` (poprzednie etapy) | sterownik, dekompilacje, migawki emulacji | wejście do `tools/build_model.py` |
| `tests/budget-vectors.txt` | 690 wektorów (historia próbek, żądane liczniki → liczniki po budżecie) z emulacji oryginalnego 0x40967c | wartości wynikowe (nie kod); decyzja właściciela, czy publikować (liczby + wzór opisany w `hill_win_core.h`) |

Co jest **własnym kodem** (może trafić do repozytoriów, GPL-2.0 / Apache-2.0 jak nagłówki plików): `hill_win_core.h`, `hill_win.c`, `hill_win.h`, hooki w `msm_flash_hill.c`/`hill_nvm.c`/ISP, `talkman-hill-setup.sh`, `talkman-hill-flash.rc`, `talkman_flash_logic.h`, HAL (`QCamera2HWI*`, `QCameraTorch*`), `tools/hill_btable.py` (port pętli 0x42c034 i solvera 0x42dcfc napisany od zera; po weryfikacji z oryginałem), `tools/build_model.py` (uruchamia emulator E6c - potrzebuje sterownika użytkownika), `tools/install-hill-table.sh`, testy, `run-checks.sh`. Wartości w kodzie: rejestry 02..08, limity 0x18/0x30, kody czasu, progi budżetu baterii (4400/4600/5000/250 mA), wiadro 420/14000/800/1600 ms - fakty zmierzone z emulacji/dekompilacji (nie podlegają prawu autorskiemu, ale oznaczone "Windows" w komentarzach).

**Instalator u innych użytkowników:** nie dostarcza kodu Microsoft. Model spektralny dla NVM użytkownika powstaje (a) na jego PC z jego własnego `qccamflash8992.sys` (z obrazu Windows, który i tak ma, `build_model.py` + emulator E6c; 2,5 min) albo (b) z pliku modelu przekazanego mu przez kogoś, kto ma sterownik (`--model`). Bez modelu: tylko `--allow-default-table` (tablica dla domyślnego NVM Windows, kolory mogą się różnić; prądy dalej ograniczone). Pełny port NVM -> widma bez emulacji NIE jest zrobiony (to ~30 KB kodu 0x40e9d4…0x428514 + dane DFC `06002000.dfc`).

## B. Dane egzemplarza właściciela (RM-1104)
`E6d-hill-nvm/nvm-dumps/hill-nvm-{1,2}.bin` (64 B NVM lampy), `calib/*owner*`, `calib/btable-owner.txt`, `deploy/new/data/vendor/camera/hill_btable.txt` (tablica związana z CRC32 NVM `<UNIT-DATA>`), `deploy/phone-backup/` (kopia partycji boot i plików z telefonu), `hill-install/` (wynik instalatora: `hill-nvm.bin`, tabela). Zawartość NVM nie występuje w żadnym śledzonym pliku źródłowym (sprawdza to `run-checks.sh`).

`.gitignore` w tym katalogu wyklucza: `calib/model-*.json`, `calib/btable-*`, `deploy/new/data/`, `deploy/phone-backup/`, `build/`.
