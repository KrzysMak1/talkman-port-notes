"""Read one real AF input through a bounded, localhost-only debugger session.

No change to AF outputs, camera binaries, calibration, or user photographs.
The breakpoint detaches immediately after copying its bounded input buffers.
"""
import json, os, pathlib, re, signal, subprocess, time, sys

P = pathlib.Path(__file__).resolve().parent
PRIVATE = P / 'private'
PRIVATE.mkdir(mode=0o700, exist_ok=True)
ADB = ['adb', '-s', '<SERIAL>']
PORT = '50399'

def adb(*args, **kw):
    return subprocess.run(ADB + list(args), check=True, timeout=15,
                          text=True, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, **kw).stdout

pid = int(adb('shell', 'pidof mm-qcamera-daemon').strip())
boot = adb('shell', 'cat /proc/sys/kernel/random/boot_id').strip()
maps = adb('shell', f'cat /proc/{pid}/maps')
base = int(re.search(r'^([0-9a-f]+)-[^\n]+r-xp 00000000[^\n]+libmmcamera2_q3a_core.so$', maps, re.M)[1], 16)
lib = P.parent / 'android/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera2_q3a_core.so'
grid_trial = '--grid18x14' in sys.argv
trace_trial = '--trace' in sys.argv
grid_commands = '''break *af_util_update_output_data
condition 2 $r1 == 0x100 && $r2 != 0
commands 2
silent
printf "SESSION_GRID_CONFIG old=%ux%u new=18x14\\n", *(unsigned int*)($r2+0xec), *(unsigned int*)($r2+0xf0)
set *(unsigned int*)($r2+0xec) = 18
set *(unsigned int*)($r2+0xf0) = 14
continue
end
break *af_get_parameters
commands 3
silent
printf "GET_AF type=%u\\n", *(unsigned int*)$r0
continue
end
break *0x{get_config_return:x}
commands 4
silent
printf "SESSION_GRID_GET old=%ux%u new=18x14\\n", *(unsigned int*)($r4+0xf0), *(unsigned int*)($r4+0xf4)
set *(unsigned int*)($r4+0xf0) = 18
set *(unsigned int*)($r4+0xf4) = 14
continue
end
break *0x{adjust_roi_return:x}
commands 5
silent
printf "SESSION_GRID_ADJUST old=%ux%u new=18x14\\n", *(unsigned int*)($r4+0x3d04), *(unsigned int*)($r4+0x3d08)
set *(unsigned int*)($r4+0x3d04) = 18
set *(unsigned int*)($r4+0x3d08) = 14
continue
end
'''.format(get_config_return=base+0x1ad1e, adjust_roi_return=base+0x9062) if grid_trial else ''
gdbfile = PRIVATE / 'capture.gdb'
gdbfile.write_text(f'''set pagination off
set confirm off
set print thread-events off
set auto-solib-add off
set debuginfod enabled off
set sysroot /nonexistent
set architecture arm
target remote 127.0.0.1:{PORT}
add-symbol-file {lib} -o 0x{base:x}
break *af_process
condition 1 $r0 != 0 && $r2 != 0 && (*(unsigned int*)$r0 & 4) && *(unsigned int*)($r0+4) >= 20 && *(unsigned int*)($r0+0x14) != 0
commands 1
silent
set $bf = *(unsigned int*)($r0+0x14)
set $h = *(unsigned int*)($bf+4)
set $v = *(unsigned int*)($bf+8)
if $h >= 1 && $h <= 18 && $v >= 1 && $v <= 14
printf "AF_SNAPSHOT frame=%u grid=%ux%u index=%u mode=%u\\n", *(unsigned int*)($r0+4), $h, $v, *(unsigned int*)($r2+0x10d4), *(unsigned int*)($r2+0x3d5c)
dump binary memory {PRIVATE / 'native-bf-frame.bin'} $bf $bf+0x3f10
dump binary memory {PRIVATE / 'native-af-header.bin'} $r0 $r0+0x18
dump binary memory {PRIVATE / 'native-af-context.bin'} $r2 $r2+0x12628
disable 1
detach
quit
end
continue
end
{grid_commands}echo AF_SNAPSHOT_READY\\n
continue
detach
quit
''')
if trace_trial:
    text = gdbfile.read_text()
    text = text[:text.index('break *af_process')] + f'''source {P / 'trace_native_af_gdb.py'}
echo AF_SNAPSHOT_READY\\n
continue
detach
quit
'''
    gdbfile.write_text(text)
