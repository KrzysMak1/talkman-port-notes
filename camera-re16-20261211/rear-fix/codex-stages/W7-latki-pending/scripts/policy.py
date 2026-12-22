"""Run inside run-ubuntu, under the Android lock. Keep W1 out/ intact."""
import subprocess as sp
from pathlib import Path
import os
stage=Path(__file__).resolve().parents[1]
dst=stage/'build/policy'
dst.mkdir(exist_ok=True)
os.environ['PATH']=str(Path.cwd()/'prebuilts/build-tools/path/linux-x86')+':'+os.environ['PATH']
ninja='prebuilts/build-tools/linux-x86/bin/ninja'
prod='out/target/product/talkman/'
vend=prod+'vendor/etc/selinux/'
files=['vendor_mac_permissions.xml','vendor_seapp_contexts','precompiled_sepolicy','vendor_sepolicy.cil']
lines=sp.check_output([ninja,'-f','out/combined-lineage_talkman.ninja','-t','commands',*[vend+x for x in files]],text=True).splitlines()
def edge(key):
    found=[x for x in lines if key in x and 'meta_lic' not in x and 'meta_module' not in x]
    assert len(found)==1,(key,len(found))
    return found[0]
src='device/msft/talkman/sepolicy/'
# The frozen Kati graph predates the two new files. Extend only their input lists.
conf=edge('> '+prod+'obj/ETC/vendor_sepolicy.cil_intermediates/vendor_policy.conf )')
mac=edge('bin/insertkeys.py -t userdebug')
if src+'lumia_camera_app.te' not in conf:
    conf=conf.replace(src+'mediacodec.te',src+'lumia_camera_app.te '+src+'mediacodec.te')
if src+'mac_permissions.xml' not in mac:
    mac=mac.replace('system/sepolicy/reqd_mask/mac_permissions.xml',src+'mac_permissions.xml system/sepolicy/reqd_mask/mac_permissions.xml')
assert src+'lumia_camera_app.te' in conf and src+'mac_permissions.xml' in mac
cmds=[edge('> '+prod+'obj/ETC/vendor_mac_permissions.xml_intermediates/vendor_keys.tmp'),mac,
      conf,edge('bin/build_sepolicy -a out/host/linux-x86/bin build_cil'),
      edge('bin/sepolicy-analyze '+prod+'obj/ETC/sepolicy_intermediates/sepolicy.tmp permissive'),
      edge('bin/checkseapp -p '+prod+'obj/ETC/sepolicy_intermediates/sepolicy -o '+prod+'obj/ETC/vendor_seapp'),
      edge('-o '+prod+'obj/ETC/precompiled_sepolicy_intermediates/precompiled_sepolicy -f'),
      *[edge('(rm -f '+vend+x+' )') for x in files]]
with (dst/'w7.ninja').open('w') as f:
    print('builddir =',dst,file=f)
    prev=''
    for i,cmd in enumerate(cmds):
        for name in files+['sepolicy']:
            sub=name+'_intermediates/'
            (dst/sub).mkdir(exist_ok=True)
            cmd=cmd.replace(prod+'obj/ETC/'+sub,str(dst/sub)+'/')
        cmd=cmd.replace(vend,str(dst)+'/')
        # Phony targets force a clean replay on every call.
        print(f'rule cmd{i}\n  command = '+cmd.replace('$','$$')+f'\nbuild w7_{i}: cmd{i} {prev}',file=f)
        prev=f'w7_{i}'
sp.run([ninja,'-f',str(dst/'w7.ninja'),'-j1'],check=True)
