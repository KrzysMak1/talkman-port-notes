#!/bin/bash
# E6b-flash-calib: kontrole offline (bez telefonu). LC_ALL=C.UTF-8 bash run-checks.sh
set -u
export LC_ALL=C.UTF-8
HERE=$(cd "$(dirname "$0")" && pwd)
W=$WORK
export PYTHONPATH=$W/windows-rear-camera-20261030/pythonlib:$W/local-resources/pythonlib:$W/camera-re16-20261211/.pylib PYTHONDONTWRITEBYTECODE=1
K=$W/android-19/kernel/mmo/msm8994/arch/arm64/boot/dts/mmo/compat
E6=$HERE/../E6-hill-flash
pass=0; fail=0; T=$(mktemp -d)
chk() { if eval "$2" >"$T/out" 2>&1; then echo "PASS $1"; pass=$((pass+1)); else echo "FAIL $1"; sed 's/^/    /' "$T/out" | head -5; fail=$((fail+1)); fi; }
cd "$HERE"
chk "sterownik qccamflash8992.sys = MainOS (SHA-256)" "[ \$(sha256sum inputs/qccamflash8992.sys | cut -d' ' -f1) = 33d5fd3cb455b2c8392904f0dfc4da3c5486eda144ba9e7540157b085272a379 ]"
chk "emulacja: torch/off/blysk/limity/budzet/flaga bledu" "python3 - <<'PY'
import sys; sys.path.insert(0,'scripts')
import run_grid
from hill_emu import *
def w(e): return {r:v for r,v in e.writes}
e=run_grid.fresh(); e.writes.clear(); e.call(F['hill_torch'],(100,)); assert e.writes==[(2,0xc0),(3,0xc0),(4,0xc0),(5,0x19),(6,0),(7,0),(8,6)], e.writes
e=run_grid.fresh(); e.writes.clear(); e.call(F['hill_torch'],(0,)); assert e.writes==[(8,3)], e.writes
def fl(b,phase=4,power=100,t=40000,fault=0):
    e=run_grid.fresh(b,fault=fault); e.w8(D['cached'],1)
    for k,c in zip(('cur_a','cur_b','cur_c'),b): e.w8(D[k],c//50)
    r=run_grid.setflash(e,2,phase,power,t)
    return {int(a,16):int(v,16) for a,v in r['writes']}
x=fl((800,800,800),phase=4); assert x=={2:0x10,3:0x10,4:0x10,5:0xd9,6:0x06,7:0x0b,8:0xe7}, x
x=fl((800,800,800),phase=2); assert x[6]==0x5e, x
assert fl((1250,0,0))=={} and fl((850,850,850))=={}
assert fl((800,800,800),power=0)=={8:3}
x=fl((800,800,800),fault=1); assert x[2]==0 and x[8]==0x07, x
print('ok')
PY"
chk "hill-windows.json / .md / siatka istnieja i sa spojne" "python3 -c \"import json;j=json.load(open('calib/hill-windows.json'));g=json.load(open('calib/hill-grid.json'));assert j['limits']['suma']['mA']==2400 and len(g['setflash'])==1176 and j['torch']['tabela'][1]['zapisy']['02']=='c0'\" && [ -s calib/hill-windows.md ]"
chk "lata 01 nalozy sie na kopie z orig/" "mkdir -p $T/p/kernel/mmo/msm8994/arch/arm64/boot/dts/mmo/compat && cp orig/compat/make-talkman-hill-dtb.py $T/p/kernel/mmo/msm8994/arch/arm64/boot/dts/mmo/compat/ && (cd $T/p && patch -p1 --dry-run <$HERE/patches/01-hill-dtb-windows-profiles.patch)"
chk "profil domyslny daje DTB bajt w bajt jak E6" "python3 build/compat/make-talkman-hill-dtb.py dtc $K/talkman-camera-duke.dtb $T/d.dtb && cmp $T/d.dtb $E6/talkman-camera-hill.dtb"
chk "profile Windows wymagaja ACK" "! TALKMAN_HILL_PROFILE=windows-torch python3 build/compat/make-talkman-hill-dtb.py dtc $K/talkman-camera-duke.dtb $T/x.dtb && ! TALKMAN_HILL_PROFILE=windows-flash python3 build/compat/make-talkman-hill-dtb.py dtc $K/talkman-camera-duke.dtb $T/x.dtb"
chk "windows-flash odrzuca licznik >24, suma >48, ms poza 5..127" "! TALKMAN_HILL_PROFILE=windows-flash TALKMAN_HILL_WINDOWS_ACK=1 TALKMAN_HILL_FLASH_COUNT=25 python3 build/compat/make-talkman-hill-dtb.py dtc $K/talkman-camera-duke.dtb $T/x.dtb && ! TALKMAN_HILL_PROFILE=windows-flash TALKMAN_HILL_WINDOWS_ACK=1 TALKMAN_HILL_FLASH_COUNT=17 python3 build/compat/make-talkman-hill-dtb.py dtc $K/talkman-camera-duke.dtb $T/x.dtb && ! TALKMAN_HILL_PROFILE=windows-flash TALKMAN_HILL_WINDOWS_ACK=1 TALKMAN_HILL_FLASH_MS=4 python3 build/compat/make-talkman-hill-dtb.py dtc $K/talkman-camera-duke.dtb $T/x.dtb"
chk "windows-torch i windows-flash daja oczekiwane tabele" "TALKMAN_HILL_PROFILE=windows-torch TALKMAN_HILL_WINDOWS_ACK=1 python3 build/compat/make-talkman-hill-dtb.py dtc $K/talkman-camera-duke.dtb $T/t.dtb && dtc -q -I dtb -O dts $T/t.dtb | grep -q 'flash-low-setting = <0x200c0 0x300c0 0x400c0 0x50019 0x60000 0x70000 0x80006>' && TALKMAN_HILL_PROFILE=windows-flash TALKMAN_HILL_WINDOWS_ACK=1 TALKMAN_HILL_FLASH_COUNT=16 TALKMAN_HILL_FLASH_MS=40 python3 build/compat/make-talkman-hill-dtb.py dtc $K/talkman-camera-duke.dtb $T/f.dtb && dtc -q -I dtb -O dts $T/f.dtb | grep -q 'flash-high-setting = <0x20010 0x30010 0x40010 0x500d9 0x60006 0x7000a 0x800e7>'"
chk "E6 nietkniete (SHA256SUMS)" "cd $E6 && sha256sum -c SHA256SUMS"
rm -rf "$T"
echo "RAZEM: PASS=$pass FAIL=$fail"
[ $fail -eq 0 ]
