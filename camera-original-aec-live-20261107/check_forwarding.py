import pathlib,sys,subprocess,json
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];sys.path[:0]=[str(R/'work/image-tuning-port-20261031/pythonlib'),str(R/'work/windows-rear-camera-20261030/pythonlib')];from elftools.elf.elffile import ELFFile
A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-original-aec-live-20261107';core=P/'candidate/libmmcamera2_q3a_core.so'
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=30).strip()
with core.open('rb')as f:
 e=ELFFile(f);syms=e.get_section_by_name('.dynsym');got=next(r['r_offset']for r in e.get_section_by_name('.rel.plt').iter_relocations()if syms.get_symbol(r['r_info_sym']).name in ['ais_adapter_cmd','talkman_ais_cmd'])
sh('mkdir -p '+remote)
for p,name in [(core,'libmmcamera2_q3a_core.so'),(R/'work/android/out/target/product/talkman/vendor/lib/libtalkman_windows_af.so','libtalkman_windows_af.so'),(P/'test_ais_forward','test_ais_forward')]:subprocess.run(A+['push',str(p),remote+'/'+name],check=True,capture_output=True)
sh('chmod 0755 '+remote+'/test_ais_forward')
log=sh('LD_LIBRARY_PATH='+remote+':/vendor/lib:/system/lib LD_PRELOAD=/system/lib/libsensor.so '+remote+'/test_ais_forward '+remote+'/libmmcamera2_q3a_core.so '+hex(got));print(log)
(P/'ais-forwarding.json').write_text(json.dumps(dict(status='PASS',core_AIS_GOT=hex(got),private_test_only=True,production_installed=False,hardware_access=False),indent=2)+'\n')
