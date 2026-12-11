"""Replay only the PDAF payload producers, plus the Clark parser bytes."""
import hashlib
import json
from pathlib import Path
import struct
import subprocess
import sys

WORK = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(WORK / "windows-rear-camera-20261030" / part)
                for part in ("pythonlib", "parser-port")]
sys.path.append(str(WORK / "camera-resume-20261104/nvm"))
from emulate_dcc import Decoder as Core
from primary_runtime import Decoder as Sensor
from elftools.elf.elffile import ELFFile
import pefile
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import *

CAM = WORK / "local-resources/extracted"
BIN = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib"
RAW = bytes((n * 157 + 41) & 255 for n in range(965))
SLOPES = tuple(128 + 3 * n for n in range(48))

def ret(u, result=0):
    u.reg_write(UC_ARM_REG_R0, result)
    u.reg_write(UC_ARM_REG_PC, u.reg_read(UC_ARM_REG_LR))

def packing():
    d = Sensor(CAM / "windows-camera-dsp/qccamrearsensor_primarySMIApp8992.sys")
    d.u.hook_add(UC_HOOK_CODE, lambda u, *_: ret(u), begin=0x41f458, end=0x41f458)
    config, source, output, desc = (d.alloc(n) for n in (0x200, 965, 788, 8))
    d.w32(0x83b3ac, config)
    d.u.mem_write(config + 0x164, struct.pack("<H", 0xeaca))
    d.u.mem_write(config + 0x16d, b"\x0a")
    d.u.mem_write(0x83a8f0, struct.pack("<II", 772, output))
    d.u.mem_write(source, RAW)
    d.u.mem_write(output + 772, b"\xa5" * 16)
    d.w32(0x831f54, 0)
    assert d.call(0x40ec80, source, desc) == 0
    assert (d.r32(desc), d.r32(desc + 4)) == (772, output)
    result = bytes(d.u.mem_read(output, 772))
    assert result == subprocess.check_output([sys.argv[1], "--compact"], input=RAW)
    d.w32(0x831f54, 1)
    assert d.call(0x40ec80, source, desc) == 0
    assert bytes(d.u.mem_read(output, 772)) == RAW[:772]
    assert bytes(d.u.mem_read(output + 772, 16)) == b"\xa5" * 16
    return result

def sensor_roi():
    d = Sensor(CAM / "windows-camera-dsp/qccamrearsensor_primarySMIApp8992.sys")
    d.u.hook_add(UC_HOOK_CODE, lambda u, *_: ret(u), begin=0x41f458, end=0x41f458)
    config, rectangle = d.alloc(16), d.alloc(8)
    d.w32(config+0xc,rectangle)
    d.u.mem_write(rectangle,struct.pack("<4H",112,88,320,320))
    writes = []
    for address, size in ((0x40f0cc, 1), (0x40f138, 2)):
        def operation(u, _, __, width):
            writes.append([width,u.reg_read(UC_ARM_REG_R1),u.reg_read(UC_ARM_REG_R2)])
            ret(u)
        d.u.hook_add(UC_HOOK_CODE, operation, size, begin=address, end=address)
    modes=[]
    for w,h,mode in ((16,12,0),(8,6,1)):
        d.u.mem_write(config+8,struct.pack("<HH",w,h))
        writes.clear()
        assert d.call(0x417028,config,0)==0
        assert writes == [[1,0x31b0,mode],[2,0x3150,112],[2,0x3152,88],
                          [2,0x3154,320],[2,0x3156,320]]
        modes.append(dict(grid=[w,h],writes=[[n,hex(r),hex(v)] for n,r,v in writes]))
    return modes

def envelope(payload):
    d = Core()
    own, source, vtable = (d.alloc(n) for n in (8, 4, 0x6dc))
    out, length, data = (d.alloc(n) for n in (852, 4, 772))
    d.w32(own + 4, source)
    d.w32(source, vtable)
    d.u.mem_write(data, payload)
    d.w32(vtable + 0x6d4, 0x30000101)
    d.w32(vtable + 0x6d8, 0x30000111)
    got = []
    def get(u, *_):
        u.mem_write(u.reg_read(UC_ARM_REG_R1), struct.pack("<II", *got))
        ret(u)
    d.u.hook_add(UC_HOOK_CODE, get, begin=0x30000100, end=0x30000100)
    d.u.hook_add(UC_HOOK_CODE, lambda u, *_: ret(u), begin=0x30000110, end=0x30000110)
    d.u.hook_add(UC_HOOK_CODE, lambda u, *_: ret(u), begin=0x426700, end=0x426700)
    cases = []
    for size, pointer in ((772, data), (769, data), (0, data), (773, data), (0, 0)):
        got[:] = [size, pointer]
        rc = d.call(0x537a78, own, out, 852, length)
        valid = pointer != 0 and size <= 772
        assert rc == (0 if valid else 35)
        assert (d.r32(out), d.r32(out + 4), d.r32(out + 0x4c), d.r32(length)) == (852, 0x20000, 772 if valid else 0, 852)
        assert bytes(d.u.mem_read(out + 0x50, 772)) == (payload[:size] if valid else b"").ljust(772, b"\0")
        cases.append([size, bool(pointer), rc, d.r32(out + 0x4c)])
    return cases

