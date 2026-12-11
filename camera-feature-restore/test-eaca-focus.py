#!/usr/bin/env python3
"""Three bounded focus commands, using this phone's checksum-verified NVM."""
import datetime, hashlib, json, pathlib, re, subprocess, time
p=pathlib.Path(__file__).resolve().parent/'eaca-focus-byte-readback';p.mkdir(exist_ok=True)
base='/sys/kernel/debug/talkman-cci-scan/';adb=['adb','-s','<SERIAL>'];events=[];report={'positions_requested':[901,1190,901],'physical_optical_focus_verified':False,'moves':[]};held=False
nvm=b''.join((p.parent/'rear-nvm-readonly'/f'page-{i:03d}.bin').read_bytes() for i in range(12))
assert hashlib.sha256(nvm).hexdigest()=='<SHA256>'
def a(cmd):
 r=subprocess.run(adb+['shell',cmd],capture_output=True,timeout=30);v=r.stdout.decode(errors='replace');events.append({'utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'command':cmd,'rc':r.returncode,'stdout':v,'stderr':r.stderr.decode(errors='replace')});(p/'events.json').write_text(json.dumps(events,indent=2))
 if r.returncode:raise RuntimeError(events[-1])
 return v
def reg(r,v=None,sid=0x3e,width=1):
 cmd=f'r 1 {sid:#x} {r:#x} 2 {width}' if v is None else f'w 1 {sid:#x} {r:#x} {v:#x} 2 {width}'
 out=a(f"echo '{cmd}' > {base}i2c && cat {base}i2c");line=out.splitlines()[-1];assert line.endswith(' rc=0'),line
 if v is None:return int(re.search(r'-> (0x[0-9a-f]+)',line).group(1),16)
try:
 a('am force-stop org.lineageos.snap; am force-stop org.lineageos.talkmancameraprobe; stop cameraserver; stop qcamerasvr')
 a(f'echo rear > {base}power');held=True
 assert reg(0,sid=0x10,width=2)==0xeaca and reg(2,sid=0x10,width=2)==0x050a and reg(0,width=2)==0x6500
 report['before']={hex(r):reg(r) for r in [0x520,0x524,0x5f0,0x5f1,0x5f3]}
 reg(0x520,1);started=time.monotonic();ready=0
 for i in range(100):
  ready=reg(0x524)
  if ready or time.monotonic()-started>=1:break
  time.sleep(.001)
 report['ready']=ready;assert ready,'Ready did not arrive; no focus command sent'
 reg(0x5f2,2);a(f"echo 'afdev 0x3e 0x05f0' > {base}ois && cat {base}ois")
 for pos in report['positions_requested']:
  assert 621<=pos<=1481
  assert not(reg(0x5f3)&1),'Companion still busy; stop before a new command'
  out=a(f"echo 'af {pos}' > {base}ois && cat {base}ois")
  line=[s for s in out.splitlines() if s.startswith('af: ')][-1]
  assert 'busy=0x00 ' in line and line.endswith('rc=0'),out
  # The companion's byte-addressed control registers must be read separately,
  # as the stock Windows byte wrapper does. A two-byte burst is not assumed.
  readback=(reg(0x5f0)<<8)|reg(0x5f1);busy=reg(0x5f3)
  report['moves'].append({'position':pos,'kernel_result':line,'target_register_readback':readback,'busy':busy});assert readback==pos and not(busy&1)
  time.sleep(.15)
 report['protocol_test']='PASS'
finally:
 try:
  if held:a(f"echo 'afdev 0 0' > {base}ois; echo off > {base}power")
 finally:a('start qcamerasvr; sleep 2; start cameraserver')
 (p/'result.json').write_text(json.dumps(report,indent=2))
print(json.dumps(report,indent=2))
