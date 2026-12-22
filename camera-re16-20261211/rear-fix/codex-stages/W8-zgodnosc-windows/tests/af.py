"""Feed bridge requests into the original ARM engine and return its BF bytes."""
import subprocess, sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'W4-af-zoom/tests'))
from windows import Probe, af_oracle, contextlib, io, tempfile, struct

with tempfile.TemporaryDirectory() as tmp, subprocess.Popen([sys.argv[1]],stdin=subprocess.PIPE,stdout=subprocess.PIPE) as child:
    af_oracle.P=Path(tmp)
    count=0
    for line in child.stdout:
        fields=line.decode().split()
        mode,cmd,controls,tap=map(int,fields[:4])
        args=list(map(float.fromhex,fields[4:]))
        if cmd==1:
            with contextlib.redirect_stdout(io.StringIO()):
                p=Probe().prepare_af().prepare_frame()
            p.monitor()
        p.u.mem_write(p.settings+0x338,struct.pack('<5f',*args[:5]))
        p.u.mem_write(p.settings+0xbc+0x30,bytes([tap]))
        p.u.mem_write(p.settings+0xbc+0x18,struct.pack('<4f',*args[5:]))
        result=p.frame(cmd-1,mode=mode,active=cmd-1,controls=controls)
        print(args[4], mode, tap, cmd, result['window'],flush=True)
        child.stdin.write(p.u.mem_read(p.af+0x9c,24))
        child.stdin.flush()
        count+=1
    assert child.wait()==0 and count==36,count
    print('PASS 36 ARM windows: BEGIN/measurement, CAF/single, no ROI/touch/clipped, 2/4/8x')