def load_elf(d, filename, base):
    d.u.mem_map(base, 0x20000)
    with (BIN / filename).open("rb") as f:
        image = ELFFile(f)
        for segment in image.iter_segments():
            if segment["p_type"] == "PT_LOAD":
                d.u.mem_write(base + segment["p_vaddr"], segment.data())
        for section in (image.get_section_by_name(".rel.dyn"), image.get_section_by_name(".rel.plt")):
            for reloc in section.iter_relocations():
                if reloc["r_info_type"] == 23:
                    address = base + reloc["r_offset"]
                    d.w32(address, base + d.r32(address))

def clark(payload):
    d = Core()
    sensor, sony = 0x60000000, 0x61000000
    load_elf(d, "libmmcamera_mot_imx230.so", sensor)
    load_elf(d, "libSonyIMX230PdafLibrary.so", sony)
    def clear(u, *_):
        u.mem_write(u.reg_read(UC_ARM_REG_R0), b"\0" * u.reg_read(UC_ARM_REG_R1))
        ret(u)
    # Import veneers only. The Sony math is the original ELF code.
    d.u.hook_add(UC_HOOK_CODE, clear, begin=sensor+0xcf4, end=sensor+0xcf4)
    d.u.hook_add(UC_HOOK_CODE, lambda u, *_: ret(u), begin=sensor+0xca0, end=sensor+0xca0)
    def sony_entry(u, *_):
        visits.append((u.reg_read(UC_ARM_REG_R0), u.reg_read(UC_ARM_REG_R1)))
        u.reg_write(UC_ARM_REG_PC, sony + 0xcf1)
    visits = []
    d.u.hook_add(UC_HOOK_CODE, sony_entry, begin=sensor+0xd00, end=sensor+0xd00)
    # Set the only GOT reference touched by the Clark parser preamble.
    guard = d.alloc(4)
    d.w32(sensor + 0x5f88, guard)
    slope, raw, out = (d.alloc(n) for n in (96, 965, 0x908))
    d.u.mem_write(slope, struct.pack("<48H", *SLOPES))
    assert d.call(sensor + 0x19dc, slope) == 0
    assert d.call(sensor + 0x1a24, 112, 88, 0, 0) == 0
    d.u.mem_write(raw, RAW)
    result = d.call(sensor + 0x1a9c, raw, out)
    assert result == 0 and len(visits) == 192
    for n in range(192):
        p = payload[4 * (1 + n):][:4]
        phase = p[1] * 4 + (p[2] >> 6)
        if phase >= 512:
            phase -= 1024
        assert struct.unpack("<i", d.u.mem_read(out + 8 + 12*n, 4))[0] == phase
        assert d.u.mem_read(out + 16 + 12*n, 1)[0] == p[0]
    addr, _ = visits[-1]
    vectors = []
    for phase in (-512, -256, -64, 0, 64, 256, 511):
        for confidence in (0, 10, 100, 255):
            d.w32(addr, phase)
            d.w32(addr+4, confidence)
            result = d.call(sony + 0xcf0, addr, out)
            vectors.append([phase, confidence, result, *struct.unpack("<iiii", d.u.mem_read(out, 16))])
    def compare_defocus(coefficients):
        d.u.mem_write(slope, struct.pack("<48H", *coefficients))
        assert d.call(sensor + 0x19dc, slope) == 0
        cases = [(phase, x, y) for phase in (-500, -137, -1, 0, 1, 249, 511)
                 for x in (272, 432, 769, 1072, 1760, 2800, 4881, 5150)
                 for y in (248, 408, 499, 1120, 1817, 3510, 3830)]
        user_input = " ".join(map(str, coefficients)) + "\n"
        user_input += "".join(f"{phase} {x} {y}\n" for phase, x, y in cases)
        native = subprocess.check_output([sys.argv[1], "--defocus"], input=user_input.encode())
        native_values = list(map(int, native.split()))
        assert len(native_values) == len(cases)
        for (phase, x, y), expected in zip(cases, native_values):
            d.w32(addr, phase)
            d.w32(addr+4, 150)
            d.u.mem_write(addr+0xc, struct.pack("<4H", x-160, y-160, x+160, y+160))
            assert d.call(sony+0xcf0, addr, out) == 0
            actual = struct.unpack("<i", d.u.mem_read(out, 4))[0]
            assert actual == expected, (phase, x, y, actual, expected)
        return len(cases)

    parsed = (WORK / "camera-resume-20261104/nvm/original-parsed-nvm.bin").read_bytes()
    raw = b"".join(path.read_bytes() for path in sorted(
        (WORK / "camera-feature-restore/rear-nvm-readonly").glob("page-*.bin")))
    assert hashlib.sha256(parsed).hexdigest() == "a54a573d1ec4ac6c44d8e1c07abd636db27df0124b9b9d48724e6d315e1dd2b2"
    assert hashlib.sha256(raw).hexdigest() == "5799654261f80f55da7ded1d8b5dd54adcaa6146eae5b9836c83f44934c32769"
    assert raw[0x274:0x277] == bytes([1, 1, 96])
    assert raw[0x277:0x2d7] == parsed[0x72c:0x78c]
    owner = struct.unpack(">48H", raw[0x277:0x2d7])
    assert tuple(map(int, subprocess.check_output([sys.argv[1], "--slopes"], input=parsed).split())) == owner
    # Use a non-separable synthetic grid to distinguish interpolation order.
    synthetic = tuple(90 + ((n * 173 + 17) % 421) for n in range(48))
    return dict(cells_compared=192, synthetic_defocus_comparisons=compare_defocus(synthetic),
                owner_defocus_comparisons=compare_defocus(owner), owner_binary_byte_compare=True,
                tuples=vectors)

