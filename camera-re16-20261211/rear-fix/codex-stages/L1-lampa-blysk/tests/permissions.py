"""Run real setup in a disposable filesystem. Leave the host /sys and /dev untouched."""
from pathlib import Path
import tempfile,subprocess,sys
source=Path(sys.argv[1]).read_text()
with tempfile.TemporaryDirectory() as td:
    root=Path(td)
    m=root/'sys/module/msm_flash/parameters';m.mkdir(parents=True)
    h=root/'sys/module/hill/parameters';h.mkdir(parents=True)
    (root/'dev').mkdir()
    b=root/'sys/class/leds/flash-torch/brightness';b.parent.mkdir(parents=True)
    for name in ['hill_stage','hill_win_mode','hill_win_target','hill_win_status','flash_cap_ma_total','hill_win_ms','hill_win_torch_level','hill_win_prime','flash_sof_sync','hill_win_require_nvm']:
        (m/name).touch()
    (h/'max_level').touch()
    script=root/'setup.sh'
    pre='''
getprop() { case "$1" in *.hillflash|*.hillapply) echo 1;; *.flashtable) echo /nonexistent;; esac; }
setprop() { :; }
logmsg() { echo "$*"; }
chown() { echo "chown $*"; }
restorecon() { echo "restorecon $*"; }
'''
    script.write_text(pre+source.replace('/sys/',td+'/sys/').replace('/dev/talkman',td+'/dev/talkman').replace('/system/bin/log','logmsg'))
    def run():
        return subprocess.run(['sh',script],capture_output=True,check=True,text=True).stdout
    run()
    for _ in range(2):
        b.write_text('0');b.chmod(0o644)
        log=run()
        assert 'chown system:camera '+str(b) in log and 'restorecon '+str(b) in log, log
        assert b.stat().st_mode & 0o777==0o660 and b.read_text()=='0'
        assert (m/'hill_stage').read_text().strip()=='1' and (m/'hill_win_mode').read_text().strip()=='0'
    print('PASS absent LED + two simulated permission resets, no brightness write')
