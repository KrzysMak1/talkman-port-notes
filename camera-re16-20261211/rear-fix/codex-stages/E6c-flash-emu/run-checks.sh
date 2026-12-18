#!/bin/bash
# E6c-flash-emu: kontrole odtwarzalnosci offline. LC_ALL=C.UTF-8 bash run-checks.sh   (RUN_SLOW=1: dodatkowo pelna przebudowa B z NVM jako plik, ~3 min)
set -u
export LC_ALL=C.UTF-8
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/scripts/env.sh"
E6=$HERE/../E6-hill-flash
pass=0; fail=0; T=$(mktemp -d)
chk() { if eval "$2" >"$T/out" 2>&1; then echo "PASS $1"; pass=$((pass+1)); else echo "FAIL $1"; sed 's/^/    /' "$T/out" | head -8; fail=$((fail+1)); fi; }
cd "$HERE"
chk "SHA-256 wejsc: qccamflash8992.sys, qccamcore8992.sys" "[ \$(sha256sum inputs/qccamflash8992.sys | cut -d' ' -f1) = 33d5fd3cb455b2c8392904f0dfc4da3c5486eda144ba9e7540157b085272a379 ] && [ \$(sha256sum inputs/qccamcore8992.sys | cut -d' ' -f1) = 3c36766de08837d39409564773c4f9b1be2fa05796d1e9f1b1863fa25dc7389b ]"
chk "przyczyna E6b: limit 400M instrukcji konczy 0x409dc0 w srodku 0x42c034 (blad zamiast ciszy; B+0x5c puste)" "python3 - <<'PY'
import sys; sys.path.insert(0,'scripts')
from hill_emu import *
e=HillEmu(); e.init_state(); e.w32(D['b_ptr'],0); e.call(F['nvm_default']); b=e.alloc(0x700); e.call(F['nvm_expand'],(b,)); e.w32(D['nvm_exp_ptr'],b)
req=e.alloc(0x40); e.w32(req,6)
try: e.call(0x409dc0,(req,),max_insn=400_000_000); raise SystemExit('powinno przekroczyc limit')
except RuntimeError as x: assert 'limit instrukcji' in str(x) and '0x409dc0' in str(x), x
bp=e.r32(D['b_ptr']); assert e.r32(bp+0x5c)==0 and e.r32(bp+0x60)==0x242d
print('ok: PC w 0x42c034, LUT pusty przy limicie 400M')
PY"
chk "emulacja B (domyslny NVM): LUT niepusty, prady niezerowe" "python3 - <<'PY'
import sys; sys.path.insert(0,'scripts')
from hill_b import *
e=get_b(); N,C,col=read_lut(e); assert N==10542 and C==25
s=solve_py((N,C,col),165,150); assert sum(s['mA'])>0 and s['mA']==[1100,0,400] or sum(s['mA'])>0, s
print('LUT',N,C,'mA',s['mA'])
PY"
chk "solver 0x42dcfc: port Python == oryginal w emulacji (12 celow)" "python3 - <<'PY'
import sys; sys.path.insert(0,'scripts')
from hill_b import *
e=get_b(); lut=read_lut(e)
for rg,bg in [(200,200),(150,300),(300,150),(256,256),(180,230),(0,0),(100,80),(230,200),(130,205),(166,145),(110,190),(215,98)]:
    p=solve_py(lut,rg,bg); m=solve_emu(e,rg,bg); assert p['mA']==m['mA'], (rg,bg,p['mA'],m['mA'])
print('ok')
PY"
chk "port mieszanki (mix) == kolumny LUT (RG,BG,x,y,strumien <1e-3)" "python3 - <<'PY'
import sys,random; sys.path.insert(0,'scripts')
from hill_b import *
e=get_b(); N,C,col=read_lut(e); t=read_tables(e); random.seed(2)
for i in random.sample(range(N),10):
    m=mix(t,[col[c][i] for c in range(3)]); assert abs(m['rg']-col[15][i])<1e-3 and abs(m['bg']-col[16][i])<1e-3 and abs(m['x']-col[18][i])<1e-5 and abs(m['flux']/col[24][i]-1)<1e-5
