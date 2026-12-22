"""One isolated shot per log. Timestamps are monotonic microseconds, not logcat wall time."""
import re,sys,csv
from pathlib import Path
def timings(path):
    marks={}
    for line in path.read_text(errors='replace').splitlines():
        m=re.search(r'RE16_SHOT_TIME stage=(\w+) us=(\d+)',line)
        if not m:continue
        k,t=m.groups()
        if k in marks:raise ValueError(f'{path}: powtórzone {k}, wyodrębnij pojedynczą próbę')
        marks[k]=int(t)
    for k in ['press','request','file_ready']:
        if k not in marks:raise ValueError(f'{path}: brak {k}')
    def dt(a,b):
        if a not in marks or b not in marks:return ''
        return f'{(marks[b]-marks[a])/1000:.3f}'
    return [path.name,*[dt('press',x) for x in events],dt('feed_begin','feed_end'),dt('request','raw_hal'),
            dt('raw_hal','raw_daemon'),dt('press','file_arc' if 'file_arc' in marks else 'file_ready')]
events='af_decision_normal af_decision_skip ae_decision_run ae_decision_fake ae_decision_skip request raw_hal raw_app raw_daemon feed_begin read_end feed_end jpeg_native jpeg_arc file_ready thumbnail_native shutter_ready file_arc'.split()
if __name__=='__main__':
    if len(sys.argv)<2:sys.exit('python3 times.py plik.log [kolejny.log ...]')
    out=csv.writer(sys.stdout)
    out.writerow(['plik',*[e+'_ms' for e in events],'feed_ms','request_raw_ms','hal_daemon_ms','last_file_ms'])
    for item in sys.argv[1:]:
        try:out.writerow(timings(Path(item)))
        except ValueError as e:sys.exit(str(e))
