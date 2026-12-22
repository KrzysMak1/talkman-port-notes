import ctypes as ct
from pathlib import Path
import tempfile, subprocess

with tempfile.TemporaryDirectory() as dest:
    lib=Path(dest)/'ref.so'
    subprocess.run(['cc','-std=c11','-O2','-Wall','-Wextra','-Werror','-shared','-fPIC',
                    str(Path(__file__).with_name('reference.c')),'-o',str(lib)],check=True)
    ref=ct.CDLL(str(lib))

U=ct.c_uint32
Exposure=U*4
ref.exposure_pending.argtypes=[ct.POINTER(U)]*3+[U]*5
ref.asf_override.argtypes=[ct.c_float,ct.c_void_p]
