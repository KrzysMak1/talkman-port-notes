#!/usr/bin/env python3
"""Offline review of one E7 setting. Never authorizes the next step."""
import argparse
import json
import math
import sys
from pathlib import Path
import re
from statistics import median

CAPS = dict(zip(('4','5a','5b','5c','5d','5e'), (50,100,150,250,400,600)))
STEPS = ['1','2','3a','3',*CAPS,'6','7']
CRC = '<UNIT-DATA>'  # RM-1104, E6d. Do not silently accept another unit.


def require(ok, message):
    if not ok:
        raise ValueError(message)


def parse(text):
    result = {}
    for line in text.splitlines():
        prop = re.fullmatch(r'\[([^]]+)\]: \[([^]]*)\]', line.strip())
        for key,value in ([prop.groups()] if prop else re.findall(r'([.\w]+)=([^\s]*)',line)):
            if '.' in key:
                if not key.startswith(('persist.vendor.camera.talkman.re16.', 'persist.camera.talkman.')):
                    continue
                key = key.split('.')[-1]
            require(key not in result, 'powtórzony klucz '+key)
            result[key] = value
    return result


def check(step,p,s,k):
    def val(name,default=0):
        return p.get(name) or str(default)
    def same(d,name,want):
        require(d.get(name)==str(want), f'{name}={d.get(name)}, oczekiwano {want}')
    require(step in STEPS, 'krok')
    require(p, 'pusty odczyt propów')
    require(all(int(s[key])>=0 for key in ('fired','denied')), 'liczniki Hill')
    stage = 0 if step in ('1','3a') else 1 if step in ('2','3') else 2
    mode = int(val('flashmode'))
    cap, ms = int(val('flashcap',150)), int(val('flashms',8))
    require(val('hillflash')==str(int(step!='1')) and val('hillapply')=='0','hillflash/hillapply')
    require(val('hillstage',0 if step=='1' else 1)==str(stage),'hillstage')
    require(not val('flashack','') and val('hillnvm',1)==val('flashreqnvm',1)==val('flashprime',1)=='1','ACK/NVM/prime')
    require(val('flashtable','/data/vendor/camera/hill_btable.txt')=='/data/vendor/camera/hill_btable.txt','inna tabela')
    require(mode in ((0,2,6) if step=='7' else (2,) if stage==2 else (0,)), 'flashmode')
    require(cap in (set(CAPS.values()) if step=='7' else {CAPS.get(step,150)}),'flashcap')
    require(ms in range(4,81) if step=='7' else ms in ((8,20,40,80) if step=='6' else (8,)),'flashms')
    require(1<=int(val('torchlevel',1))<=int(val('torchmax',1))<=(2 if step in ('3','7') else 1),'torchlevel/max')
    require(val('torchwin',1)=='1','torchwin')
    for key in ('flashawb','flashauto','flashpre','flashwb','flashsof'):
        require(val(key) in (('0','1') if step=='7' else ('0',)),key)
    require(val('flashsof')=='0' or mode&2,'SOF bez HIGH')
    if val('flashawb')=='1':
        require(mode==2 and val('windowsawb')==val('flashnative')=='1','AWB wymaga HIGH bez preflashu, windowsawb=flashnative=1')
    if val('flashauto')=='1':
        require(val('flashauto_thr',250) in ('250','393'),'nieznany wariant progu')
    for key,want in dict(stage=stage,mode=mode,ack=0,cap_ma=cap,therm_latched=0).items():
        same(s,key,want)
    if step!='1':
        for key,want in dict(table_n=200,nvm_state=1,nvm_crc=CRC,table_nvm=CRC).items():
            same(s,key,want)
    if stage<2:
        same(s,'fired',0)
    for key,want in dict(hill_win_ms=ms,hill_win_require_nvm=1,hill_win_batt=1,hill_win_therm=1,
                         hill_win_prime=1,flash_sof_sync=val('flashsof'),max_level=val('torchmax',1),
                         hill_win_torch_level=1,flash_high_timeout_ms=1500,hill_torch_timeout_ms=60000).items():
        same(k,key,want)
    if mode==6:
        same(k,'hill_pre_ms',8)
    if step not in ('1','2','3a'):
        same(k,'torch_timeout_ms',5000)
    return cap,ms


