# Tylko lokalnie (nie publikowac)

`inputs/` (qccamflash8992.sys, qccamcore8992.sys, ACPI z MainOS/PLAT), `ghidra/` (projekty, dekompilacje `*.c`) i `cache/` (migawki pamieci emulacji z LUT algorytmu B,
widma LED z NVM) zawieraja material pochodny od kodu Microsoft/Qualcomm. Sluza wylacznie do odtworzenia wynikow na maszynie wlasciciela.
Do repozytoriow publicznych moga trafic tylko: `calib/*.json|md` (wartosci i fakty; uwaga: `hill-b-default.*` zawiera wartosci policzone z kodu MS - decyzja wlasciciela),
`scripts/` (wlasny kod: emulatory, siatka, wzory), `RAPORT.md`, `run-checks.sh`.
Odtworzenie: `. scripts/env.sh; python3 scripts/hill_b.py build` (2,5 min), `python3 scripts/b_grid.py`, `python3 scripts/auto_flash.py`, `python3 scripts/flash_ae.py`, `bash run-checks.sh`.
