"""Exercise only the stock LSC tuning converter with real DCC and parsed NVM.

Unknown driver version fields are explicitly tracked. This does not install
tables, claim an Android ISP ABI, or supply fabricated hardware/statistics.
"""
from pathlib import Path
import hashlib, json, struct, sys
P = Path(__file__).resolve().parent
ROOT = P.parents[1]
sys.path[:0] = [str(ROOT/'work/windows-rear-camera-20261030/pythonlib'),
               str(ROOT/'work/windows-rear-camera-20261030/parser-port'),
               str(ROOT/'work/image-tuning-port-20261031')]
from windows_converter import Converted

class LSC(Converted):
    def convert_lsc(self, opaque=0):
        self.load()
        raw = bytearray((ROOT/'work/camera-resume-20261104/nvm/original-parsed-nvm.bin').read_bytes())
        assert hashlib.sha256(raw).hexdigest() == 'a54a573d1ec4ac6c44d8e1c07abd636db27df0124b9b9d48724e6d315e1dd2b2'
        struct.pack_into('<I', raw, 8, opaque)
        nvm = self.alloc(len(raw))
        self.u.mem_write(nvm, bytes(raw))
        iq = self.get(6)
        begin = len(self.allocs)
        # At 0x49cd90, r1 is IQ, r2 is parsed NVM. The wrapper passes
        # arguments 0 and 1, unlike the separate CCM tuning converter.
        obj = self.call(0x49cc30, iq, nvm, 0, 0, budget=30000000)
        assert obj, 'stock LSC converter failed'
        self.lsc = obj
        nodes = []
        for address, size in self.allocs[begin:]:
            data = bytes(self.u.mem_read(address, size))
            name = 'converted-'+hex(opaque)+'-'+hex(address)+'.bin'
            (P/name).write_bytes(data)
            nodes.append(dict(address=hex(address), bytes=size, file=name,
                              sha256=hashlib.sha256(data).hexdigest(),
                              initial_words=[hex(v) for v in struct.unpack('<'+'I'*(min(size,96)//4), data[:min(size,96)//4*4])]))
        row = dict(original_converter='0x49cc30', original_LSC_init='0x49cd90',
                   object=hex(obj), opaque_version=hex(opaque),
                   opaque_fields_not_calibrated=['0x8','0xa'],
                   source_NVM_sha256=hashlib.sha256(raw).hexdigest(),
                   nodes=nodes, logs=self.logs,
                   imports=dict(self.stats), installed_to_phone=False)
        (P/('original-lsc-conversion-'+hex(opaque)+'.json')).write_text(json.dumps(row,indent=2)+'\n')
        print('stock LSC conversion',hex(opaque),hex(obj),'allocations',len(nodes),
              'root',bytes(self.u.mem_read(obj,0x74)).hex(),flush=True)
        return self

if __name__ == '__main__':
    LSC().convert_lsc(int(sys.argv[1],0) if len(sys.argv)>1 else 0)
