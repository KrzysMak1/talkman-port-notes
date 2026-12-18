"""Pin the source wiring of the AWB startup controls (host test, no PE emulation)."""
from pathlib import Path

cam = Path(__file__).resolve().parents[3] / "android-19/device/msft/talkman/camera"
engine = (cam / "windows_awb/original_awb_engine.h").read_text()
worker = (cam / "windows_awb/original_awb_worker.c").read_text()

order = ["uint32_t exposure[2]={0,0},controls[4]={q->preview_control,0,0,0};",
         "if(e->re16_controls){controls[0]=0;controls[1]=1;}",
         "talkman_awb_start_controls(e->startup_no_iir,controls);"]
last = -1
for text in order:
    at = engine.find(text)
    assert at > last, text
    last = at
assert "if(e->startup_no_iir)controls[0]=1;" not in engine
assert '#include "startup_wb.h"' in engine

# The startup property must not latch the session-long RE16 controls.
assert "const int use_re16=re16;" in worker
assert "re16||fast_start" not in worker
assert "c->wb.re16_controls=use_re16;" in worker
assert "const int reset=!c->protocol||c->wb.re16_controls!=use_re16;" in worker
print("PASS AWB worker/engine: rearstart/frontstart no longer latch control1=1 after the startup window")
