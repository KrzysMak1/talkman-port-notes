from pathlib import Path
import sys, json
P=Path(__file__).resolve().parent; ROOT=P.parents[1]
sys.path.insert(0,str(ROOT/'work/windows-rear-camera-20261030/pythonlib'))
import pefile, capstone
pe=pefile.PE(str(ROOT/'work/local-resources/extracted/windows-camera-audio/qccamcore8992.sys'))
base=pe.OPTIONAL_HEADER.ImageBase
md=capstone.Cs(capstone.CS_ARCH_ARM,capstone.CS_MODE_THUMB)
functions=json.loads((ROOT/'$PROJECT/archiwum/aparat/wyniki/windows-rear-driver-20261030/pe/qccamcore8992-functions.json').read_text())
for value in sys.argv[1:]:
    address=int(value,0)&~1
    fn=next(f for f in functions if f['start_va']<=address<f['end_va'])
    start,end=fn['start_va'],fn['end_va']
    path=P/('qccamcore8992-'+hex(start)+'.asm')
    path.write_text('\n'.join(f'{i.address:08x}: {i.mnemonic:12s} {i.op_str}'
                   for i in md.disasm(pe.get_data(start-base,end-start),start))+'\n')
    print(hex(start),end-start,path.name)
