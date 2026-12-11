#!/usr/bin/env python3
"""Read-only SMIA registers with known front power/reset sequencing."""
import pathlib, subprocess, re, json, time
p = pathlib.Path(__file__).resolve().parent / 'front-smia-readonly'; p.mkdir(exist_ok=True)
b = ['adb', '-s', '<SERIAL>']; events=[]; values={}
def a(cmd):
 r=subprocess.run(b+['shell',cmd],capture_output=True,timeout=30)
 out=r.stdout.decode(errors='replace'); events.append({'command':cmd,'rc':r.returncode,'stdout':out,'stderr':r.stderr.decode(errors='replace')})
 (p/'events.json').write_text(json.dumps(events,indent=2))
 if r.returncode: raise RuntimeError(events[-1])
 return out
base='/sys/kernel/debug/talkman-cci-scan/'
def read(reg):
 out=a(f"echo 'r 0 0x10 {reg:#x} 2 2' > {base}i2c && cat {base}i2c")
 line=out.splitlines()[-1]; match=re.search(r'-> (0x[0-9a-f]+) rc=0$',line)
 if not match:raise RuntimeError(line)
 value=int(match.group(1),16);values[f'{reg:04x}']=f'{value:04x}';(p/'register-words.json').write_text(json.dumps(values,indent=2));return value
try:
 a('am force-stop org.lineageos.snap; am force-stop org.lineageos.talkmancameraprobe; stop cameraserver; stop qcamerasvr')
 a(f'echo front > {base}power');time.sleep(.03)
 assert read(0)==0x2140
 assert read(0x16)==0x03bb
 regs=set(range(0,0x1c,2))|set(range(0x100,0x116,2))|{0x136}|set(range(0x300,0x30c,2))|set(range(0x340,0x350,2))|set(range(0x200,0x216,2))|set(range(0x1100,0x1138,2))|set(range(0x1160,0x1178,2))|set(range(0x40,0xc0,2))|set(range(0xc0,0xe0,2))|{0x1000,0x1004,0x1006,0x1008,0x100a}|set(range(0x1080,0x108a,2))|set(range(0x1140,0x114e,2))|set(range(0x1180,0x1190,2))|set(range(0x1700,0x1716,2))
 for index, reg in enumerate(sorted(regs)):
  # The scanner log is PAGE_SIZE and appends every result. Reset it through
  # the normal power cycle before it fills, without issuing an unknown command.
  if index and index % 40 == 0:
   a(f'echo off > {base}power');a(f'echo front > {base}power');time.sleep(.03)
   assert read(0)==0x2140 and read(0x16)==0x03bb
  read(reg)
 (p/'dmesg-tail.txt').write_text(a('dmesg | tail -n 200'))
finally:
 try:a(f'echo off > {base}power')
 finally:a('start qcamerasvr; sleep 2; start cameraserver')
print(json.dumps(values,indent=2))
