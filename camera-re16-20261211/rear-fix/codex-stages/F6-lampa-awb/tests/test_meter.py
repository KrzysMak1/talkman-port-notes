import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from measure import check, parse, battery, pulses, audit_awb

def rejects(fn,*args):
    try:
        fn(*args)
    except ValueError:
        return
    raise AssertionError(args)
p=parse('[persist.vendor.camera.talkman.re16.hillflash]: [1]\nhillstage=2\nflashmode=2\nflashcap=50')
s=parse('stage=2 mode=2 ack=0 cap_ma=50 table_n=200 nvm_crc=<UNIT-DATA> table_nvm=<UNIT-DATA> nvm_state=1 fired=1 denied=0 therm_latched=0')
k=parse('hill_win_batt=1 hill_win_therm=1 hill_win_require_nvm=1 hill_win_prime=1 hill_win_ms=8 flash_sof_sync=0 max_level=1 torch_timeout_ms=5000 flash_high_timeout_ms=1500 hill_torch_timeout_ms=60000 hill_win_torch_level=1')
check('4',p,s,k)
for kw in [dict(hillflash='0'),dict(flashmode='6'),dict(flashcap='600'),dict(flashack='WINDOWS-2400-ACK'),dict(flashawb='1'),dict(flashreqnvm='0'),dict(hillapply='1')]:
    rejects(check,'4',p|kw,s,k)
for kw in [dict(ack='1'),dict(stage='1'),dict(table_nvm='DEFAULT00000000'),dict(nvm_crc='deadbeef')]:
    rejects(check,'4',p,s|kw,k)
rejects(check,'4',p,s,k|{'hill_win_therm':'0'})
check('7',p|dict(flashawb='1',windowsawb='1',flashnative='1'),s,k)
rejects(check,'7',p|dict(flashawb='1'),s,k)
pulse='TALKMAN_HILL_WIN flash c02=1 c03=0 c04=0 total=50mA cap=50mA ms=8 row=3 target=0,0 batt_code=1 rc=0'
assert pulses(pulse,50,8)==1
for bad in ['TALKMAN_HILL_OFF_FAULT','TALKMAN_HILL_WIN_DENY reason=xxx','WARNING: kernel','msm_cci error',pulse.replace('rc=0','rc=-2'),pulse.replace('total=50','total=100')]:
    rejects(pulses,bad,50,8)
rows='\n'.join(f'{i*.2},-100000,250' for i in range(12))
assert battery(rows,'4')['delta_C']==0
rejects(battery,rows+'\n2.4,-100000,280','4')
rejects(battery,rows.replace('-100000','oops'),'4')
rejects(battery,rows+'\n2.4,-500001,250','3')
log='''RE16_FLASH_AWB_INPUT frame=25 ref=24 fired=1 row=3 mix=100/171
RE16_FLASH_AWB_SOLVE frame=25 ref=24 mix=100/171 impact=107 echo=100/171 skip=0 status=0
RE16_FLASH_AWB_APPLIED source_frame=25 CCT=6461 gainsQ8=607/256/362'''
assert audit_awb(log)==1
rejects(audit_awb,log.replace('echo=100','echo=104'))
rejects(audit_awb,log.replace('frame=25 CCT','frame=24 CCT'))
print('PASS E7 profiles, measurements, STOP and AWB pairing')

# Whole CLI, including an actual E7 owner-table row and post-cap registers.
import json
import subprocess
import tempfile
with tempfile.TemporaryDirectory() as tmp:
    root=Path(tmp)
    def write(name,text):
        (root/name).write_text(text)
    def run(step,ok,after=False):
        cmd=[sys.executable,'-B',str(Path(__file__).resolve().parents[1]/'measure.py'),step,tmp]
        proc=subprocess.run(cmd+(['--after'] if after else []),capture_output=True,text=True)
        assert (proc.returncode==0)==ok,(proc.stdout,proc.stderr)
        if ok:
            return json.loads(proc.stdout.splitlines()[0])
        assert 'STOP' in proc.stderr,proc.stderr
    def kv(values):
        return ' '.join(f'{key}={value}' for key,value in values.items())
    write('params.txt',kv(k))
    write('props.txt','')
    write('status.txt',kv(s|dict(stage=0,mode=0,cap_ma=150,fired=0)))
    run('1',False)
    write('props.txt','[persist.camera.talkman.windowsawb]: [1]')
    run('1',True)
    write('props.txt',kv(p|dict(flashawb=1,flashnative=1,windowsawb=1)))
    write('status.txt',kv(s|dict(fired=0)))
    run('7',True)
    end=kv(s|dict(last_c='0/1/0',last_total_ma=50,last_row=0,last_batt_code=1))
    write('after.txt',end)
    write('logcat.txt',log.replace('row=3','row=0'))
    write('dmesg.txt',pulse.replace('row=3','row=0').replace('c02=1 c03=0','c02=0 c03=1'))
    write('regs.txt','02=00 03=01 04=00 08=03')
    write('battery.csv',rows)
    result=run('7',True,True)
    assert result['awb']==result['pulses']==1 and result['nominal_q8']==[100,171]
    assert result['estimated_q8']!=result['nominal_q8']
    write('regs.txt','08=e7')
    run('7',False,True)
    write('regs.txt','08=03')
    write('after.txt',end.replace('last_c=0/1/0','last_c=1/0/0'))
    run('7',False,True)
    write('after.txt',end)
    write('logcat.txt',log.replace('row=3','row=0').replace('100/171','101/171'))
    run('7',False,True)
print('PASS measurement CLI, table, post-cap counts, standby, mismatched echo and incomplete input')
pre=pulse.replace('WIN flash ','WIN preflash ')
rejects(pulses,pre,50,8)
assert pulses(pre+'\n'+pulse,50,8,True)==2
rejects(pulses,pre.replace('ms=8','ms=40'),50,8,True)
rejects(pulses,pre.replace('total=50','total=100'),50,8,True)
rejects(check,'7',p|dict(flashmode='6'),s|dict(mode='6'),k)
check('7',p|dict(flashmode='6'),s|dict(mode='6'),k|dict(hill_pre_ms='8'))
print('PASS preflash pulse accounting and limits')
assert pulses('TALKMAN_HILL_WIN preflash timeout after 49 ticks (Windows 1.5*fps+3 frames)',50,8,True)==0
for step,stage,cap in [('2',1,150),('3a',0,150),('3',1,150),('4',2,50),('5a',2,100),
                       ('5b',2,150),('5c',2,250),('5d',2,400),('5e',2,600),('6',2,150)]:
    mode='2' if stage==2 else '0'
    props=dict(hillstage=str(stage),hillflash='1',flashmode=mode,flashcap=str(cap))
    status=s|dict(stage=str(stage),mode=mode,cap_ma=str(cap),fired='0')
    for ms in ((8,20,40,80) if step=='6' else (8,)):
        check(step,props|dict(flashms=str(ms)),status,k|dict(hill_win_ms=str(ms)))
    rejects(check,step,props,status|dict(cap_ma='2400'),k)
check('7',p|dict(flashauto='1',flashauto_thr='393'),s,k)
rejects(check,'7',p|dict(flashauto='1',flashauto_thr='390'),s,k)
print('PASS E7 ladder, stages, durations and AUTO variants')
