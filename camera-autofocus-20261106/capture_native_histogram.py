"""Bounded, read-only ISP44 Bayer histogram capture; no photographs or motor writes."""
import json, os, pathlib, re, signal, subprocess, sys, time

P = pathlib.Path(__file__).resolve().parent
camera = int(sys.argv[1])
assert camera in (0, 1)
D = P / 'private' / ('histogram-rear' if camera == 0 else 'histogram-front')
D.mkdir(mode=0o700, parents=True, exist_ok=True)
ADB = ['adb', '-s', '<SERIAL>']
PORT = '50399'
def adb(*args):
    return subprocess.check_output(ADB + list(args), text=True, timeout=15)

pid = int(adb('shell', 'pidof mm-qcamera-daemon').strip())
boot = adb('shell', 'cat /proc/sys/kernel/random/boot_id').strip()
maps = adb('shell', f'cat /proc/{pid}/maps')
base = int(re.search(r'^([0-9a-f]+)-[^\n]+r-xp 00000000[^\n]+libmmcamera2_isp_modules.so$', maps, re.M)[1],16)
gdbpy = D / 'capture.py'
gdbpy.write_text(f'''import gdb, json, pathlib
D=pathlib.Path({str(D)!r})
inf=gdb.selected_inferior()
count=0
rows=[]
pending=None
def reg(r): return int(gdb.parse_and_eval('$'+r))
def u32(a): return int.from_bytes(inf.read_memory(a,4).tobytes(),'little')
class Entry(gdb.Breakpoint):
 def stop(self):
  global pending
  raw,header=reg('r0'),reg('r1')
  pending=None
  if raw and header and u32(header+0xdc) and u32(header+0xe0)==0x10008:
   pending=(header,u32(header+0xdc))
  return False
class End(gdb.Breakpoint):
 def stop(self):
  global count,pending
  if pending:
   header,p=pending
   count+=1
   if count>=5:
    name='hist-%03d'%count
    (D/(name+'-header.bin')).write_bytes(inf.read_memory(header,0xf0).tobytes())
    # Read the completed heap result. Hardware ION mappings are deliberately
    # never read through ptrace (some cannot be accessed that way).
    (D/(name+'.bin')).write_bytes(b''.join(inf.read_memory(p+c*0x4000,1024).tobytes() for c in range(4)))
    rows.append(dict(sequence=count,bins=u32(p+0x10000),camera={camera}))
    (D/'frames.json').write_text(json.dumps(rows,indent=2)+'\\n')
   pending=None
  return count>=20
Entry('*isp_pipeline44_parser_bhist_stats',internal=True)
End('*isp_pipeline44_parser_bhist_stats+0xf0',internal=True)
''')
gdbfile = D / 'capture.gdb'
gdbfile.write_text(f'''set pagination off
set confirm off
set print thread-events off
set auto-solib-add off
set debuginfod enabled off
set sysroot /nonexistent
set architecture arm
set arm force-mode thumb
target remote 127.0.0.1:{PORT}
add-symbol-file {P.parent / 'android/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera2_isp_modules.so'} -o 0x{base:x}
source {gdbpy}
echo HISTOGRAM_CAPTURE_READY\\n
continue
detach
quit
''')
server = dbg = None
serverlog=(D/'gdbserver.log').open('w')
gdblog=(D/'gdb.log').open('w')
try:
    adb('shell','am force-stop org.lineageos.lumiacameracheck')
    adb('forward',f'tcp:{PORT}',f'tcp:{PORT}')
    server=subprocess.Popen(ADB+['shell','exec','gdbserver','--attach',f'127.0.0.1:{PORT}',str(pid)],stdout=serverlog,stderr=subprocess.STDOUT)
    for _ in range(50):
        if 'Listening on port' in (D/'gdbserver.log').read_text(): break
        if server.poll() is not None: raise RuntimeError('gdbserver exited')
        time.sleep(.1)
    else: raise RuntimeError('no debugger listener')
    dbg=subprocess.Popen(['gdb','--batch','-x',str(gdbfile)],stdout=gdblog,stderr=subprocess.STDOUT,start_new_session=True)
    for _ in range(70):
        if 'HISTOGRAM_CAPTURE_READY' in (D/'gdb.log').read_text(): break
        if dbg.poll() is not None: raise RuntimeError('gdb exited early')
        time.sleep(.1)
    else: raise RuntimeError('debugger not ready')
    adb('shell','input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
    adb('shell',f'am start -n org.lineageos.lumiacameracheck/.LensCheckActivity --ei camera {camera} --es steps read,read,read,read,read --es preview 640x480 --ez buffers true')
    dbg.wait(timeout=15)
    if not (D/'frames.json').exists(): raise RuntimeError('no Bayer histogram captured')
finally:
    if dbg is not None and dbg.poll() is None:
        os.killpg(dbg.pid,signal.SIGINT)
        dbg.wait(timeout=5)
    tracer=int(re.search(r'^TracerPid:\s+(\d+)',adb('shell',f'cat /proc/{pid}/status'),re.M)[1])
    if tracer: raise RuntimeError(f'debugger still attached: {tracer}')
    adb('shell','am force-stop org.lineageos.lumiacameracheck')
    adb('forward','--remove',f'tcp:{PORT}')
    if server is not None:
        try: server.wait(timeout=3)
        except subprocess.TimeoutExpired:
            server.terminate();server.wait(timeout=3)
    serverlog.close();gdblog.close()
    result=dict(camera=camera,boot_before=boot,boot_after=adb('shell','cat /proc/sys/kernel/random/boot_id').strip(),daemon_before=pid,daemon_after=adb('shell','pidof mm-qcamera-daemon').strip(),tracer_after=tracer,modified_sensor_settings=False,photographs_saved=False)
    (D/'capture-state.json').write_text(json.dumps(result,indent=2)+'\n')
print((D/'gdb.log').read_text()[-1500:])
