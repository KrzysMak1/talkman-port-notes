# Tylko lokalnie (nie publikować)

Katalogi `inputs/` (kopie plików Microsoft z MainOS i partycji PLAT), `ghidra/` (projekt, dekompilacje) i `evidence/` (dezasemblacja)
zawierają materiał pochodny od kodu Microsoft/Qualcomm. Służą wyłącznie do odtworzenia wyników na maszynie właściciela.
Do repozytoriów publicznych trafiają tylko: `calib/*.json|md` (wartości i fakty), `patches/`, `scripts/` (własny kod: emulator, siatka, tabele),
`RAPORT.md`, `run-checks.sh`. Odtworzenie: `scripts/env.sh`, potem `python3 scripts/run_grid.py`, `scripts/run_thermal.py`, `scripts/build_tables.py`.
