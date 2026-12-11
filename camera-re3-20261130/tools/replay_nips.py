"""Replay the original AF controller with alternate viewport and ROI inputs."""
import contextlib
import io
import json
from pathlib import Path
import struct
import sys

WORK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(WORK / "camera-autofocus-20261106"))
from af_oracle import Autofocus

class Replay(Autofocus):
    def convert(self):
        self.load()
        raw = (WORK / "camera-resume-20261104/nvm/original-parsed-nvm.bin").read_bytes()
        nvm = self.alloc(len(raw))
        self.u.mem_write(nvm, raw)
        self.converted = self.call(0x482848, self.get(6), self.get(0x21), nvm, 0, 0)
        assert self.converted

    def start(self):
        self.convert()
        self.af = self.alloc(0xdc)
        self.lens = self.alloc(16)
        self.u.mem_write(self.lens, struct.pack("<I4HI", 0x5e8a98, 621, 901, 1190, 1481, 0))
        self.settings = self.alloc(0x3ac)
        self.statistics = self.call(0x490ab4)
        self.aec = self.call(0x488524, self.converted+4, 0, 0)
        self.ae = self.alloc(20)
        self.u.mem_write(self.ae, struct.pack("<5I", 300, 0, 0, 0, 0))
        self.control = self.alloc(8)
        self.fv=[self.alloc(252*8) for _ in range(4)]
        self.sums=[self.alloc(252*4) for _ in range(4)]
        for c,slot in enumerate((0,2,3,4)):
            self.w32(self.statistics+0x2a4+slot*8,self.sums[c])
            self.w32(self.statistics+0x2a8+slot*8,self.fv[c])
        self.w32(self.statistics+0x29c,1024)

    def run(self, viewport, zoom, region, fourth=0):
        self.u.mem_write(self.af, bytes(0xdc))
        self.call(0x48b200, self.af, self.converted+0x1f8, self.lens)
        assert self.call(0x48b310, self.af) == 0
        self.call(0x48c71c, self.settings)
        self.u.mem_write(self.settings+0x338, struct.pack("<5f", *viewport, zoom))
        if region:
            self.u.mem_write(self.settings+0xd4, struct.pack("<4f", *region))
            self.u.mem_write(self.settings+0xec, b"\x01")
        self.w32(self.statistics+0x2dc, 901)
        self.u.mem_write(self.statistics+0x2e0, bytes(5))
        self.u.mem_write(self.statistics+0x314, bytes(5))
        inp = self.call(0x4943e8, self.statistics)
        cfg = self.call(0x48d610, self.settings)
        self.call(0x48b500, self.af, 0, inp, fourth, cfg, self.ae, self.control, self.aec+0x194)
        self.call(0x48b9d8, self.af, cfg)
        window = struct.unpack("<4f2I", self.u.mem_read(self.af+0x9c, 24))
        result = struct.unpack("<8I", self.u.mem_read(self.af+0x7c, 32))
        self.controller=self.r32(self.af+4)
        self.u.mem_write(self.statistics+0x2e4,b"\x01")
        self.u.mem_write(self.statistics+0x314,b"\x01\x00\x01\x01\x01")
        with contextlib.redirect_stdout(io.StringIO()):
            frames=[self.synthetic_frame(step,full=True) for step in range(4)]
        self.call(0x48b41c, self.af)
        return dict(viewport=viewport, zoom=zoom, region=region, fourth=fourth,
                    window=window, result=result, final_window=frames[-1]["window"])

    def phase(self):
        self.u.mem_write(self.af, bytes(0xdc))
        self.call(0x48b200,self.af,self.converted+0x1f8,self.lens)
        assert self.call(0x48b310,self.af)==0
        self.call(0x48c71c,self.settings)
        controller=self.r32(self.af+4)
        controller_core=self.r32(controller+8)
        pd=self.r32(controller_core+0xc)
        ready=self.alloc(1)
        frame=self.alloc(0x180)
        defocus=self.alloc(768)
        confidence=self.alloc(768)
        self.u.mem_write(frame+0x118,b"\x01")
        for offset,value in ((0xf8,16),(0xfc,12),(0x100,192),(0x108,defocus),
                             (0x110,192),(0x114,confidence)):
            self.w32(frame+offset,value)
        self.w32(self.statistics+0x2dc,1000)
        self.u.mem_write(self.statistics+0x2e0,b"\0")
        self.u.mem_write(self.statistics+0x2e4,b"\0")
        self.u.mem_write(self.statistics+0x314,bytes(5))
        vectors = []
        for flag,busy,levels in ((0,0,(255,255,255)),(1,1,(255,255,255)),
                                 (1,0,(229,229,229)),(1,0,(230,229,231)),
                                 (1,0,(230,230,230)),(1,0,(0,250,0))):
            self.u.mem_write(confidence, struct.pack("<192I", *levels, *([0]*189)))
            self.u.mem_write(defocus, struct.pack("<192i", 50,-80,25,*([0]*189)))
            assert self.call(0x493188,self.statistics,frame,ready)==0
            assert self.u.mem_read(ready,1)==b"\x01"
            cfg=self.call(0x48d610,self.settings)
            self.u.mem_write(self.statistics+0x2e0,bytes([busy]))
            inp=self.call(0x4943e8,self.statistics)
            self.call(0x48b500,self.af,0,inp,flag,cfg,self.ae,self.control,self.aec+0x194)
            history=self.r32(pd+0x14)
            valid=bool(self.u.mem_read(pd+0x10,1)[0])
            target=None
            if valid:
                target=self.r32(self.r32(history+0x10)+4*self.r32(history+0xc))
            vectors.append(dict(available=flag,busy=busy,confidence=levels,selected=struct.unpack(
                "<i", self.u.mem_read(pd+0xc,4))[0],valid=valid,target=target if valid else None))
        factory_type=int(self.u.mem_read(pd+9,1)[0])
        assert factory_type==1
        assert [item["target"] for item in vectors]==[None,None,None,975,1080,1080]
        self.call(0x48b41c,self.af)
        self.phase_frame=(frame,ready,defocus,confidence)
        return dict(factory_sensor_type=factory_type,vectors=vectors)

    def trajectory(self, with_phase):
        self.u.mem_write(self.af, bytes(0xdc))
        self.call(0x48b200,self.af,self.converted+0x1f8,self.lens)
        assert self.call(0x48b310,self.af)==0
        self.call(0x48c71c,self.settings)
        self.u.mem_write(self.control,b"\x01"+bytes(7))
        self.u.mem_write(self.statistics+0x2e4,b"\x01")
        self.u.mem_write(self.statistics+0x314,b"\x01\x00\x01\x01\x01")
        frame,ready,defocus,confidence=self.phase_frame
        self.u.mem_write(confidence,struct.pack("<192I",*([255]*192)))
        lens, peak=901, 1200
        series=[]
        self.w32(self.statistics+0x2dc,lens)
        self.u.mem_write(self.statistics+0x2e0,b"\0")
        cfg=self.call(0x48d610,self.settings)
        inp=self.call(0x4943e8,self.statistics)
        self.call(0x48b500,self.af,0,inp,0,cfg,self.ae,self.control,self.aec+0x194)
        self.call(0x48b9d8,self.af,cfg)
        for step in range(40):
            controller_bf=self.r32(self.af+8)
            count=self.r32(self.r32(controller_bf+4)+4)
            self.u.mem_write(self.statistics+0x2a0,bytes([count]))
            fv=max(1000,1000000-(lens-peak)**2*4)
            for c in range(4):
                self.u.mem_write(self.fv[c],struct.pack("<252Q",*([fv]*252)))
                self.u.mem_write(self.sums[c],struct.pack("<252I",*([128*1024]*252)))
            self.w32(self.statistics+0x2dc,lens)
            if with_phase:
                self.u.mem_write(defocus,struct.pack("<192i",*([lens-peak]*192)))
                assert self.call(0x493188,self.statistics,frame,ready)==0
            else:
                self.u.mem_write(self.statistics+0x31c,b"\0")
            inp=self.call(0x4943e8,self.statistics)
            self.call(0x48b500,self.af,1,inp,int(with_phase),cfg,self.ae,self.control,self.aec+0x194)
            self.call(0x48b9d8,self.af,cfg)
            state,action,target,_,_=struct.unpack("<5I",self.u.mem_read(self.af+0x7c,20))
            series.append([step,lens,state,action,target])
            if 621<=target<=1481:
                lens=target
            if state in (4,5):
                break
        self.call(0x48b41c,self.af)
        return series

