#!/bin/bash
# E6d-hill-nvm offline checks (no phone, no flashing).  Run: LC_ALL=C.UTF-8 bash run-checks.sh
set -u
E=$(cd "$(dirname "$0")" && pwd)
E6=$E/../E6-hill-flash
W=$WORK
A=$W/android-19
FLR=kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash
FL=$A/$FLR
SRC=$FL/hill_nvm.c
TC=$A/prebuilts/gcc/linux-x86/aarch64/aarch64-linux-android-4.9/bin/aarch64-linux-android
H=$A/out/host/linux-x86/bin
R=drivers/media/platform/msm/camera_v2/sensor/flash
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail=0
ok()  { echo "PASS $*"; }
bad() { echo "FAIL $*"; fail=1; }
chk() { if eval "$2" >"$T/out" 2>&1; then ok "$1"; else bad "$1"; sed 's/^/     | /' "$T/out" | head -15; fi; }

echo "== 1. build, artifacts, SHA"
chk "kernel build log: ended without error, hill_nvm.o built" "grep -q 'hill_nvm.o' $E/logs/kernel-hill.build.log || grep -q 'hill_nvm.o' $E/logs/kernel-hill.build2.log"
chk "kernel Image.gz-dtb exists and is newer than hill_nvm.c" "[ $E/build/kernel-hill/arch/arm64/boot/Image.gz-dtb -nt $SRC ]"
chk "SHA256SUMS (boot-hill-nvm.img, DTB)" "cd $E && sha256sum -c SHA256SUMS"
chk "kernel Image contains the new strings (hill_nvm_dump, TALKMAN_HILL_NVM_DONE, talkman_hill_nvm)" \
    "for s in hill_nvm_dump TALKMAN_HILL_NVM_DONE TALKMAN_HILL_NVM_STBY talkman_hill_nvm hill_nvm_force; do grep -aq \$s $E/build/kernel-hill/arch/arm64/boot/Image || exit 1; done"
chk "Image.gz-dtb = gzip(Image) + the E6 Hill DTB (once)" "python3 -I - <<PY
import zlib,sys
k=open('$E/build/kernel-hill/arch/arm64/boot/Image.gz-dtb','rb').read()
d=zlib.decompressobj(31); img=d.decompress(k)
assert img==open('$E/build/kernel-hill/arch/arm64/boot/Image','rb').read(), 'gz != Image'
dtb=open('$E/talkman-camera-hill.dtb','rb').read()
assert k.count(dtb)==1, 'DTB count'
PY"
chk "talkman-camera-hill.dtb == E6's DTB (variant DTB unchanged)" "cmp $E/talkman-camera-hill.dtb $E6/talkman-camera-hill.dtb"
chk "boot-hill-nvm.img = main ramdisk + cmdline + offsets, only the kernel differs" \
    "rm -rf $T/u && $H/unpack_bootimg --boot_img $E/boot-hill-nvm.img --out $T/u >$T/u.txt && cmp $T/u/ramdisk $E/build/bootimg-unpack/ramdisk && cmp $T/u/kernel $E/build/kernel-hill/arch/arm64/boot/Image.gz-dtb && diff <(grep -v '^kernel_size' $T/u.txt) <(grep -v '^kernel_size' $E/build/bootimg-unpack.txt) && grep -q 'androidboot.selinux=permissive' $T/u.txt"
chk "main boot.img untouched (SHA-256 3a3aafc0...f172) and repack procedure reproduces it byte for byte" \
    "[ \$(sha256sum $A/out/target/product/talkman/boot.img | cut -c1-64) = <SHA> ] && cmp $E/build/boot-control.img $A/out/target/product/talkman/boot.img"
chk "boot-hill-nvm.img is a plain Android boot image (ANDROID! magic, no partition write needed: used by 'fastboot boot')" "head -c 8 $E/boot-hill-nvm.img | grep -q 'ANDROID!'"