def battery(text,step):
    data = [tuple(map(float,line.split(','))) for line in text.splitlines()]
    require(len(data)>=10 and all(len(r)==3 and all(map(math.isfinite,r)) for r in data),'CSV czas_s,current_uA,temp_deciC')
    require(all(a[0]<b[0] for a,b in zip(data,data[1:])), 'kolejność próbek')
    base = median(x[1] for x in data[:5])
    delta = [abs(r[1]-base)/1000 for r in data]
    dt = (max(r[2] for r in data)-data[0][2])/10
    result = dict(samples=len(data),base_uA=base,peak_abs_change_mA=max(delta),delta_C=dt,
                  end_abs_change_mA=median(delta[-5:]))
    require(dt<3 and median(delta[-5:])<=100, f'temperatura lub prąd po OFF {result}')
    require(step!='3' or max(delta)<=300, f'torch {result}')
    require(step not in ('5a','5b') or dt<1, f'drabina {result}')
    require(step!='5d' or dt<=2, f'drabina {result}')
    return result


def pulses(log,cap,ms,allow_pre=False):
    fault=re.search(r'TALKMAN_HILL_(?:OFF_FAULT|WIN_DENY|NVM_REFUSED)|table REJECTED|Oops:|\bWARN(?:ING)?\b|msm_cci.*error|TALKMAN_HILL_WIN.*rc=-|cannot write|avc: denied.*hill',log,re.I)
    require(not fault, 'sprawdź odmowę/błąd '+(fault[0] if fault else ''))
    count=0
    for line in log.splitlines():
        event=re.search(r'TALKMAN_HILL_WIN (preflash|flash) (c02=.*)',line)
        if not event:
            continue
        pre=event[1]=='preflash'
        require(not pre or allow_pre,'preflash poza trybem 6')
        v=parse(event[2])
        c=[int(v[x]) for x in ('c02','c03','c04')]
        require(0<=min(c) and max(c)<=24 and 0<sum(c)*50==int(v['total'].removesuffix('mA'))<=cap
                and v['cap']==f'{cap}mA' and int(v['ms'])==(8 if pre else ms) and v['rc']=='0' and int(v['batt_code']) in range(1,7),line)
        count+=1
    return count


def compare_mix(log,start,end,step):
    """Match fired counters to main pulses (mode 2 only) and estimate last colour."""
    e7=Path(__file__).resolve().parent.parent/'E7-full-flash'
    sys.path.insert(0,str(e7/'tools'))
    import hill_btable as hb
    table=(e7/'calib/btable-owner.txt').read_text()
    require(hb.check(table)==(200,CRC),'tabela E7')
    lines=table.splitlines()[1:]
    events={}
    for line in log.splitlines():
        if 'TALKMAN_HILL_WIN flash ' not in line:
            continue
        v=parse(line.split('TALKMAN_HILL_WIN flash ',1)[1])
        row=int(v['row'])
        require(0<=row<len(lines),'wiersz spoza tabeli')
        rg,bg,*_=bytes.fromhex(lines[row])
        events[int(start['fired'])+len(events)+1]=(row,f'{rg}/{bg}')
        if step=='5c':
            require(v['batt_code'] in ('1','2'),'budżet baterii w kroku 5c')
    for line in log.splitlines():
        if 'RE16_FLASH_AWB_INPUT ' in line:
            item=parse(line.split('RE16_FLASH_AWB_INPUT ',1)[1])
            require(events.get(int(item['fired']))==(int(item['row']),item['mix']),'fired/row/mix poza serią')
    require(events,'brak impulsu głównego')
    counts=[int(v[x]) for x in ('c02','c03','c04')]
    require(end['last_c']=='/'.join(map(str,counts)) and end['last_row']==v['row']
            and end['last_batt_code']==v['batt_code'] and int(end['last_total_ma'])==sum(counts)*50,
            'ostatni impuls niezgodny ze statusem')
    model=hb.load_model(e7/'calib/model-owner.json')
    mix=hb.mix(hb.prepare(model),(counts[2],counts[0],counts[1]))
    return dict(nominal_q8=[rg,bg],estimated_q8=[round(mix[key],2) for key in ('rg','bg')])


