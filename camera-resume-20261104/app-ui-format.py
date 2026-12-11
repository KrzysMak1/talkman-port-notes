from pathlib import Path
import subprocess,xml.etree.ElementTree as E,re,time,sys
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=25).stdout

def ui():
 sh('uiautomator dump /data/local/tmp/talkman-camera-resume/app-ui.xml')
 raw=sh('cat /data/local/tmp/talkman-camera-resume/app-ui.xml');(P/'private/app-ui-current.xml').write_text(raw);return list(E.fromstring(raw).iter('node'))
def tap(n):
 x1,y1,x2,y2=map(int,re.findall(r'\d+',n.get('bounds')))
 assert 0<=x1<x2<=1440 and 0<=y1<y2<=2560
 sh('input tap '+str((x1+x2)//2)+' '+str((y1+y2)//2))
nodes=ui();n=next(n for n in nodes if n.get('text')=='LUMIA • OPCJE');tap(n)
for step in range(12):
 nodes=ui();matches=[n for n in nodes if n.get('content-desc','').startswith('format:') and n.get('bounds')!='[0,0][0,0]']
 if matches:
  tap(matches[0]);nodes=ui();print('FORMAT_CHOICES',[(n.get('text'),n.get('bounds')) for n in nodes if n.get('text')],flush=True)
  n=next(n for n in nodes if n.get('text')==(sys.argv[1] if len(sys.argv)>1 else 'JPEG + DNG RAW'));tap(n);nodes=ui()
  tap(next(n for n in nodes if n.get('text').lower()=='‹ aparat'));print('SELECTED format through actual UI',flush=True);break
 texts=[n.get('text') for n in nodes if n.get('text')];print('SCROLL',step,texts[:6],flush=True)
 sh('input swipe 720 2110 720 650 400')
else:raise RuntimeError('format row was not found')
