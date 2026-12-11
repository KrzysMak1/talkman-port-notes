#!/usr/bin/env python3
"""Run scenario.sh on the Lumia (adb -s <SERIAL>) and print per-app gfxinfo numbers. Usage: measure.py LABEL"""
import subprocess, sys, re, json, time, pathlib
A=['adb','-s','<SERIAL>']
here=pathlib.Path(__file__).parent
subprocess.run(A+['push',str(here/'scenario.sh'),'/data/local/tmp/scenario.sh'],capture_output=True)
subprocess.run(A+['shell','sh /data/local/tmp/scenario.sh'],capture_output=True)
out={}
for app in ('com.android.systemui','com.android.launcher3','com.android.settings'):
    t=subprocess.run(A+['shell','dumpsys gfxinfo '+app],capture_output=True,text=True).stdout
    g=lambda k: (re.search(k+r'[^\n]*?: *([\d.]+)',t) or [None,None])[1]
    out[app.split('.')[-1]]=dict(frames=g('Total frames rendered'),janky=g('Janky frames'),
        p50=g('50th percentile'),p90=g('90th percentile'),p95=g('95th percentile'),p99=g('99th percentile'),
        missed_vsync=g('Number Missed Vsync'),slow_ui=g('Number Slow UI thread'),slow_draw=g('Number Slow issue draw commands'),
        slow_bmp=g('Number Slow bitmap uploads'),hi_input=g('Number High input latency'))
    fs=subprocess.run(A+['shell','dumpsys gfxinfo '+app+' framestats'],capture_output=True,text=True).stdout
    tot=[];deq=[];late=0
    for blk in fs.split('---PROFILEDATA---')[1::2]:
        rows=blk.strip().split('\n'); hdr=rows[0].split(','); ix={h:i for i,h in enumerate(hdr)}
        for l in rows[1:]:
            v=l.split(',')
            if len(v)<len(hdr)-1 or v[0]!='0': continue
            iv=int(v[ix['IntendedVsync']]); fc=int(v[ix['FrameCompleted']]); gc=int(v[ix['GpuCompleted']])
            end=max(fc,gc)
            if end>iv+10**10: continue
            tot.append((end-iv)/1e6); deq.append(int(v[ix['DequeueBufferDuration']])/1e6)
            late+= end>int(v[ix['FrameDeadline']])
    if tot:
        tot.sort(); deq.sort(); n=len(tot)
        out[app.split('.')[-1]].update(fs_n=n,fs_p50=round(tot[n//2],1),fs_p90=round(tot[int(n*.9)],1),
            fs_late_pct=round(100*late/n,1),deq_p50=round(deq[n//2],2),deq_p90=round(deq[int(n*.9)],2))
rec=dict(label=sys.argv[1],time=time.strftime('%H:%M:%S'),**out)
print(json.dumps(rec))
with open(here/'results.jsonl','a') as f: f.write(json.dumps(rec)+'\n')
