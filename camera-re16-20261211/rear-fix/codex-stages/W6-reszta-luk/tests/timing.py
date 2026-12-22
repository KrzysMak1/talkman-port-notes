from datetime import datetime
from pathlib import Path
from statistics import median
import re
root=Path(__file__).resolve().parents[4]/'phone'
rows=[]
for f in sorted(root.glob('X*.logcat.txt')):
    logs=f.read_text(errors='replace')
    stamps=[]
    for tag in ('RE16SHUTTER: press','ARC_RAW_QUEUED','ARC_APPLIED','RE16SHUTTER: saved='):
        hits=re.findall(r'^\d\d-\d\d (\d\d:\d\d:\d\d\.\d+) .*?'+tag,logs,re.M)
        if len(hits)!=1: break
        stamps.append(datetime.strptime(hits[0],'%H:%M:%S.%f'))
    dur=re.findall(r'ARC_REQUEST .*?pipe=Analyzer frames=1 status=0 .*?elapsed_ms=(\d+)',logs)
    if len(stamps)!=4 or len(dur)!=1: continue
    a,b,c,d=stamps
    vals=[round((v-u).total_seconds()*1000) for u,v in [(a,b),(b,c),(c,d),(a,d)]]+[int(dur[0])]
    assert min(vals)>=0 and vals[1]>=vals[4]
    print(f.name,*vals)
    rows.append(vals)
assert rows
print('n, medians (press-queued, queued-applied, applied-saved, total, analyzer) ms',len(rows),*map(median,zip(*rows)))