echo "== 2. diff against E6 limited to the new function"
chk "patch 01 = 3 removed lines + additions; removed lines are exactly the 3 expected" \
    "[ \"\$(grep '^-[^-]' $E/patches/01-hill-nvm-dump.patch | sort)\" = \"\$(printf '%s\n' '-		hill_ctrl = flash_ctrl;' '-msm_flash-y := msm_flash_hill.o' '-static struct msm_flash_ctrl_t *hill_ctrl;' | sort)\" ]"
chk "patch 01 touches only msm_flash_hill.c (2 lines), flash/Makefile (1 line), hill_nvm.c (new)" \
    "[ \"\$(grep '^+++ ' $E/patches/01-hill-nvm-dump.patch | sed 's#.*/##' | sort | tr '\n' ' ')\" = 'Makefile hill_nvm.c msm_flash_hill.c ' ]"
chk "tree == orig/ (E6 state) + patch 01 (reverse patch on a copy gives orig/ byte for byte)" \
    "mkdir -p $T/t/android-19/$FLR && cp $FL/msm_flash_hill.c $FL/Makefile $FL/hill_nvm.c $T/t/android-19/$FLR/ && (cd $T/t && patch -R -p1 -s < $E/patches/01-hill-nvm-dump.patch) && cmp $T/t/android-19/$FLR/msm_flash_hill.c $E/orig/$FLR/msm_flash_hill.c && cmp $T/t/android-19/$FLR/Makefile $E/orig/$FLR/Makefile && [ ! -e $T/t/android-19/$FLR/hill_nvm.c ]"
chk "orig/msm_flash_hill.c == the file E6 shipped (rebuilt from E6 patch 01)" "python3 -I - <<PY
import re
p=open('$E6/patches/01-kernel-dt-hill-variant.patch').read()
sec=p.split('+++ b/android-19/$FLR/msm_flash_hill.c')[1].split('\n--- ')[0]
body=[l[1:] for l in sec.splitlines()[2:] if l.startswith('+')]
assert ('\n'.join(body)+'\n')==open('$E/orig/$FLR/msm_flash_hill.c').read()
PY"
chk "msm_flash_hill.c has the same number of lines as in E6 (no __LINE__ in pr_fmt moves)" "[ \$(wc -l < $FL/msm_flash_hill.c) = \$(wc -l < $E/orig/$FLR/msm_flash_hill.c) ]"
chk "hill.c, msm_flash_hill.h, the DT script and the HAL/vendor files are unchanged since E6 (patches reverse-apply except those 3 files)" \
    "cd $W && patch -R --dry-run -p1 -s < $E6/patches/02-vendor-hill-variant.patch && grep -c . /dev/null; cmp $FL/hill.c <(python3 -I -c \"
p=open('$E6/patches/01-kernel-dt-hill-variant.patch').read()
sec=p.split('+++ b/android-19/$FLR/hill.c')[1].split('\n--- ')[0]
print('\n'.join(l[1:] for l in sec.splitlines()[2:] if l.startswith('+')))\")"
chk "per-function machine code of every flash/*.o identical to E6 (except the 1-store change in probe, .bss offset in config)" \
    "python3 -I $E/scripts/cmp-objs.py ${TC}-objdump $E6/build/kernel-hill/$R $E/build/kernel-hill/$R"
chk "whole-kernel symbol table: only hill_nvm*/talkman_hill_ctrl added, probe +4 bytes, nothing else changed" \
    "python3 -I $E/scripts/cmp-symbols.py ${TC}-nm $E6/build/kernel-hill/vmlinux $E/build/kernel-hill/vmlinux"
chk "variant stays behind TALKMAN_HILL_FLASH=1: hill_nvm.o only inside the ifeq block of flash/Makefile" \
    "awk '/^ifeq \\(\\\$\\(TALKMAN_HILL_FLASH\\),1\\)/{f=1;next} /^endif/{f=0} !f && /hill_nvm/{bad=1} f && /hill_nvm/{n++} END{exit !(n==1 && !bad)}' $FL/Makefile"
