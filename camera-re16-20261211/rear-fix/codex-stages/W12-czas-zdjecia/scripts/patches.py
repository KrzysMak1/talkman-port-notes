"""Write local source-only deltas and replay them on temporary copies."""
import difflib, subprocess, tempfile
from pathlib import Path
w=Path(__file__).resolve().parents[1]
root=w.parents[3]
def patch(name,old,new,paths):
    dest=w/(name+'.patch')
    with tempfile.TemporaryDirectory() as td:
        tmp=Path(td)
        changes=[]
        with dest.open('wb') as out:
            for path in sorted(paths):
                a=(old/path).read_bytes()
                b=(new/path).read_bytes()
                if a==b:continue
                changes.append(path)
                f=tmp/path
                f.parent.mkdir(parents=True,exist_ok=True)
                f.write_bytes(a)
                out.writelines(difflib.diff_bytes(difflib.unified_diff,a.splitlines(True),b.splitlines(True),
                            ('a/'+path).encode(),('b/'+path).encode()))
        subprocess.run(['patch','--batch','--fuzz=0','-p1','-i',dest],cwd=tmp,check=True)
        for path in changes:assert (tmp/path).read_bytes()==(new/path).read_bytes()
        print('PASS',name,len(changes))
shared=(w/'shared.txt').read_text().splitlines()
assert all((w/'orig'/p).is_file() for p in shared)
patch('android-w12',w/'orig',root,[p for p in shared if not p.endswith('talkman-icaros-worker') and p.startswith('android-19/')])
app=w/'build/opencamera'
base=w.parent/'W11-luki-dalej/build/opencamera'
def sources(x):return {str(p.relative_to(x)) for p in (x/'app/src').rglob('*') if p.is_file()}
assert sources(base)==sources(app)
patch('opencamera-w12',base,app,sources(base))
patch('deploy-w11-review',w/'orig',root,[p for p in shared if '/W11-luki-dalej/' in p])