serverlog = (PRIVATE / 'gdbserver.log').open('w')
gdblog = (PRIVATE / 'gdb.log').open('w')
server = dbg = None
try:
    adb('forward', f'tcp:{PORT}', f'tcp:{PORT}')
    server = subprocess.Popen(ADB + ['shell', 'exec', 'gdbserver', '--attach',
                              f'127.0.0.1:{PORT}', str(pid)], stdout=serverlog,
                              stderr=subprocess.STDOUT)
    for _ in range(50):
        if 'Listening on port' in (PRIVATE / 'gdbserver.log').read_text():
            break
        if server.poll() is not None:
            raise RuntimeError('gdbserver exited before listening')
        time.sleep(.1)
    else:
        raise RuntimeError('gdbserver not listening after five seconds')
    dbg = subprocess.Popen(['gdb', '--batch', '-x', str(gdbfile)], stdout=gdblog,
                           stderr=subprocess.STDOUT, start_new_session=True)
    for _ in range(70):
        if 'AF_SNAPSHOT_READY' in (PRIVATE / 'gdb.log').read_text():
            break
        if dbg.poll() is not None:
            raise RuntimeError('debugger exited before ready')
        time.sleep(.1)
    else:
        raise RuntimeError('debugger not ready after seven seconds')
    adb('shell', 'input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
    steps = 'read,af,read,read,read,read,read,read' if trace_trial else 'read,read,read'
    adb('shell', f'am start -n org.lineageos.lumiacameracheck/.LensCheckActivity --ei camera 0 --es steps {steps} --es preview 640x480 --ez buffers true')
    dbg.wait(timeout=16 if trace_trial else 12)
    if dbg.returncode and not ('Detaching from process' in (PRIVATE / 'gdbserver.log').read_text()
                              and (PRIVATE / 'native-bf-frame.bin').exists()):
        raise RuntimeError(f'debugger exited {dbg.returncode}')
    if not (PRIVATE / 'native-bf-frame.bin').exists():
        raise RuntimeError('no valid BF snapshot')
finally:
    if dbg is not None and dbg.poll() is None:
        os.killpg(dbg.pid, signal.SIGINT)
        try:
            dbg.wait(timeout=5)
        except subprocess.TimeoutExpired:
            raise RuntimeError('debugger failed to detach; inspect tracer before further actions')
    # gdbserver exits after a successful detach. Never kill a still-attached server.
    status = adb('shell', f'cat /proc/{pid}/status')
    tracer = int(re.search(r'^TracerPid:\s+(\d+)', status, re.M)[1])
    if tracer:
        raise RuntimeError(f'camera daemon still traced by {tracer}; needs explicit detach')
    adb('shell', 'am force-stop org.lineageos.lumiacameracheck')
    adb('forward', '--remove', f'tcp:{PORT}')
    if server is not None:
        try:
            server.wait(timeout=3)
        except subprocess.TimeoutExpired:
            server.terminate()
            server.wait(timeout=3)
    serverlog.close()
    gdblog.close()
    result = {'boot_before': boot,
              'boot_after': adb('shell', 'cat /proc/sys/kernel/random/boot_id').strip(),
              'daemon_before': pid,
              'daemon_after': int(adb('shell', 'pidof mm-qcamera-daemon').strip()),
              'tracer_after': tracer, 'vendor_library_base': hex(base),
              'session_only_grid_trial': grid_trial or trace_trial, 'trace': trace_trial}
    (P / 'native-af-snapshot-state.json').write_text(json.dumps(result, indent=2)+'\n')
print((PRIVATE / 'gdb.log').read_text()[-2500:])