def windows_mft(payload):
    d = Core()
    d.u.mem_unmap(d.heap,d.limit-d.heap)
    d.heap,d.limit=0x14000000,0x18000000
    d.u.mem_map(d.heap,d.limit-d.heap)
    image=pefile.PE(str(WORK / "camera-parity-20261113/gamma/windows-user-pipeline/LumiaDeviceMFT.dll"))
    base=image.OPTIONAL_HEADER.ImageBase
    d.u.mem_map(base,(image.OPTIONAL_HEADER.SizeOfImage+4095)&~4095)
    d.u.mem_write(base,image.get_memory_mapped_image())

    def memcpy(u,*_):
        dst,src,size=(u.reg_read(r) for r in (UC_ARM_REG_R0,UC_ARM_REG_R1,UC_ARM_REG_R2))
        u.mem_write(dst,bytes(u.mem_read(src,size)))
        ret(u,dst)
    d.u.hook_add(UC_HOOK_CODE,memcpy,begin=0x1007e144,end=0x1007e144)
    obj,slope,offsets,xdata,ydata,fit,xfit,yfit=(d.alloc(n) for n in (144,192,192,16,12,576,16,12))
    defocus,confidence,nvm,threshold=(d.alloc(n) for n in (768,768,1932,4))
    def words(start,values):
        d.u.mem_write(start,struct.pack("<"+"I"*len(values),*values))
    def halves(start,values):
        d.u.mem_write(start,struct.pack("<"+"H"*len(values),*values))
    for at,value in ((0x14,defocus),(0x20,confidence),(0x34,slope),(0x3c,offsets),
                     (0x40,xdata),(0x44,ydata),(0x48,2304),
                     (0x54,fit),(0x58,xfit),(0x5c,yfit),(0x60,2304),
                     (0x78,16),(0x7c,12)):
        d.w32(obj+at,value)
    halves(obj+0x24,(5344,4016))
    halves(obj+0x50,(8,6))
    halves(obj+0x84,(112,224,320,320))
    halves(xfit,[5344*i//7 for i in range(8)])
    halves(yfit,[4016*i//5 for i in range(6)])
    t0,t1=d.alloc(16),d.alloc(16)
    words(t0,[0,1,2,3])
    words(t1,[0,2,4,6])
    words(fit,[v for _ in range(48) for v in (4,t0,t1)])
    parsed=(WORK / "camera-resume-20261104/nvm/original-parsed-nvm.bin").read_bytes()
    d.u.mem_write(nvm,parsed)
    assert d.call(0x10032804,obj,nvm)==0
    slopes=struct.unpack("<48I",d.u.mem_read(slope,192))
    assert slopes==struct.unpack(">48H",parsed[0x72c:0x78c])
    assert struct.unpack("<8H",d.u.mem_read(xdata,16))==tuple(432+640*i for i in range(8))
    assert struct.unpack("<6H",d.u.mem_read(ydata,12))==tuple(408+640*i for i in range(6))
    # The MFT function takes its 0x308-byte stats argument by value, split
    # across r1/r2/r3 and the stack. AAPCS keeps subsequent words on the stack.
    source=struct.unpack("<194I",struct.pack("<I",772)+payload)
    args=[obj,*source,threshold,5344,3006]
    assert d.call(0x10032514,*args,budget=2000000)==1
    windows_defocus=bytes(d.u.mem_read(defocus,768))
    windows_confidence=bytes(d.u.mem_read(confidence,768))
    actual=subprocess.check_output([sys.argv[1],"--windows-payload"],input=parsed+payload)
    assert windows_defocus+windows_confidence==actual
    return dict(converter_va="0x10032514",otp_loader_va="0x10032804",calibration_words=48,
                cells_compared=192,shift=13,order="column-major",confidence="raw u8")

if __name__ == "__main__":
    payload = packing()
    cases = envelope(payload)
    print(json.dumps(dict(packed_source_bytes=len(RAW), compact_bytes=len(payload),
                          byte_compare=True, envelope_cases=cases, sensor_roi=sensor_roi(), clark=clark(payload), mft=windows_mft(payload)), indent=2))