if __name__ == "__main__":
    replay = Replay()
    replay.start()
    rows = []
    for vp, zoom, roi in (
        ((0, 0, 1, 1), 1, None),
        ((0, 0, 1, 1), 2, None),
        ((0.25, 0.25, 0.5, 0.5), 2, None),
        ((0.25, 0.25, 0.5, 0.5), 2, (0.4, 0.5, 0.1, 0.15)),
        ((0.2, 0.1, 0.6, 0.5), 2, None),
        ((0.2, 0.1, 0.6, 0.5), 2, (0.6, 0.4, 0.2, 0.2)),
    ):
        rows.append(replay.run(vp, zoom, roi))
    rows.append(replay.run((0, 0, 1, 1), 1, None, fourth=1))
    phase=replay.phase()
    phase["contrast_only"]=replay.trajectory(False)
    phase["synthetic_phase_and_bf"]=replay.trajectory(True)
    assert [len(phase[k]) for k in ("contrast_only","synthetic_phase_and_bf")]==[24,8]
    assert phase["synthetic_phase_and_bf"][2][-1]==1200
    assert phase["contrast_only"][-1][2:]==phase["synthetic_phase_and_bf"][-1][2:]==[4,2,1213]
    print(json.dumps(dict(viewports=rows, phase=phase), indent=2))
