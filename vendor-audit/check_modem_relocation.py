#!/usr/bin/env python3
import pathlib,json,hashlib,re,subprocess,tempfile,shutil,os,difflib
WORK=pathlib.Path(__file__).resolve().parents[1]
A=WORK/'android';V=A/'vendor/msft/talkman';D=A/'device/msft/talkman';R=WORK/'vendor-audit'
old=json.loads((R/'vendor-overflow-before/vendor-provenance.json').read_text());new=json.loads((R/'vendor-provenance.json').read_text())
oldrows={x['destination']:x for x in old['files']};newrows={x['destination']:x for x in new['files']}
names=(V/'modem-firmware-files.txt').read_text().splitlines();assert len(names)==len(set(names))==19
changed=[]
for dest,row in newrows.items():
 assert row['vendor_source']==oldrows[dest]['vendor_source']
 assert row['sha256']==oldrows[dest]['sha256']
 p=V/'proprietary'/row['vendor_source'];assert hashlib.sha256(p.read_bytes()).hexdigest()==row['sha256']
 if row!=oldrows[dest]:
  keys={k for k in row if row.get(k)!=oldrows[dest].get(k)}
  assert keys=={'storage_destination','runtime_symlink'},(dest,keys)
  assert dest=='vendor/firmware/'+pathlib.Path(dest).name and pathlib.Path(dest).name in names
  assert row['storage_destination']=='system/etc/firmware/talkman/'+pathlib.Path(dest).name
  assert row['runtime_symlink']=='/'+row['storage_destination']
  changed.append(dest)
assert len(changed)==19
assert new['modules']==old['modules']
# Exercise actual extractor code in isolated fixtures; a no-op final setup script
# isolates extraction behavior. The real source validator is run separately.
script=D/'extract-files.sh';fixture=pathlib.Path(tempfile.mkdtemp(prefix='extractor-fixtures-',dir=R))
results=[]
for mode in ['new-storage','system-as-root','old-vendor','absolute-host-escape','relative-host-escape','adb-new','adb-old']:
 root=fixture/mode;device=root/'android/device/msft/talkman';vendor=root/'android/vendor/msft/talkman';device.mkdir(parents=True,exist_ok=True);vendor.mkdir(parents=True,exist_ok=True)
 shutil.copyfile(script,device/'extract-files.sh');(device/'proprietary-files.txt').write_text(''.join('vendor/firmware/'+n+'\n' for n in names));(device/'setup-makefiles.sh').write_text('#!/bin/bash\nexit 0\n');(device/'setup-makefiles.sh').chmod(0o755)
 dump=root/'dump';dump.mkdir(exist_ok=True);outside=root/'outside-secret';outside.write_bytes(b'HOST SECRET MUST NOT BE COPIED')
 for n in names:
  if mode=='new-storage':
   p=dump/'system/etc/firmware/talkman'/n;p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(('new:'+n).encode());p=dump/'vendor/firmware'/n;p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(('old:'+n).encode())
  elif mode=='system-as-root':
   p=dump/'system/system/etc/firmware/talkman'/n;p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(('new:'+n).encode());p=dump/'vendor/firmware'/n;p.parent.mkdir(parents=True,exist_ok=True);p.symlink_to('/system/etc/firmware/talkman/'+n)
  elif mode=='old-vendor':
   p=dump/'vendor/firmware'/n;p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(('old:'+n).encode())
  elif mode.endswith('host-escape'):
   p=dump/'vendor/firmware'/n;p.parent.mkdir(parents=True,exist_ok=True);p.symlink_to(str(outside.resolve()) if mode.startswith('absolute') else '../../../../outside-secret')
 env=dict(os.environ)
 if mode.startswith('adb-'):
  mock=root/'mockbin';mock.mkdir(exist_ok=True);log=root/'adb-calls.jsonl';log.write_text('');cmd=mock/'adb';cmd.write_text('''#!/usr/bin/env python3
import os,sys,json,pathlib
assert sys.argv[1]=='pull', 'Only read-only adb pull is permitted in this test'
remote=sys.argv[2];name=pathlib.Path(remote).name
with open(os.environ['TALKMAN_TEST_ADB_LOG'],'a') as f:f.write(json.dumps(sys.argv[1:])+"\\n")
expected='/system/etc/firmware/talkman/' if os.environ['TALKMAN_TEST_MODE']=='adb-new' else '/vendor/firmware/'
if not remote.startswith(expected):sys.exit(1)
pathlib.Path(sys.argv[3]).write_bytes((('new:' if 'system' in expected else 'old:')+name).encode())
''');cmd.chmod(0o755);env.update(PATH=str(mock.resolve())+':'+env['PATH'],TALKMAN_TEST_ADB_LOG=str(log.resolve()),TALKMAN_TEST_MODE=mode);args=['bash',str((device/'extract-files.sh').resolve())]
 else:args=['bash',str((device/'extract-files.sh').resolve()),str(dump.resolve())]
 proc=subprocess.run(args,env=env,text=True,capture_output=True)
 if mode.endswith('host-escape'):
  assert proc.returncode==1,(mode,proc.stderr)
  assert not any((vendor/'proprietary').rglob('modem.*'))
 else:
  assert proc.returncode==0,(mode,proc.stderr)
  prefix='old:' if mode in ['old-vendor','adb-old'] else 'new:'
  for n in names:assert (vendor/'proprietary/vendor/firmware'/n).read_bytes()==(prefix+n).encode()
 if mode.startswith('adb-'):
  calls=[json.loads(s) for s in log.read_text().splitlines()]
  for n in names:
   attempts=[c[1] for c in calls if pathlib.Path(c[1]).name==n]
   assert attempts[0]=='/system/etc/firmware/talkman/'+n
   if mode=='adb-old':assert attempts[-1]=='/vendor/firmware/'+n
 results.append({'case':mode,'exit':proc.returncode,'validated':True,'phone_access':'none; local mock adb only'})
