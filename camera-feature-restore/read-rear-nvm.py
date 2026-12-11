#!/usr/bin/env python3
"""Read first four factory NVM pages using sensor DTI read mode, never program."""
import json,pathlib,re,subprocess,time
p=pathlib.Path(__file__).resolve().parent/'rear-nvm-readonly';p.mkdir(exist_ok=True)
b=['adb','-s','<SERIAL>'];base='/sys/kernel/debug/talkman-cci-scan/';events=[];pages=[];held=False
def a(cmd):
 r=subprocess.run(b+['shell',cmd],capture_output=True,timeout=30);out=r.stdout.decode(errors='replace')
 events.append({'command':cmd,'rc':r.returncode,'stdout':out,'stderr':r.stderr.decode(errors='replace')});(p/'events.json').write_text(json.dumps(events,indent=2))
 if r.returncode:raise RuntimeError(events[-1])
 return out
try:
 a('am force-stop org.lineageos.snap; am force-stop org.lineageos.talkmancameraprobe; stop cameraserver; stop qcamerasvr')
 a(f'echo rear > {base}power');held=True
 for reg,expected in [(0,0xeaca),(2,0x050a)]:
  out=a(f"echo 'r 1 0x10 {reg} 2 2' > {base}i2c && cat {base}i2c")
  assert f'-> 0x{expected:04x} rc=0' in out.splitlines()[-1],out
 # Windows' checksum-address header resolves to 727, requiring 12 pages;
 # read exactly that bounded factory region (768 bytes), never program it.
 for page in range(12):
  out=a(f"echo 'nvm {page}' > {base}ois && cat {base}ois")
  assert f'nvm page {page} rc=0:' in out,out
  lines=out.split(':',1)[1];raw=bytes.fromhex(lines);assert len(raw)==64
  (p/f'page-{page:03d}.bin').write_bytes(raw);pages.append({'page':page,'hex':raw.hex()})
 (p/'pages.json').write_text(json.dumps(pages,indent=2))
finally:
 try:
  if held:a(f"echo 'w 1 0x10 0x0a00 0 2 1' > {base}i2c; echo off > {base}power")
 finally:a('start qcamerasvr; sleep 2; start cameraserver')
print(json.dumps(pages,indent=2))
