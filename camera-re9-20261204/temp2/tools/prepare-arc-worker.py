#!/usr/bin/env python3
"""Stage the existing GPU harness with temperature outside the ARC_INPUTS gate."""
import hashlib
from pathlib import Path

OUTPUT = Path(__file__).resolve().parents[1]
WORK = OUTPUT.parents[1]
SOURCE = WORK / "camera-parity-20261113/full-plan/hdr-framework"
BUILD = OUTPUT / "build/temperature-worker"
BUILD.mkdir(parents=True, exist_ok=True)
harness_file = (SOURCE / "test_hdr_framework.c").read_bytes()
gpu_file = (SOURCE / "talkman_icaros_gpu.c").read_bytes()
assert hashlib.sha256(harness_file).hexdigest() == "3e6e4df9fa8e0cc6e6007b6c6acc74097c06567d937f25874b432f949c54a21e"
assert hashlib.sha256(gpu_file).hexdigest() == "8d023f5e29c5e355986c5762d81a25ad4161ee518ae8684d90539d27947d01ec"
harness = harness_file.decode()
gate = '  if(real_raw&&getenv("TALKMAN_ARC_INPUTS")){'
assert harness.count(gate) == 1
start = harness.index("   /* Sensor temperature:", harness.index(gate))
end = harness.index("   if(!n)printf(", start)
assert "0x100bfe0c" in harness[start:end] and "NIPA.SensorTemperature" in harness[start:end]
harness = harness[:start] + harness[end:]
harness = harness.replace("tc?temp:20", "temp", 1)
(BUILD / "test_hdr_framework.c").write_text(
    "#include <android/log.h>\n#define TALKMAN_LOG_TEMP_STASH 1\n" +
    harness.replace(gate, '#include "sensor_temperature_worker.inc"\n' + gate))
(BUILD / "talkman_icaros_gpu.c").write_bytes(gpu_file)