print('ok')
PY"
chk "sciezka NVM z pliku (0x409f44) daje te same struktury co domyslny NVM" "python3 - <<'PY'
import sys; sys.path.insert(0,'scripts')
from hill_b import *
nv=parse_nvm('cache/nvm-default.hex')
e=HillEmu(); e.init_state(); e.w32(D['b_ptr'],0); e.nvm_bytes=nv; b=e.alloc(0x700); assert e.call(0x409f44,(b,0x648,e.alloc(8)))==1
e2=HillEmu(); e2.init_state(); e2.w32(D['b_ptr'],0); e2.call(F['nvm_default']); b2=e2.alloc(0x700); e2.call(F['nvm_expand'],(b2,))
assert bytes(e.uc.mem_read(b,0x648))==bytes(e2.uc.mem_read(b2,0x648)); print('ok')
PY"
chk "siatka B odtwarzalna: ponowne b_grid == calib/hill-b-default.json" "python3 scripts/b_grid.py --out-dir $T/g >/dev/null && python3 - <<PY
import json
a=json.load(open('calib/hill-b-default.json')); b=json.load(open('$T/g/hill-b-default.json'))
for k in a:
    if k!='meta': assert a[k]==b[k], k
assert all(r['emu_matches_python'] for r in a['grid_blackbody'])
print('ok')
PY"
chk "regresja E6b: torch/OFF/blysk/limity/budzet/flaga bledu na zmodyfikowanym emulatorze" "python3 - <<'PY'
import sys; sys.path.insert(0,'scripts')
import run_grid
from hill_emu import *
e=run_grid.fresh(); e.writes.clear(); e.call(F['hill_torch'],(100,)); assert e.writes==[(2,0xc0),(3,0xc0),(4,0xc0),(5,0x19),(6,0),(7,0),(8,6)], e.writes
def fl(b,phase=4,power=100,t=40000,fault=0):
    e=run_grid.fresh(b,fault=fault); e.w8(D['cached'],1)
    for k,c in zip(('cur_a','cur_b','cur_c'),b): e.w8(D[k],c//50)
    r=run_grid.setflash(e,2,phase,power,t); return {int(a,16):int(v,16) for a,v in r['writes']}
assert fl((800,800,800),phase=4)=={2:0x10,3:0x10,4:0x10,5:0xd9,6:0x06,7:0x0b,8:0xe7}
assert fl((800,800,800),phase=2)[6]==0x5e and fl((1250,0,0))=={} and fl((850,850,850))=={} and fl((800,800,800),power=0)=={8:3}
print('ok')
PY"
chk "AUTO: wzor == emulacja 0x63ceb4/0x63c518/0x63cef0/0x64469c (0 rozbieznosci)" "python3 scripts/auto_flash.py | head -1 | grep -q 'led_auto mism 0 | dispatch 0 | strobe 0 | timeout 0'"
chk "JSON spojne: flash-ae.json, hill-b-default.json, kolejnosc rejestrow" "python3 scripts/flash_ae.py >/dev/null && python3 - <<'PY'
import json
f=json.load(open('calib/flash-ae.json')); b=json.load(open('calib/hill-b-default.json'))
assert f['auto']['led_auto']['emulation_vs_formula_mismatches']==0 and f['red_eye']['status']=='NIE UZYSKANE'
assert len(b['setflash_end_to_end']['rows'])==32 and b['meta']['lut']['rows']==10542
r=[x for x in b['setflash_end_to_end']['rows'] if x['battery_load_S_mA']==1000][0]; assert r['preflash']['mA_reg']==r['main']['mA_reg']
assert all(sum(x['B_mA_col'])<=2400 and max(x['B_mA_col'])<=1200 and all(v%50==0 for v in x['B_mA_col']) for x in b['grid_blackbody'])
print('ok')
PY"
chk "skrypt NVM -> B: parse_nvm (bin + hex) i odrzucenie zlego NVM" "python3 - <<'PY'
import sys; sys.path.insert(0,'scripts'); sys.argv=['x']
from hill_b import *
h=open('cache/nvm-default.hex').read().strip(); open('$T/n.bin','wb').write(bytes.fromhex(h)); assert parse_nvm('$T/n.bin')==parse_nvm('cache/nvm-default.hex')
bad=bytearray(bytes.fromhex(h)); bad[1]=0x05
e=HillEmu(); e.init_state(); e.w32(D['b_ptr'],0); e.nvm_bytes=bytes(bad); assert e.call(0x409f44,(e.alloc(0x700),0x648,e.alloc(8)))==0
print('ok')
PY"
if [ "${RUN_SLOW:-0}" = 1 ]; then chk "[SLOW] pelna przebudowa B ze sciezki NVM == domyslna" "bash scripts/recalc-from-nvm.sh cache/nvm-default.hex $T/o >/dev/null && python3 - <<PY
import json,glob
a=json.load(open('calib/hill-b-default.json')); b=json.load(open(glob.glob('$T/o/hill-b-nvm-*.json')[0]))
for k in a:
    if k!='meta': assert a[k]==b[k], k
PY"; fi
chk "E6 nietkniete (SHA256SUMS)" "cd $E6 && sha256sum -c SHA256SUMS"
rm -rf "$T"
echo "RAZEM: PASS=$pass FAIL=$fail"
[ $fail -eq 0 ]
