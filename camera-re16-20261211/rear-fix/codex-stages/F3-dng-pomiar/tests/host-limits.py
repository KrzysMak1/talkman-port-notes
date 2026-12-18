"""Reproduce the two host restrictions independently of any Android service."""
from pathlib import Path
import tempfile, ctypes as c, socket, os, subprocess
stage=Path(__file__).resolve().parents[1]
lib=c.CDLL(None,use_errno=True)
x=c.create_string_buffer(b'abc')
class Vec(c.Structure):
    _fields_=[('base',c.c_void_p),('len',c.c_size_t)]
v=Vec(c.addressof(x),3)
print('readv self result',lib.process_vm_readv(os.getpid(),c.byref(v),1,c.byref(v),1,0),'errno',c.get_errno())
with tempfile.TemporaryDirectory() as t:
    s=socket.socket(socket.AF_UNIX,socket.SOCK_SEQPACKET)
    try:s.bind(t+'/test.sock');print('bind OK')
    except OSError as e:print('bind',e)
    s.close()
    r=subprocess.run(['bash',stage.parent/'E8-hw-jpeg/tests/build-host-binaries.sh',t])
    print('host build rc',r.returncode)
    r.check_returncode()
    try:
        r=subprocess.run([t+'/talkman-icarosd-host'],timeout=3,
            env=dict(os.environ,PROP_persist_vendor_camera_talkman_re16_hwjpeg='1'))
        print('E8 daemon rc',r.returncode)
    except subprocess.TimeoutExpired:print('daemon stayed alive for 3s')
