# Tylko lokalnie (nie publikować)

`evidence/` zawiera dezasemblację kodu Microsoft/Qualcomm (`qccamflash8992.sys`, SHA-256 `33d5fd3c…a379`) — tylko do odtworzenia wyników na maszynie właściciela
(`scripts/gen-evidence.sh`, korzysta z `E6b-flash-calib/inputs/`). `test/build/`, `build/` i `logs/` są artefaktami lokalnymi.
Dane zrzucone z telefonu (64 B NVM Hill) to dane egzemplarza właściciela: nie publikować ani nie commitować.
Do repozytoriów publicznych mogą trafić: `patches/`, `scripts/` (poza `gen-evidence.sh`), `test/*.c|sh|stubs`, `run-checks.sh` (sprawdzenie zgodności z Windows wymaga lokalnego `evidence/`), `RAPORT.md`, `PROCEDURA-NVM.md`.
