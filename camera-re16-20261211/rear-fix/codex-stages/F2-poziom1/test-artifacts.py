"""Verify F2 installed files, including the policy delta relative to E8."""
from pathlib import Path
import hashlib, subprocess

here = Path(__file__).resolve().parent
work = here.parents[3]
vendor = Path('android-19/out/target/product/talkman/vendor')
output = work/vendor
baseline = here/'orig'/vendor/'etc/selinux'
e8 = here.parent/'E8-hw-jpeg/deploy/new/vendor/etc/selinux'
for name in ['precompiled_sepolicy','vendor_sepolicy.cil']:
    assert (baseline/name).read_bytes() == (e8/name).read_bytes(), name
old = (baseline/'vendor_sepolicy.cil').read_text().splitlines()
new = (output/'etc/selinux/vendor_sepolicy.cil').read_text().splitlines()
key = 'vendor_talkman_camera_stream_prop'
for domain in ('camera','vendor_init_32_0'):
    assert f'(allow {domain} {key} (property_service (set)))' in new
# The set_prop macro repeats existing property-service socket permissions.
def normalize(lines):
    return {line.replace(' '+key,'') if line.startswith('(typeattributeset ') else line
            for line in lines if line.startswith('(typeattributeset ') or key not in line}
assert normalize(old)==normalize(new)
contexts = (output/'etc/selinux/vendor_property_contexts').read_text()
entry, = [line for line in contexts.splitlines() if key in line]
assert [line for line in contexts.splitlines() if line != entry]==(baseline/'vendor_property_contexts').read_text().splitlines()
assert entry.split()==['vendor.camera.talkman.streaming',f'u:object_r:{key}:s0','exact','bool']
rc=output/'etc/init/hw/init.talkman.camera.rc'
assert rc.read_bytes()==(work/'android-19/device/msft/talkman/rootdir/etc/init.talkman.camera.rc').read_bytes()
subprocess.run([work/'android-19/out/host/linux-x86/bin/host_init_verifier','--property-contexts='+str(output/'etc/selinux/vendor_property_contexts'),rc],check=True)
print('PASS E8 policy baseline, only new stream property, installed init')
for file, terms in [
    ('lib/libtalkman_windows_af.so',['winstartdrop']),
    ('lib/libtalkman_windows_awb.so',['winstartdrop','re16.camcpu','RE16_CAMCPU','vendor.camera.talkman.streaming']),
    ('lib/libtalkman_windows_lsc.so',['winstartdrop']),
    ('bin/talkman-stock-awbd',['winstartdrop','re16.aecawbctl','source=Run3A']),
    ('etc/init/hw/init.talkman.camera.rc',['talkman-camera/tasks']),
    ('etc/selinux/vendor_property_contexts',['vendor.camera.talkman.streaming']),
    ('etc/selinux/vendor_sepolicy.cil',[key]),
    ('etc/selinux/precompiled_sepolicy',[key])]:
    data=(output/file).read_bytes()
    if file.startswith(('bin/','lib/')):
        assert data[:5]==b'\x7fELF\1' and data[18:20]==b'\x28\x00'
    assert all(t.encode() in data for t in terms),file
    print(hashlib.sha256(data).hexdigest(), ' vendor/'+file,sep=' ')
