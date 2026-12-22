"""Codex (W9). Sum caller latency separately from the cost of the imported calls."""
from pathlib import Path
import re, statistics
w=Path(__file__).resolve().parents[1]
def data(mode):
    s=(w/'logs'/f'arc-{mode}.log').read_text()
    assert f'PASS {mode}\n' in s
    return s
def rows(s,job=1):
    return {k:(int(n),float(t)) for k,n,t in re.findall(rf'^PROFILE {job} (\S+) (\d+) ([\d.]+)',s,re.M)}
def fields(line):
    return {k:int(v) for k,v in re.findall(r'(\w+)=(\d+)',line)}
prev=w.parent/'W8-zgodnosc-windows/logs'
names=[l.split()[2] for l in (prev/'analyzer.log').read_text().splitlines() if re.match(r'^\d+ ',l)]
hashes=list(dict.fromkeys(l.split()[3] for l in (prev/'arc.log').read_text().splitlines() if l.startswith('DRAW ')))
assert len(names)==len(hashes)==22
for mode in ('00','10','01','11'):
    s=data(mode)
    jobs=[fields(l) for l in s.splitlines() if l.startswith('BATCH_JOB ')]
    assert len(jobs)==2 and [j['links'] for j in jobs]==[22*(mode[0]=='0'),0]
    assert all(j['status']==0 and j['compiles']==0 and j['bytes']==30011904 for j in jobs)
    assert 'live_bytes_at_exit=492' in s
    print(mode,'feed_us/RSS KiB',[(j['feed_us'],j['rss_kb']) for j in jobs])
    if mode[0]=='1':
        warm=fields(next(l for l in s.splitlines() if l.startswith('RE16_ARC_PREWARM ')))
        assert warm['ready']==warm['links']==22
        print('prewarm us',warm['us'],'delta KiB',warm['rss_kb']-warm['rss_before_kb'])
    for i in (1,2):
        r=rows(s,i)
        assert r['g_call'][0]==(15266 if mode[1]=='0' else 4102)-173*(i-1)
        assert r['glFramebufferTexture2D'][0]==(10606 if mode[1]=='0' else 2147-7*(i-1))
        assert r['pthread_create'][0]==r['setpriority'][0]==12
        assert r['glReadPixels'][0]==r['glMapBufferRange'][0]==94
print('Wywołania importów (liczba, ms hosta) 00 / 11')
a,b=rows(data('00')),rows(data('11'))
for k in ('glFramebufferTexture2D','glMapBufferRange','glReadPixels','glLinkProgram','pthread_cond_wait','pthread_create','setpriority'):
    print(k,a[k],b.get(k,(0,0)))
a,b=rows(data('00rpc')),rows(data('11rpc'))
print('Czas od wejścia do powrotu g_call, łącznie z oczekiwaniem. Czasy wątków nakładają się.')
print('Funkcja, wywołania 00, ms 00, wywołania 11, ms 11')
for h,n in zip(hashes,names):
    key='rpc_g_draw_indexed_'+h
    assert a[key][0]==b[key][0]
    print(n,*a[key],*b[key])
for key in sorted(set(a)|set(b)):
    if key.startswith('rpc_') and 'draw_' not in key:
        print(key,*a.get(key,(0,0)),*b.get(key,(0,0)))
phone=w.parents[2]/'phone'
ys=[]
for i in range(1,4):
    s=(phone/f'Y2-worker{i}.logcat.txt').read_text(errors='replace')
    j,=[fields(l) for l in s.splitlines() if 'RE16_ARC_WORKER_JOB ' in l]
    assert j['links']==22 and j['job']==1 and not j['status']
    ys.append(j)
for k in ('feed_us','total_us','elapsed_ms','rss_kb','therm_mc'):
    vs=[x[k] for x in ys]
    print('Y2',k,vs,'mediana',statistics.median(vs))
print('PASS W9')
