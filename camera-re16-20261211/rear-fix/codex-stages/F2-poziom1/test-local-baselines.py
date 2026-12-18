"""Supplemental E7/E8 comparisons without historical deployment trees."""
from pathlib import Path
import tempfile, hashlib, subprocess
stage=Path(__file__).resolve().parent
work=stage.parents[3]
e7=stage.parent/'E7-full-flash'
deploy=stage.parent/'E8-hw-jpeg/deploy'
out=work/'android-19/out'
boot=out/'target/product/talkman/boot.img'
assert hashlib.sha256(boot.read_bytes()).hexdigest()=='<SHA>'
with tempfile.TemporaryDirectory() as tmp:
    def unpack(img, name):
        s=subprocess.check_output([out/'host/linux-x86/bin/unpack_bootimg','--boot_img',img,'--out',Path(tmp)/name])
        return [line for line in s.splitlines() if b'kernel_size' not in line]
    assert unpack(boot,'main')==unpack(e7/'boot-hill-full.img','hill')
    assert (Path(tmp)/'main/ramdisk').read_bytes()==(Path(tmp)/'hill/ramdisk').read_bytes()
    assert (Path(tmp)/'hill/kernel').read_bytes()==(e7/'build/kernel-hill/arch/arm64/boot/Image.gz-dtb').read_bytes()
print('PASS E7 local boot SHA, kernel, ramdisk and parameters')
def policy(folder):
    return (deploy/folder/'vendor/etc/selinux/vendor_sepolicy.cil').read_text().splitlines()
old,new=policy('phone-backup'),policy('new')
delta=['(allow camera vendor_file_32_0 (file (execute_no_trans)))',
       '(allow camera vendor_file_32_0 (file (entrypoint)))',
       '(allow camera untrusted_app_32_0 (fd (use)))',
       '(allow camera appdomain_tmpfs_32_0 (file (read write getattr setattr map)))']
assert [x for x in new if x not in delta]==old
assert [x for x in new if x in delta]==delta
print('PASS E8 phone-backup to E8 new: four exact additions')
