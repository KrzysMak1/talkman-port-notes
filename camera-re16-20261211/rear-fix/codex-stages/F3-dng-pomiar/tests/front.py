"""Real Windows encoder oracle, real F1b LSCA and FA RAW + matching HAL ring."""
from pathlib import Path
import tempfile,os,struct,subprocess,sys
import numpy as np
from fixtures import grid
tmp=Path(sys.argv[1])
exe=tmp/'encoder'
stage=Path(__file__).resolve().parents[1]
orig=Path('camera-parity-20261113/full-plan/hdr-framework/original-dng-subsecond-fixture-front-20261116')
fa=Path('camera-re16-20261211/phone/scene-1217/FA-przod-wszystko')
kurre=stage.parent/'F1b-front-turkus/FA-fixed/frame0-output0-metadata.kurre'
packet=fa/'arc-dump-front.packet'
raw=packet.read_bytes()
ts=struct.unpack_from('<Q',raw,40)[0]
op=tmp/'op'
def tags(d,off=8):
    n,=struct.unpack_from('<H',d,off)
    fields=list(struct.iter_unpack('<HHII',d[off+2:off+2+12*n]))
    assert all(x[0]<y[0] for x,y in zip(fields,fields[1:]))
    return {k:(typ,c,v) for k,typ,c,v in fields}
def cache(path,stamp):
    subprocess.run([exe,path,op,str(stamp)],check=True)
d=(orig/'output.dng').read_bytes()
top=tags(d)
sub=tags(d,top[330][2])
t,n,o=sub[51009]
assert (t,n)==(7,13572)
cache(orig/'output-metadata.kurre',ts+1)
if d[o:o+n]!=op.read_bytes():print([(i,x,y) for i,(x,y) in enumerate(zip(d[o:o+n],op.read_bytes())) if x!=y][:22])
assert d[o:o+n]==op.read_bytes()
assert sub[33422]==(1,4,0x01020001)
print('PASS original Icaros front fixture, OpcodeList2 identical, all 13572 bytes')
ring=tmp/'dngwin-meta-front.bin'
record=(fa/ring.name).read_bytes()
ring.write_bytes(record)
dcc=Path('android-19/out/target/product/talkman/vendor/etc/camera/windows-front.dcc')
nvm=Path('camera-lsc-20261105/private/front-owner-parsed-nvm.bin')
target=tmp/'frame0-output0.bin'
def encode(rc=0,flags=('dngwin','dngfront'),src=packet,cal=dcc,owner=nvm,registers=False):
    target.unlink(missing_ok=True)
    env={k:v for k,v in os.environ.items() if k not in ('dngwin','dngfront')}
    env.update(dict.fromkeys(flags,'1'))
    r=subprocess.run([exe,'unused','unused',cal,owner,tmp,'unused',src],env=env)
    assert r.returncode==rc,(r.returncode,rc)
    if rc:
        assert not target.exists()
        return
    b=target.read_bytes()
    hdr=tags(b)
    assert hdr[256][2]==2592 and hdr[257][2]==1944 and hdr[33422]==sub[33422]
    assert hdr[50713][2]==0x20002 and hdr[50714][:2]==(3,4)
    assert struct.unpack_from('<4H',b,hdr[50714][2])==((64 if registers else 66),)*4
    assert b[hdr[50728][2]:hdr[50728][2]+24]==record[144:168]
    profile=b[hdr[51041][2]:hdr[51041][2]+16]
    if registers:
        assert profile==ring.read_bytes()[48:64] and profile!=record[128:144]
    else:assert profile==record[128:144]
    assert 50722 not in hdr and 50723 not in hdr and 50779 not in hdr
    assert b[hdr[50721][2]:hdr[50721][2]+72]==d[top[50721][2]:top[50721][2]+72]
    assert hdr[50778]==top[50778]
    assert b[hdr[273][2]:]==raw[56:] and hdr[279][2]==len(raw)-56
    return b,hdr
for flags in ((),('dngfront',),('dngwin',)):encode(67,flags)
encode(68,cal=packet)
encode(68,owner=packet)
assert 51009 not in encode()[1]
cache(kurre,ts)
b,hdr=encode()
assert hdr[51009]==(7,13572,1024)
g=grid(kurre.read_bytes())
for i,k in enumerate([2,3,0,1]):
    p=1028+3392*i
    assert struct.unpack_from('>14I4dI',b,p)==(9,0x1030000,0,3376,i<2,i%2,1944,2592,0,1,2,2,25,33,1/25,1/33,0,0,1)
    assert np.array_equal(np.frombuffer(b,'>f4',825,p+92),g[:,:,k].ravel())
subprocess.run([tmp/'ack'],check=True)
assert 51009 in encode(registers=True)[1]
ring.write_bytes(record)
print('PASS FA GRBG, owner calibration, BLC, neutral, NoiseProfile, 3300 exact F1b points, unchanged pixels')
bad=tmp/'bad'
for offset in (24,40,8,36):
    z=bytearray(raw);z[offset]^=1;bad.write_bytes(z)
    encode(74 if offset==40 else 67,src=bad)
bad.write_bytes(kurre.read_bytes()[:245000])
assert subprocess.run([exe,bad,op,str(ts)]).returncode==1
mapfile=tmp/'dng-front-lsc.bin'
z=bytearray(mapfile.read_bytes());z[28]^=1;mapfile.write_bytes(z)
assert 51009 not in encode()[1]
for z in (record[:-1],bytes(len(record)),(fa/'dngwin-meta-front.bin').read_bytes()[:100]+bytes(len(record)-100)):
    ring.write_bytes(z);encode(74)
print('PASS property gates, stale/corrupt/missing grid, packet and ring rejection')
