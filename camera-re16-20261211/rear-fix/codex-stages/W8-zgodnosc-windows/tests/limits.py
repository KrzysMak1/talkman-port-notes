"""Probe the binary threshold and the two incompatible packet layouts."""
import sys,struct
from pathlib import Path
w=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(w.parents[1]/'codex-p1/tests'))
from test_cpp_abi import *
from w8_reference import ref as fixture,ct
blob=providers()[0]
e=ArmPeEmulator(BIN_CORE)
win=asf_windows(e,blob)
clark=asf_clark(Clark(LIB/'libmmcamera2_cpp_module.so'),blob)
k=float_bits(.7)
for gain in (1,4,8,32):
    for bits in (float_bits(.2),k-1,k,k+1,float_bits(1)):
        z=f32(bits)
        raw,_=win(gain,z)
        ref=e.read(0x5dd3b0,30)
        port=clark(gain,z)
        override=raw[0x112:0x130]==ref
        print(gain,hex(bits),z,override,port[0x41c:0x43a]==ref)
        assert override==(z<.7)
        if override:assert port[0x41c:0x43a]!=ref

        packet=ct.create_string_buffer(bytes([0x55])*len(raw),len(raw))
        assert fixture.asf_override(z,packet)==override
        expected=bytearray([0x55])*len(raw)
        if override:
            expected[10:12]=raw[10:12]
            expected[0x112:0x130]=raw[0x112:0x130]
        assert packet.raw==expected
print('PASS C vs ARM 20/20 ASF decisions, coring, threshold, untouched neighbors')
