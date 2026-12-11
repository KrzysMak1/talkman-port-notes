#!/usr/bin/env bash
set -euo pipefail

Q=$(cd "$(dirname "$0")/.." && pwd)
cd "$Q/../.."
mkdir -p "$Q/build"
export TMPDIR="$Q/build" PYTHONDONTWRITEBYTECODE=1
tmp=$(mktemp -d "$TMPDIR/quality.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
reject() {
    if "$@"; then
        printf 'FAIL: nieoczekiwane powodzenie %s\n' "$*" >&2
        return 1
    fi
}
base=android-19/device/msft/talkman/camera

cc -std=c11 -O2 -Wall -Wextra -Werror -I"$Q/src/$base/windows_color" \
    -I"$Q/src/$base/QCamera2/HAL3" "$Q/tests/calibration_file.c" -o "$tmp/calibration_file"
"$tmp/calibration_file" "$tmp"
for id in 0AEACA05 0AEACA01 0A214000 0A214001; do
    python3 -B "$Q/tools/dcc_readback.py" --identity "$id" > "$tmp/$id.txt"
    test -s "$tmp/$id.txt"
done
cmp "$Q/evidence/dcc-eaca05.txt" "$tmp/0AEACA05.txt"
cmp "$Q/evidence/dcc-214000.txt" "$tmp/0A214000.txt"
reject python3 -B "$Q/tools/dcc_readback.py" --identity 0AEACAFF
reject python3 -B "$Q/tools/dcc_readback.py" --identity '../escape'
cp local-resources/extracted/windows-camera-dsp/dcc/0AEACA05.dcc "$tmp/0AEACA01.dcc"
reject python3 -B "$Q/tools/dcc_readback.py" --dcc-dir "$tmp" --identity 0AEACA01
cp local-resources/extracted/windows-camera-dsp/dcc/0AEACA05.dcc "$tmp/0AEACA05.dcc"
truncate -s 64 "$tmp/0AEACA05.dcc"
reject python3 -B "$Q/tools/dcc_readback.py" --dcc-dir "$tmp" --identity 0AEACA05
echo 'PASS DCC: dwa modele, dwie rewizje, brak, inna nazwa nagłówka i ucięty plik'

cat camera-feature-restore/rear-nvm-readonly/page-*.bin > "$tmp/rear-otp.bin"
front_otp=camera-lsc-20261105/private/front-owner-nvm.bin
dccs=local-resources/extracted/windows-camera-dsp/dcc
python3 -B "$Q/tools/nvm_readback.py" --identity 0AEACA05 --otp "$tmp/rear-otp.bin" \
    --installed-nvm camera-resume-20261104/nvm/original-parsed-nvm.bin \
    --installed-dcc "$dccs/0AEACA05.dcc"
python3 -B "$Q/tools/nvm_readback.py" --identity 0A214000 --otp "$front_otp" \
    --installed-nvm camera-lsc-20261105/private/front-owner-parsed-nvm.bin
reject python3 -B "$Q/tools/nvm_readback.py" --identity 0A214001 --otp "$front_otp"
reject python3 -B "$Q/tools/nvm_readback.py" --identity 0A214000 --otp "$front_otp" \
    --installed-dcc "$dccs/0A214001.dcc"
reject python3 -B "$Q/tools/nvm_readback.py" --identity 0A214000 --otp "$front_otp" \
    --installed-nvm camera-resume-20261104/nvm/original-parsed-nvm.bin
printf '\\x00' | dd of="$tmp/rear-otp.bin" bs=1 seek=32 conv=notrunc status=none
reject python3 -B "$Q/tools/nvm_readback.py" --identity 0AEACA05 --otp "$tmp/rear-otp.bin"
echo 'PASS OTP: oba stockowe parsery, zgodność bajtów, inna rewizja, podmiana i uszkodzenie'

python3 -B "$Q/tests/gates.py" "$tmp"
python3 -B "$Q/tests/compile.py" "$tmp"
python3 -B "$Q/tools/patch_matrix.py" > "$Q/evidence/patch-matrix.txt"
reject rg -n '^FAIL[[:space:]]+BAZA' "$Q/evidence/patch-matrix.txt"
python3 -B "$Q/tools/properties.py"
echo 'PASS sprawdzenie baz łatek i generacja katalogu'
