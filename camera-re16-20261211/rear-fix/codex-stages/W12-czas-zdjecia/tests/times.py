from pathlib import Path
import tempfile,subprocess,sys
s=Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory() as d:
    p=Path(d)/'log'
    def row(stage,t):return f'12-21 I Camera: RE16_SHOT_TIME stage={stage} us={t} seq=2\n'
    p.write_text(''.join(row(k,t) for k,t in [('press',100),('request',200),('raw_hal',300),('raw_daemon',400),
        ('feed_begin',500),('read_end',550),('feed_end',600),('file_ready',210),('shutter_ready',190),('file_arc',700)]))
    run=lambda:subprocess.run([sys.executable,s/'times.py',p],capture_output=True,text=True)
    r=run();assert r.returncode==0 and '0.600' in r.stdout and '0.090' in r.stdout and '0.110' in r.stdout
    p.write_text(p.read_text()+row('press',800))
    assert run().returncode!=0
    print('PASS asynchronous events and rejection of ambiguous traces')
