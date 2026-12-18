#!/bin/bash
# Talkman E7 (LUKA 29) installer step: read the Hill flash NVM from the phone and install the B table.
# For the future ROM installation instructions (other owners).  PC side; needs adb, python3, a ROM built with
# TALKMAN_HILL_FLASH (kernel with hill_nvm_dump / hill_win_table).
#
#   install-hill-table.sh [--serial S] [--out-dir DIR] [--model FILE] [--model-dir DIR] [--emulator-dir DIR]
#                         [--allow-default-table] [--apply] [--dry-run]
#
# Steps: (1) hill_stage=0, flash profile off; (2) hill_nvm_dump (writes ONLY regs 08/0a/0b/0d, the Windows
# sequence; ~0.1 s; no light); (3) nibble check as Windows (byte[1]&0xF == 4, else Windows uses its built-in
# default NVM -> default table); (4) table = hill_btable.py gen from the spectral MODEL of that NVM;
# (5) push to /data/vendor/camera/hill_btable.txt; (6) with --apply: props hillflash=1 + hillapply=1.
#
# MODEL (spectral model of the NVM) comes from, in this order:  --model FILE | --model-dir/model-<sha16 of NVM>.json |
# --emulator-dir (E6c emulator + YOUR OWN qccamflash8992.sys from your Windows image: runs the ORIGINAL Microsoft
# algorithm, 2.5 min; build_model.py) | for a bad nibble the default model.  Everything derived from the Microsoft
# driver (model, tables) is LOCAL-ONLY: do not publish it; the generated table is made for ONE unit (its NVM).
# Without any model the script stops, unless --allow-default-table: then the table made for the Windows default NVM is
# used (colour mixing may be off; currents are still limited by cap/battery/cooldown) and hill_win_require_nvm=0 is set.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
SER=""; OUT="$PWD/hill-install"; MODEL=""; MDIR=""; EMU=""; ALLOWDEF=0; APPLY=0; DRY=0
while [ $# -gt 0 ]; do case "$1" in
  --serial) SER="-s $2"; shift 2;; --out-dir) OUT=$2; shift 2;; --model) MODEL=$2; shift 2;; --model-dir) MDIR=$2; shift 2;;
  --emulator-dir) EMU=$2; shift 2;; --allow-default-table) ALLOWDEF=1; shift;; --apply) APPLY=1; shift;; --dry-run) DRY=1; shift;;
  -h|--help) sed -n 2,22p "$0"; exit 0;; *) echo "unknown option $1"; exit 2;; esac; done
A() { adb $SER "$@"; }
M=/sys/module/msm_flash/parameters
mkdir -p "$OUT"; chmod 700 "$OUT"
echo "== 1. phone: kernel check, stage 0"
A wait-for-device; A root >/dev/null 2>&1 || true; A wait-for-device
A shell "[ -e $M/hill_win_table ] && [ -e $M/hill_nvm_dump ]" || { echo "ERROR: kernel without Hill E7 parameters (hill_nvm_dump/hill_win_table)"; exit 1; }
A shell "stop cameraserver 2>/dev/null; stop qcamerasvr 2>/dev/null; echo 0 > $M/hill_win_mode; echo 0 > $M/hill_stage"
echo "== 2. NVM read (no light expected; STOP if the lamp lights)"
A shell "echo 1 > $M/hill_nvm_dump" || { echo "ERROR: hill_nvm_dump failed (dmesg | grep TALKMAN_HILL_NVM)"; exit 1; }
LINE=$(A shell "cat $M/hill_nvm" | tr -d '\r')
echo "$LINE" | cut -c1-60
case "$LINE" in *"rc=0 pages=0xf"*) ;; *) echo "ERROR: NVM read incomplete: $LINE"; exit 1;; esac
HEX=${LINE##*data=}; [ ${#HEX} -eq 128 ] || { echo "ERROR: bad NVM length"; exit 1; }
printf '%s' "$HEX" | xxd -r -p > "$OUT/hill-nvm.bin"; chmod 600 "$OUT/hill-nvm.bin"
KEY=$(sha256sum "$OUT/hill-nvm.bin" | cut -c1-16); NIB=ok; case "$LINE" in *nibble=ok*) ;; *) NIB=BAD;; esac
echo "NVM sha256[:16]=$KEY nibble=$NIB (kept private in $OUT/hill-nvm.bin: data of THIS unit, do not publish)"
echo "== 3. spectral model"
if [ -z "$MODEL" ]; then
  if [ "$NIB" = BAD ]; then
    MODEL="${MDIR:+$MDIR/}model-default.json"
  elif [ -n "$MDIR" ] && [ -r "$MDIR/model-$KEY.json" ]; then MODEL="$MDIR/model-$KEY.json"
  elif [ -n "$EMU" ]; then
    # shellcheck disable=SC1091
    ( . "$EMU/scripts/env.sh"; python3 "$HERE/build_model.py" --nvm "$OUT/hill-nvm.bin" --out "$OUT/model-$KEY.json" )
    MODEL="$OUT/model-$KEY.json"
  elif [ "$ALLOWDEF" = 1 ] && [ -n "$MDIR" ] && [ -r "$MDIR/model-default.json" ]; then
    echo "WARNING: default-NVM model for a unit with a valid NVM (colour mix may be off); hill_win_require_nvm=0 will be set"
    MODEL="$MDIR/model-default.json"
  else
    echo "ERROR: no spectral model for NVM $KEY (use --model, --model-dir, --emulator-dir or --allow-default-table)"; exit 1
  fi
fi
[ -r "$MODEL" ] || { echo "ERROR: model $MODEL not readable"; exit 1; }
echo "model: $MODEL"
echo "== 4. table"
python3 "$HERE/hill_btable.py" gen --model "$MODEL" --out "$OUT/hill_btable.txt" --report "$OUT/hill_btable.report.json"
python3 "$HERE/hill_btable.py" check "$OUT/hill_btable.txt"
[ "$DRY" = 1 ] && { echo "dry run: nothing pushed"; exit 0; }
echo "== 5. push and load"
A push "$OUT/hill_btable.txt" /data/vendor/camera/hill_btable.txt >/dev/null
A shell "chmod 600 /data/vendor/camera/hill_btable.txt; restorecon /data/vendor/camera/hill_btable.txt 2>/dev/null; cat /data/vendor/camera/hill_btable.txt > $M/hill_win_table" \
  || { echo "ERROR: the kernel rejected the table (dmesg | grep TALKMAN_HILL_WIN)"; exit 1; }
[ "$ALLOWDEF" = 1 ] && [ "$NIB" = ok ] && A shell "setprop persist.vendor.camera.talkman.re16.flashreqnvm 0"
A shell "cat $M/hill_win_status"
if [ "$APPLY" = 1 ]; then
  A shell "setprop persist.vendor.camera.talkman.re16.hillflash 1; setprop persist.vendor.camera.talkman.re16.hillapply 1"
  echo "props set (hillflash=1; torch tile at level 1; flash profile still OFF: flashmode=0, stage 1)"
fi
A shell "start cameraserver 2>/dev/null; start qcamerasvr 2>/dev/null" || true
echo "done. Next: PROCEDURA-TESTU.md (owner + main session)."
