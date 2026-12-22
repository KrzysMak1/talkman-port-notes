"""L1. Local-only replay, no hardware or network. Run after sourcing E6c/scripts/env.sh."""
from pathlib import Path
import sys, zlib
stage=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(stage.parent/'E6c-flash-emu/scripts'))
from hill_b import HillEmu, D, F, get_b, read_lut
from run_grid import setflash
nv=(stage.parent/'E6d-hill-nvm/nvm-dumps/hill-nvm-1.bin').read_bytes()
table=(stage.parent/'E7-full-flash/calib/btable-owner.txt').read_text().splitlines()
assert f'nvm={zlib.crc32(nv):08x} n=200' in table[0]
rows=[bytes.fromhex(l) for l in table[1:]]
e=get_b(nv)
assert bytes(e.uc.mem_read(D['nvm'],64))==nv
n,c,col=read_lut(e)
lut={tuple(int(col[j][i]) for j in (1,2,0)) for i in range(n)}
assert len(rows)==200 and all(tuple(x*50 for x in r[2:]) in lut for r in rows)
print('E6c NVM + ARM LUT',n,c,'E7 subset',len(rows))
assert e.r32(0x408690)==0x51eb851f
e.storage_put(12,4)
e.w8(D['cached'],0);e.w8(D['hist_idx'],255);e.fuel_samples=[500]*3
for phase in (2,4):
    setflash(e,2,phase,100,8000,0,0)
    print('SetFlash phase',phase,'reads',e.reads,'writes',e.writes)
    assert e.writes[-7:]==list(zip(range(2,9),(24,4,0,217,88 if phase==2 else 0,3,231)))
    e.reads.clear()
assert rows[67][2:]==bytes([24,3,0])
assert rows[63]==bytes([133,112,24,4,0])
def main(mA,selector=1,fault=0,ms=8,mode=2):
    # No cached channels. Budget executes against a light load, no rescaling.
    e=HillEmu();e.init_state(mA);e.storage_put(12,4)
    e.w8(D['hist_idx'],0);e.w32(D['hist'],500);e.regs[9]=fault
    e.call(F['hill_setflash'],(selector,mode,4,100,1000*ms,0,0,0,0,0,0))
    assert e.reads[0]==(9,fault) and [r for r,v in e.writes]==list(range(2,9))
    return [v for r,v in e.writes]
for selector,v in enumerate([25,217,153]):
    pulse=main((50,100,150),selector)
    print('selector',selector,'regs 02..08',bytes(pulse).hex(' '))
    assert pulse==[1,2,3,v,0,3 if selector==1 else 2,231]
assert main((50,0,0),fault=2)[-1]==7
assert main((50,0,0),fault=8)[-1]==231
assert main((50,0,0),ms=80,mode=3)[5]==11
assert main((50,0,0),ms=80)[5]==21
assert main((50,0,0),selector=2,ms=80)[5]==19
assert main((99,149,199))[:3]==[1,2,3]
e=HillEmu();e.init_state();e.call(F['hill_torch'],(100,))
assert dict(e.writes)==dict(zip(range(2,9),[192]*3+[25,0,0,6]))
print('PASS selectors, fault, timer, integer division, torch')
# Reuse one driver instance for row replay. Clear cache and advance simulated time.
e=HillEmu();e.init_state();e.storage_put(12,4)
e.w8(D['hist_idx'],0);e.w32(D['hist'],500)
def check(ch):
    e.now100ns+=200_000_000
    e.w8(D['cached'],0);e.set_b_currents(tuple(x*50 for x in ch))
    setflash(e,2,4,100,8000)
    total=sum(ch)*50
    drop=sum(2 for t in (1750,1900,2050) if total>t)
    assert e.writes==list(zip(range(2,9),[*ch,217,drop,3,231])),(ch,e.writes)
for r in rows:check(r[2:])
for line in (stage/'tests/vectors.txt').read_text().splitlines():
    i,cap,*ch=map(int,line.split())
    assert sum(ch)*50==cap
    check(ch)
print('PASS 200 uncapped rows and 30 post-cap triplets through Windows main')
