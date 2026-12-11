#!/usr/bin/env python3
"""Display-side smoothness: run scenario.sh with SurfaceFlinger timestats and summarise. Usage: measure_ts.py LABEL"""
import subprocess, sys, re, json, time, pathlib
A=['adb','-s','<SERIAL>']; here=pathlib.Path(__file__).parent
subprocess.run(A+['push',str(here/'scenario.sh'),'/data/local/tmp/scenario.sh'],capture_output=True)
t=subprocess.run(A+['shell','dumpsys SurfaceFlinger --timestats -enable -clear >/dev/null; sh /data/local/tmp/scenario.sh >/dev/null 2>&1; dumpsys SurfaceFlinger --timestats -dump; dumpsys SurfaceFlinger --timestats -disable >/dev/null'],capture_output=True,text=True).stdout
(here/('ts-%s.txt'%sys.argv[1])).write_text(t)
g=lambda k:int(re.search(k+r' = (\d+)',t).group(1))
def hist(name):
    h=re.search(name+r' histogram is as below:\n([^\n]*)',t).group(1)
    return {int(k):int(v) for k,v in re.findall(r'(\d+)ms=(\d+)',h)}
def pct(h,p):
    n=sum(h.values()); c=0
    for k in sorted(h):
        c+=h[k]
        if c>=n*p: return k
p2p=hist('presentToPresent'); re_=hist('renderEngineTiming')
active={k:v for k,v in p2p.items() if k<150}
n=sum(active.values()); long_=sum(v for k,v in active.items() if k>=25)
r=dict(label=sys.argv[1],time=time.strftime('%H:%M:%S'),totalFrames=g('totalFrames'),missedFrames=g('missedFrames'),
  clientComp=g('clientCompositionFrames'),p2p_n=n,p2p_long_pct=round(100*long_/n,2),
  re_avg=float(re.search(r'averageRenderEngineTiming = ([\d.]+)',t).group(1)),re_p90=pct(re_,.9),
  jankyFrames=g('jankyFrames'),timeline=g('totalTimelineFrames'),sfSched=g('sfSchedulingJankyFrames'),
  sfGpu=g('sfLongGpuJankyFrames'),appUnattr=g('appUnattributedJankyFrames'),stuffing=g('appBufferStuffingJankyFrames'))
print(json.dumps(r))
with open(here/'results-ts.jsonl','a') as f: f.write(json.dumps(r)+'\n')
