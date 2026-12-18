"""Try the original GPU Analyzer entry points with the FA packet (path A)."""
from pathlib import Path
import struct
import sys

work = Path(__file__).resolve().parents[5]
sys.path.insert(0, str(work / 'camera-parity-20261113/gamma'))
from icaros_decoder import Icaros

sample = work / 'camera-re16-20261211/phone/scene-1217/FA-przod-wszystko'
packet = (sample/'arc-dump-front.packet').read_bytes()
magic, ver, w, h, stride, depth, bayer, et, iso, size, ts, ag, dg = struct.unpack_from('<10IQ2I', packet)
assert (magic, ver, len(packet)-56) == (0x5741524c, 2, size)
print(f'FA timestamp={ts} RAW={w}x{h} original GPU Analyzer', flush=True)

d = Icaros()
d.bind_math_runtime()

def mem(data):
    ptr = d.alloc(len(data))
    d.u.mem_write(ptr, data)
    return ptr

def key(text):
    return mem(text.encode() + b'\0')

def checked(address, *args):
    status = d.call(address, *args, budget=8_000_000)
    if status:
        raise RuntimeError(f'Icaros {address:#x} status={status:#x}')

def stash(pool, name):
    out = d.alloc(4)
    checked(0x100BBA90, pool, key(name), out)
    return d.r32(out)

out = d.alloc(4)
checked(0x100B7964, out)
engine = d.r32(out)
config = d.call(0x100BB7E0)
checked(0x100BFE0C, stash(config, 'Arc.Config'), key('ThreadPriority'), 1)
gpu = stash(config, 'Arc.GpuAlgPipe')
for name in ('InitializeDevice', 'InitializeShaders'):
    checked(0x100BFDB8, gpu, key(name), 1)
checked(0x100B7C98, engine, config)

tuning = d.call(0x100BFCA0)
checked(0x100C034C, tuning, key('CameraId'), key('private-original'))
vendor = work / 'android-19/out/target/product/talkman/vendor/etc/camera'
nvm = work / 'camera-lsc-20261105/private/front-owner-parsed-nvm.bin'
for name, path, flag in (('CDCC', vendor/'windows-front.dcc', 0x10000), ('NVM', nvm, 0x20000)):
    data = path.read_bytes()
    checked(0x100C03AC, tuning, key(name), mem(data), len(data), flag)
checked(0x100B7E0C, engine, tuning, 0)
checked(0x100B7F4C, engine, key('Analyzer'), 0)

factory = (vendor/'windows-factory-front.bin').read_bytes()
seed = d.call(0x100BB7E0)
checked(0x100BC748, seed, mem(factory), len(factory), 0, 0)
pool = d.call(d.r32(d.r32(seed)+0x38) & ~1, seed)
image = stash(pool, 'Image')
task = stash(pool, 'Arc.Task')
bracket = mem(struct.pack('<13I', 0, 0, 0, 1, mem(bytes(4)), *([0]*8)))
checked(0x101E13BC, task, 0, 1, 0, bracket)
checked(0x100BFE0C, task, key('ProcessingComplexityLevel'), 30)
checked(0x100BFDB8, task, key('UseGpuAcceleration'), 1)
for name, value in zip(('Width', 'Height', 'Stride', 'BitDepth', 'BayerOrder', 'R.AEC.ExposureTimeUs'),
                       (w, h, stride, depth, bayer, et)):
    checked(0x100BFE80, image, key(name), value)
checked(0x100C034C, image, key('CameraId'), key('private-original'))
for name, value in (('AnalogGain', ag), ('DigitalGainSensor', dg), ('DigitalGainISPPreStats', 256)):
    checked(0x100BFE64, image, key('R.AEC.'+name), value)
checked(0x100BFE0C, image, key('R.AEC.ISOValue'), iso)
checked(0x100BFDF0, image, key('R.AEC.Aperture'), 240)
checked(0x100BFE48, image, key('R.AEC.FlashPower'), 0)
render = mem(bytes([0xA5])*0xA70)
checked(0x100B8084, engine, render, pool)
checked(0x100B899C, engine, render, mem(packet[56:]), size, 6, pool, 1)
assert d.r32(render+12)
print('Original Analyzer accepted FA RAW')
