"""Executed inside host GDB. Bounded real input/output ABI observation.

The optional 18x14 grid change is camera-session memory only; no ELF writes.
"""
import gdb, json, pathlib, time
P = pathlib.Path(__file__).resolve().parent / 'private' / 'trace'
P.mkdir(mode=0o700, exist_ok=True)
inf = gdb.selected_inferior()
events = []
first = time.monotonic()

def reg(name):
    return int(gdb.parse_and_eval('$'+name))

def u32(address):
    return int.from_bytes(inf.read_memory(address, 4).tobytes(), 'little')

def dump(name, address, count):
    (P / name).write_bytes(inf.read_memory(address, count).tobytes())

def record(kind, **values):
    events.append(dict(kind=kind, elapsed=time.monotonic()-first, **values))
    (P / 'events.json').write_text(json.dumps(events, indent=2)+'\n')

class Param(gdb.Breakpoint):
    def stop(self):
        p = reg('r0')
        if p and len(events) < 1500:
            kind = u32(p)
            n = len(events)
            dump('param-%04d-type-%d.bin'%(n,kind), p, 128)
            record('parameter', number=n, type=kind)
        return False

class Update(gdb.Breakpoint):
    def stop(self):
        t, data = reg('r1'), reg('r2')
        if data and t in (4, 8, 16):
            n = len(events)
            dump('callback-%04d-type-%d.bin'%(n,t), data, {4:48,8:12,16:212}[t])
            record('callback', number=n, type=t)
        return False

class Grid(gdb.Breakpoint):
    def stop(self):
        p = reg('r4')
        record('grid', old_h=u32(p+0x3d04), old_v=u32(p+0x3d08))
        inf.write_memory(p+0x3d04, (18).to_bytes(4,'little'))
        inf.write_memory(p+0x3d08, (14).to_bytes(4,'little'))
        return False

class Process(gdb.Breakpoint):
    def stop(self):
        s, out, obj = reg('r0'), reg('r1'), reg('r2')
        frame = u32(s+4)
        bf = u32(s+0x14)
        if not bf or not (u32(s)&4):
            return False
        h,v = u32(bf+4), u32(bf+8)
        if not (h==18 and v==14):
            return False
        if frame >= 20:
            dump('bf-%04d.bin'%frame, bf, 0x3f10)
            dump('context-%04d.bin'%frame, obj, 0x12628)
            record('frame', frame=frame, h=h, v=v, index=u32(obj+0x10d4),
                   mode=u32(obj+0x3d5c), status=u32(obj+0xc))
        return frame >= 120

Param('*af_set_parameters', internal=True)
Update('*af_util_update_output_data', internal=True)
base = int(gdb.parse_and_eval('(unsigned int)af_process')) & ~1
Grid('*0x%x'%(base-0x16790+0x9062), internal=True)
Process('*af_process', internal=True)
