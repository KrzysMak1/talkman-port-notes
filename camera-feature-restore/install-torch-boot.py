#!/usr/bin/env python3
"""Install only boot on the identified talkman; preserve and verify readback."""
import argparse,hashlib,json,pathlib,subprocess,time
ap=argparse.ArgumentParser();ap.add_argument('--image');ap.add_argument('--expected-sha256',default='3955fab5f27ee17278d78a2ab0cd3fdf628d4600e4408d1ba99a1b6a427ed6be');ap.add_argument('--outdir');ap.add_argument('--before-image',default='$PROJECT/archiwum/aparat/wyniki/camera-fix-20261027/boot.img');args=ap.parse_args()
p=pathlib.Path(args.outdir) if args.outdir else pathlib.Path(__file__).resolve().parent/'torch-manual-candidate';p.mkdir(exist_ok=True,parents=True);adb=['adb','-s','<SERIAL>'];fb=['fastboot','-s','<SERIAL>'];events=[]
image=pathlib.Path(args.image) if args.image else p/'boot.img';expected=args.expected_sha256
assert hashlib.sha256(image.read_bytes()).hexdigest()==expected
def run(args,timeout=40):
 r=subprocess.run(args,capture_output=True,timeout=timeout);events.append({'args':args,'rc':r.returncode,'output':(r.stdout+r.stderr).decode(errors='replace')})
 (p/'install-events.json').write_text(json.dumps(events,indent=2))
 if r.returncode:raise RuntimeError(events[-1])
 return r.stdout+r.stderr
assert run(adb+['shell','getprop ro.product.device']).strip()==b'talkman'
assert b'uid=0' in run(adb+['shell','id'])
assert run(adb+['shell','blockdev --getsize64 /dev/block/mmcblk0p37']).strip()==b'35651584'
old=subprocess.run(adb+['exec-out','cat /dev/block/mmcblk0p37'],capture_output=True,timeout=60)
assert old.returncode==0 and len(old.stdout)==35651584
oldimg=pathlib.Path(args.before_image).read_bytes()
assert old.stdout[:len(oldimg)]==oldimg
(p/'before-boot-partition.img').write_bytes(old.stdout)
run(adb+['shell','am force-stop org.lineageos.snap; am force-stop org.lineageos.talkmancameraprobe; sync'])
run(adb+['reboot','bootloader'])
for i in range(40):
 d=subprocess.run(['fastboot','devices'],capture_output=True,timeout=5).stdout
 if b'<SERIAL>' in d:break
 time.sleep(.5)
else:raise RuntimeError('Expected phone did not enter fastboot; no partition written')
assert b'lk1st-msm8992' in run(fb+['getvar','product'])
size=run(fb+['getvar','partition-size:boot'])
assert b'2200000' in size.lower(),size
run(fb+['flash','boot',str(image)],timeout=60)
run(fb+['reboot'])
print('Boot written; waiting for normal Android startup',flush=True)
for i in range(90):
 r=subprocess.run(adb+['shell','getprop sys.boot_completed'],capture_output=True,timeout=5)
 if r.returncode==0 and r.stdout.strip()==b'1':break
 time.sleep(1)
else:raise RuntimeError('Android boot completion not observed; preserved old boot is available')
readback=subprocess.run(adb+['exec-out','cat /dev/block/mmcblk0p37'],capture_output=True,timeout=60)
assert readback.returncode==0 and len(readback.stdout)==35651584
assert readback.stdout[:image.stat().st_size]==image.read_bytes()
(p/'readback.json').write_text(json.dumps({'status':'PASS','boot_partition_bytes':len(readback.stdout),'image_prefix_sha256':expected,'whole_partition_sha256':hashlib.sha256(readback.stdout).hexdigest(),'preserved_before_whole_partition_sha256':hashlib.sha256(old.stdout).hexdigest(),'written_partition':'boot','userdata_partition_flashed':False},indent=2))
(p/'early-dmesg.txt').write_bytes(run(adb+['shell','dmesg']))
(p/'boot-state.txt').write_bytes(run(adb+['shell','uname -a; cat /proc/uptime; getprop sys.boot_completed; ls -l /sys/class/leds/led:flash_torch; cat /sys/class/power_supply/battery/temp; dumpsys media.camera']))
print('PASS: Android boot completed and exact boot readback verified',flush=True)