# Expand the actual Android.mk against the actual standard AOSP macro, with
# module includes neutralized, to inspect all nineteen concrete Make rules.
text=(A/'build/make/core/definitions.mk').read_text();chunks=[]
for macro in ['symlink-file','_symlink-file']:
 match=re.search(r'^define '+re.escape(macro)+r'\n.*?^endef$',text,re.M|re.S);assert match;chunks.append(match.group(0))
include_fixture=R/'prebuilt-harness-include.mk';include_fixture.write_text('LOCAL_PATH := /changed/by/BUILD_PREBUILT\n')
harness=R/'modem-symlink-make-harness.mk';harness.write_text('all:\n\t@:\nTARGET_DEVICE := talkman\nTARGET_OUT := /test/product/system\nTARGET_OUT_VENDOR := /test/product/vendor\nCLEAR_VARS := /dev/null\nALL_DEFAULT_INSTALLED_MODULES :=\nBUILD_PREBUILT := '+str(include_fixture.resolve())+'\nmy-dir = '+str(V.resolve())+'\n'+'\n'.join(chunks)+'\ninclude '+str((V/'Android.mk').resolve())+'\n')
proc=subprocess.run(['make','--no-print-directory','-np','-f',str(harness),'all'],text=True,capture_output=True);assert proc.returncode==0,proc.stderr
make_rows=[]
for n in names:
 target='/test/product/vendor/firmware/'+n;prereq='/test/product/system/etc/firmware/talkman/'+n
 assert target+': '+prereq in proc.stdout
 make_rows.append({'target':target,'explicit_prerequisite':prereq,'runtime_target':'/system/etc/firmware/talkman/'+n})
line=next(l for l in proc.stdout.splitlines() if l.startswith('ALL_DEFAULT_INSTALLED_MODULES =') or l.startswith('ALL_DEFAULT_INSTALLED_MODULES :='));assert set(line.split('=',1)[1].split())=={x['target'] for x in make_rows}
report={'logical_destinations':len(newrows),'payload_source_and_sha_changes':0,'relocated_files':len(changed),'relocated_payload_bytes':sum(newrows[p]['size'] for p in changed),'relocated_4k_block_bytes':sum((newrows[p]['size']+4095)//4096*4096 for p in changed),'extractor_cases':results,'concrete_make_rules':make_rows,'scope':'No phone access, no staging writes, no source outside the assigned generator/vendor/extractor/setup files.'}
(R/'modem-relocation-validation.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k not in ['extractor_cases','concrete_make_rules']},indent=2));print('Extractor cases',len(results),'Make aliases',len(make_rows))