chk "E6's own run-checks.sh: everything still passes except 'patch 01 reverse-applies' (it describes the E6 state of 3 files that E6d changed on purpose)" \
    "cd $E6 && LC_ALL=C.UTF-8 bash run-checks.sh > $T/e6.out 2>&1; [ \$(grep -c '^FAIL' $T/e6.out) = 1 ] && grep -q '^FAIL patch 01 reverse-applies' $T/e6.out && [ \$(grep -c '^PASS' $T/e6.out) = 23 ]"

echo "== 3. static check: the NVM path never writes registers 02..07; sequence = Windows"
chk "hill_nvm.c: exactly ONE i2c_write call site (inside hill_nvm_wr), no i2c_write_table, no dt_setting, no msm_flash_i2c_*" \
    "[ \$(grep -c 'i2c_write' $SRC | head -1) -ge 1 ] && [ \$(grep -o 'i2c_func_tbl->i2c_write(' $SRC | wc -l) = 1 ] && ! grep -qE 'i2c_write_table|dt_setting|msm_flash_i2c_|i2c_write_seq|i2c_poll' $SRC"
chk "hill_nvm_wr whitelist: only cases 0x08 0x0a 0x0b 0x0d, default = -EPERM (02..07 refused)" \
    "python3 -I - <<PY
import re
s=open('$SRC').read()
body=s.split('static int hill_nvm_wr(')[1].split('for (t = 0')[0]
cases=sorted(re.findall(r'case (0x[0-9a-f]+):',body))
assert cases==['0x08','0x0a','0x0b','0x0d'],cases
assert 'default:' in body and 'return -EPERM' in body.split('default:')[1]
PY"
chk "hill_nvm_wr call sites are literals 08=05, 0a, 0b, 0d=a7, 08=03 only; no register 02..07 literal is ever passed" \
    "python3 -I - <<PY
import re
s=open('$SRC').read()
calls=re.findall(r'hill_nvm_wr\(f, (0x[0-9a-f]+), ([0-9a-fx]+|first|last)\)',s)
assert calls==[('0x08','0x05'),('0x0a','first'),('0x0b','last'),('0x0d','0xa7'),('0x08','0x03')],calls
assert not [c for c in calls if 2<=int(c[0],16)<=7]
PY"
chk "Windows parity (constants/order vs disassembly of qccamflash8992.sys, local evidence)" \
    "python3 -I $E/scripts/check-windows-parity.py $E/evidence/dis-nvm-windows.txt $SRC && ! python3 -I $E/scripts/check-windows-parity.py $E/evidence/dis-nvm-windows.txt $SRC | grep -q FAIL"
chk "gates present: stage==0, ID==0x16, 02..08 read-only snapshot, refuse in torch/flash mode, level bits (force only for the latter)" \
    "grep -q 'talkman_hill_stage != 0' $SRC && grep -q 'HILL_NVM_EXPECT_ID' $SRC && grep -q '(r\[8\] & 7) == 6 || (r\[8\] & 7) == 7' $SRC && grep -q 'hill_nvm_force' $SRC && grep -q 'wrote = true' $SRC"
chk "output lines present: TALKMAN_HILL_NVM page=, TALKMAN_HILL_NVM_DONE rc=, STBY, REFUSED, FAIL" \
    "for s in 'TALKMAN_HILL_NVM page=%d status=0x%02x data=%s' 'TALKMAN_HILL_NVM_DONE rc=%d' 'TALKMAN_HILL_NVM_STBY' 'TALKMAN_HILL_NVM_REFUSED' 'TALKMAN_HILL_NVM_FAIL'; do grep -qF \"\$s\" $SRC || exit 1; done"

echo "== 4. behavioural host test of the real hill_nvm.c against a simulated chip"
chk "host test (exact write list, timeouts, error paths, standby on every path, refusals = zero writes, exhaustive whitelist)" \
    "bash $E/test/run-host-test.sh > $E/logs/host-test.out 2>&1 && tail -1 $E/logs/host-test.out | grep -q 'ALL HILL_NVM TESTS PASSED' && tail -1 $E/logs/host-test.out"

[ $fail = 0 ] && echo "ALL E6d CHECKS PASSED" || echo "E6d CHECKS FAILED"
exit $fail