def audit_awb(log):
    paired={}
    applied=set()
    for line in log.splitlines():
        if 'RE16_FLASH_AWB_' not in line:
            continue
        part=line.split('RE16_FLASH_AWB_',1)[1]
        v=parse(part)
        if part.startswith('INPUT '):
            paired[v['frame']]=(v['ref'],v['mix'],False)
        elif part.startswith('SOLVE '):
            require(paired.get(v['frame'])==(v['ref'],v['mix'],False) and v['echo']==v['mix']
                    and v['skip']==v['status']=='0' and 0<int(v['impact'])<=256,line)
            paired[v['frame']]=(v['ref'],v['mix'],True)
        elif part.startswith('APPLIED '):
            require(paired.get(v['source_frame'],(None,None,False))[2],line)
            applied.add(v['source_frame'])
    return len(applied)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('step',choices=STEPS)
    parser.add_argument('directory',type=Path)
    parser.add_argument('--after',action='store_true')
    args=parser.parse_args()
    def read(name):
        return (args.directory/name).read_text(errors='replace')
    step=args.step
    p,s,k=[parse(read(x)) for x in ('props.txt','status.txt','params.txt')]
    cap,ms=check(step,p,s,k)
    out=dict(step=step,cap_ma=cap,ms=ms)
    if args.after:
        end=parse(read('after.txt'))
        check(step,p,end,k)
        log=read('dmesg.txt')+'\n'+read('logcat.txt')
        n=pulses(log,cap,ms,s['mode']=='6')
        require(not n or s['mode'] in ('2','6'),'impuls mimo nieaktywnego HIGH')
        if step=='2':
            require('TALKMAN_HILL_NVM_DONE rc=0 pages=0xf nibble=ok standby=ok' in log
                    and 'TALKMAN_HILL_WIN table loaded n=200' in log,'brak potwierdzenia NVM i tabeli')
        if step=='3a':
            require('TALKMAN_HILL_DENY torch stage=0' in log and 'TALKMAN_HILL_TORCH level=' not in log,
                    'brak potwierdzenia blokady torch')
        elif 'TALKMAN_HILL_DENY' in log:
            raise ValueError('odmowa Hill')
        if step=='3':
            require('TALKMAN_HILL_TORCH level='+str(p.get('torchlevel') or 1) in log,'brak logu torch')
        require(int(end['denied'])==int(s['denied']),'wzrost denied')
        require(int(end['fired'])-int(s['fired'])==n,'fired ≠ liczba impulsów')
        if step in CAPS or step=='6':
            require(n>0,'brak impulsu')
        if n:
            require(parse(read('regs.txt')).get('08')=='03','brak standby po impulsie')
            require(0<int(end['last_total_ma'])<=cap,'prąd ostatniego impulsu')
            if s['mode']=='2':
                out.update(compare_mix(log,s,end,step))
        if step not in ('1','2'):
            out.update(battery(read('battery.csv'),step))
        out.update(pulses=n,awb=audit_awb(log))
        if p.get('flashawb')=='1':
            require(0<out['awb']<=n,'brak potwierdzonego AWB lub więcej wyników niż błysków')
        else:
            require(not out['awb'],'AWB mimo wyłączenia')
    print(json.dumps(out,ensure_ascii=False))
    print('Tylko kontrola danych. Nadal obowiązują kryteria optyczne, termiczne i kolejność E7.')


if __name__=='__main__':
    try:
        main()
    except (ValueError,KeyError,OSError,AssertionError) as exc:
        raise SystemExit(f'STOP — {exc}')
