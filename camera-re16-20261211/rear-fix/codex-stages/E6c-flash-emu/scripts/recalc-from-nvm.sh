#!/bin/bash
# E6c: przelicza algorytm B (prady 3 LED, CCT, budzet baterii) dla ZRZUTU NVM Hill z telefonu.
# Uzycie: scripts/recalc-from-nvm.sh PLIK [KATALOG_WYJSCIA]
#   PLIK = 64 bajty NVM Hill: plik binarny (64 B) albo tekst hex (spacje, ':' i '0x' dozwolone).
# Czas: ok. 2,5 min (emulacja 0x42c034), potem cache/b-<sha>.snap. Wynik: KATALOG/hill-b-nvm-<sha>.json|md
# NVM odrzucony (komunikat), gdy (bajt[1] & 0xF) != 4 - tak samo jak w sterowniku Windows.
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/env.sh"
[ -n "$1" ] || { sed -n 2,7p "$0"; exit 1; }
exec python3 "$HERE/b_grid.py" --nvm "$1" --out-dir "${2:-$HERE/../calib/nvm-owner}"
