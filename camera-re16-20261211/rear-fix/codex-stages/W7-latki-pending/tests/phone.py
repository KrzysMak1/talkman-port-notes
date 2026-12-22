"""Synthetic captures only. Do not query a device."""
from pathlib import Path
import tempfile, subprocess, sys
check = Path(__file__).resolve().parents[1] / 'deploy/check-phone.py'
with tempfile.TemporaryDirectory() as tmp:
    def case(ok, *contents):
        args = []
        for i, contents_i in enumerate(contents):
            path = Path(tmp) / str(i)
            path.write_text(contents_i)
            args.append(path)
        res = subprocess.run([sys.executable, check, *args], capture_output=True, text=True)
        assert res.returncode == (0 if ok else 1), (res, contents)
    ps = 'LABEL PID ARGS\nu:r:lumia_camera_app:s0:c12,c256 501 org.lineageos.lumiacamera\n'
    case(True, ps)
    case(False, ps.replace('lumia_camera_app', 'untrusted_app'))
    case(False, ps.replace('lumiacamera','lumiacamera:worker'))
    case(False, ps + ps.replace('lumia_camera_app','untrusted_app'))
    stamp = '0 1 43 2000900 448 256 2981 2\n1 0 0 0 0 0 0 0\n'
    ack = ('I TalkmanSensorACK: KERNEL_WRITE_SUCCESS profile=0 generation=11 sequence=3 '
           'regs=17 coarse=2981 FLL=3000 shift=2 analogCode=448 digitalCode=256 '
           'registerFNV=abcdef01 timeUs=2000 nativeReturn=0 applied_frame=false\n')
    case(True, stamp*2, ack)
    for wrong in ['0 0 43', '0 1 0', '1 1 43']:
        case(False, stamp.replace('0 1 43',wrong), ack)
    for mismatch in ['timeUs=2000','digitalCode=256','shift=2','regs=17','coarse=2981','analogCode=448']:
        case(False, stamp, ack.replace(mismatch,mismatch+'1'))
    case(False, stamp.replace('2981 2','2981 0'), ack.replace('shift=2','shift=0'))
print('PASS ps domain and rear CCI capture checks')
