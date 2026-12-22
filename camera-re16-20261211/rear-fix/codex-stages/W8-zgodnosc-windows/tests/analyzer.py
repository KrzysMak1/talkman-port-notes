"""Resolve actual draw order from the original shader registry. Replay phone timing."""
import re,sys,hashlib,statistics,collections
from pathlib import Path
w=Path(__file__).resolve().parents[1]
r=w.parents[2]
sys.path[:0]=[str(r/'.pylib'),str(r/'v2/tests')]
from pe_unicorn_v2 import ArmPeEmulator,BIN_ICAROS
e=ArmPeEmulator(BIN_ICAROS)
register=next((w.parents[1]/'neon-tuning/N4-pomoc-F10/logs/decomp/icaros').glob('10196b64*')).read_text()
names={}
for name,addr,size in re.findall(r'\(puVar5,"(\w+)",&DAT_(\w+),(\w+)\)',register.replace('"DXBCy",0x13f4','&DAT_102aef98,0x13f4')):
    shader=e.read(int(addr,16),int(size,0))
    assert shader.startswith(b'DXBC')
    names[hashlib.sha256(shader).hexdigest()[:16]]=name
trace=(w/'logs/arc.log').read_text().splitlines()
draws=[line.split() for line in trace if line.startswith('DRAW ')]
assert len(draws)==1314
print('Pierwsze wywołanie, liczba, shader, viewporty')
for sha,n in collections.Counter(a[3] for a in draws).items():
    rows=[a for a in draws if a[3]==sha]
    print(rows[0][1],n,names.get(sha,sha),sorted(set('x'.join(a[6:]) for a in rows)))
for job in (1,2):
    calls=[l.split() for l in trace if l.startswith(f'ARC {job} ')]
    assert [a[3] for a in calls if a[3][0].isupper()]==['BeginTask','Feed','ReserveOutput','FreeOutput','EndTask']
    assert collections.Counter(a[7] for a in calls if a[3]=='win_create_thread')=={'0x101af959':9,'0x1019fbb1':3}
    assert collections.Counter(a[6] for a in calls if a[3]=='win_set_priority')=={'0x0':10,'0xffffffff':2}
assert collections.Counter(l for l in trace if l.startswith('READ '))=={'READ 0 0 2672 48':47,'READ 0 0 5344 96':47}
for field in ('start','pe','calib','init','egl','compile','link','setup','feed','output'):
    vals=[]
    for path in sorted((r/'phone').glob('X*.logcat.txt')):
        for line in path.read_text(errors='replace').splitlines():
            if 'RE16_ARC_TIME ' in line and 'feed_us=' in line:
                m=re.search(r'\b'+field+r'_us=(\d+)',line)
                if m:vals.append(int(m[1]))
    if vals:print(field,len(vals),'median_us',statistics.median(vals),'range',min(vals),max(vals))
