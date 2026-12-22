"""Stop the real F1b UAV/fragment replay after the first Clarity draw."""
import sys,struct,json
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'F1b-front-turkus/tests'))
import worker
from mesa import Mesa
dump=Mesa.dump
def capture(self,compute):
    dump(self,compute)
    if self.index!=15:return
    vm=self.vm
    b=vm.read(vm.locals['gs']+132)
    vs=struct.unpack_from('<4f',vm.memory,vm.read(b+88))
    print('VS gain/offset',vs)
    (vm.out/'vs.json').write_text(json.dumps(vs))
    raise SystemExit(0)
Mesa.dump=capture
worker.main()
raise AssertionError('no Clarity draw')
