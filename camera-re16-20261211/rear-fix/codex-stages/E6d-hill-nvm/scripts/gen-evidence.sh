#!/bin/bash
# Regenerates evidence/dis-nvm-windows.txt (LOCAL ONLY, derived from Microsoft/Qualcomm code) with E6b's disassembler.
set -euo pipefail
E6B=$WORK/camera-re16-20261211/rear-fix/codex-stages/E6b-flash-calib
D=$(cd "$(dirname "$0")/.." && pwd)
cd "$E6B"; source scripts/env.sh
{
for r in "0x408878 0x4089f0" "0x409f44 0x409fb8" "0x4059c8 0x405a88" "0x405888 0x405930" "0x405958 0x4059bc" "0x409904 0x4099e0" "0x4082ac 0x408424"; do
  set -- $r
  echo "### disassembly $1..$2 (qccamflash8992.sys, Thumb-2)"
  python3 scripts/disarm.py "$1" "$2" inputs/qccamflash8992.sys
done
} > "$D/evidence/dis-nvm-windows.txt"
sha256sum inputs/qccamflash8992.sys
