"""Verify installed ARM modules, gates and the one required F4 policy change."""
from pathlib import Path
stage=Path(__file__).resolve().parents[1]
work=stage.parents[3]
device=work/'android-19/device/msft/talkman'
base=Path('android-19/out/target/product/talkman/vendor')
output=work/base
for lib,prop,tag in [('libtalkman_windows_gamma','bpc44','RE16_BPC44_IOCTL'),
                     ('hw/camera.msm8992','clarity','RE16_CLARITY')]:
    binary=(output/'lib'/(lib+'.so')).read_bytes()
    assert binary[:5]==b'\x7fELF\1' and binary[18:20]==b'\x28\x00'
    key='persist.vendor.camera.talkman.re16.'+prop
    assert key.encode() in binary and tag.encode() in binary
    for name in ['system.prop','vendor.prop']:
        assert key not in (device/name).read_text()
    if prop=='clarity':
        assert b'libGLESv3.so' in binary and b'76.0/256.0' in binary
rel=Path('etc/selinux/vendor_sepolicy.cil')
old=(stage/'orig'/base/rel).read_text().splitlines()
new=(output/rel).read_text().splitlines()
rule='(allow cameraserver_32_0 gpu_device_32_0 (chr_file (ioctl read write getattr lock append map open watch watch_reads)))'
assert new.count(rule)==1 and [x for x in new if x!=rule]==old
print('PASS ARM32 F4, gates default off, only cameraserver KGSL added')
