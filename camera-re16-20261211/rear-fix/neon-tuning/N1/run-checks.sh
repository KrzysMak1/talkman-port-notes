#!/usr/bin/env bash
set -euo pipefail
s=$(cd "$(dirname "$0")" && pwd)
WORK=$(cd "$s/../../../.." && pwd)
cd "$WORK"
cam=android-19/device/msft/talkman/camera
r=camera-re16-20261211/rear-fix
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export PYTHONPATH="$WORK/camera-re16-20261211/.pylib"
export PYTHONDONTWRITEBYTECODE=1

echo "=== N1 PART A: WINDOWS UNICORN + HOST C (9 PROFILES) + ARM32 ELF EXECUTION ==="
python3 -B "$s/tests/test_n1_chromatix.py"

echo "=== N1 PART A: VFE44 IOCTL GUARD (ABFOFF + CHROMAOFF + VIBRANCE NON-COLLISION) ==="
gcc -O2 -std=gnu11 -no-pie -Wall -Wextra -Werror -Wno-unused-function -Wno-misleading-indentation \
    -I"$r/af/tests/stubs" -I"$cam/windows_gamma" \
    "$s/tests/test_n1_ioctl.c" \
    "$r/codex-stages/F1-scena1217/tests/host-readv.c" \
    -o "$tmp/test_n1_ioctl" -lpthread
"$tmp/test_n1_ioctl"

echo "=== N1 PART A: LTM HOOK OVERRIDE (re16.ltmwin=1) ==="
gcc -O2 -std=gnu11 -no-pie -Wall -Wextra -Werror -Wno-unused-function \
    -I"$r/af/tests/stubs" -I"$cam/windows_gamma" \
    "$s/tests/test_n1_ltmhook.c" \
    -o "$tmp/test_n1_ltmhook" -lpthread -ldl -lm
"$tmp/test_n1_ltmhook"

echo "=== N1 PART B: CPP N1 TABLE GENERATOR --check (UNICORN PATH A + CLARK CPP) ==="
python3 -B "$s/tests/gen_cpp_n1_data.py" --check

echo "=== N1 PART B: BPC44+BCC44 DYN (9 ISP + BRIDGE) + CPP DYN/TNR (16 CPP ELFs) + PENDING PATCHES ==="
python3 -B "$s/tests/test_n1_partb.py"

if [[ -f "$s/modules.sha256" ]]; then
    echo "=== N1: BUILT MODULES SHA-256 CHECK (26 MODULES) ==="
    # Two N1 profiles were superseded. Pin them to the shipping W1/W3 manifests.
    {
        grep -vE '  vendor/lib/(libtalkman_windows_gamma|libchromatix_mot_imx230_cpp_snapshot)\.so$' "$s/modules.sha256"
        grep '  vendor/lib/libtalkman_windows_gamma.so$' "$r/codex-stages/W1-paczka-wdrozenia/deploy/new.sha256"
        grep '  vendor/lib/libchromatix_mot_imx230_cpp_snapshot.so$' "$r/codex-stages/W3-tnrwin/deploy/new.sha256"
    } > "$tmp/current.sha256"
    test "$(wc -l < "$tmp/current.sha256")" -eq 26
    (cd android-19/out/target/product/talkman && sha256sum -c "$tmp/current.sha256")
fi

echo "ALL N1 (PART A + PART B) CHECKS PASSED"
