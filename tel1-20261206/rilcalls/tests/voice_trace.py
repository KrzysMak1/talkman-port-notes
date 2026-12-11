#!/usr/bin/env python3
"""Replay the captured ordering of QMI enqueue, qcril stall and HAL output."""
from pathlib import Path
import re

base = Path(__file__).resolve().parents[3]
logs = base / "android-19-port/telephony-20261206"
for path in sorted(logs.glob("call*.logcat.txt")):
    lines = path.read_bytes().decode(errors="replace").split("\n")

    def find(phrase, start=0):
        return next(i for i in range(start, len(lines)) if phrase in lines[i])

    state = find("qcril_qmi_voice_all_call_status_ind_hdlr: call state ")
    proc = re.match(r"^\S+\s+\S+\s+(\d+)\s+(\d+)", lines[state]).groups()
    compare = find("qcril_am_is_same_audio_call_state:", state)
    wait = find("Waiting for service 'media.audio_flinger' on '/dev/vndbinder'", compare)
    assert re.match(r"^\S+\s+\S+\s+(\d+)\s+(\d+)", lines[wait]).groups() == proc
    enqueued = find("Queued event QCRIL_EVT_QMI_VOICE_HANDLE_INDICATIONS", wait)
    assert not any("[event]" in line and "De-queued event" in line for line in lines[wait:])
    assert not any("UI <--- RIL_UNSOL_RESPONSE_CALL_STATE_CHANGED" in line
                   or "UI <--- RIL_UNSOL_CALL_RING" in line for line in lines[state:])
    if path.name.startswith("call1"):
        assert find("qmi send async res 0") < state
        assert find("call_to_atel: 1", state) < compare
        assert find("Queued event QCRIL_EVT_QMI_VOICE_HANDLE_COMM_CALLBACKS", state) > wait
        assert find("hangup: set hangupPendingMO to true", wait)
        assert not any("UI --- RIL_REQUEST_HANGUP" in line for line in lines[wait:])
        assert not any("RIL_REQUEST_DIAL (10) Complete" in line for line in lines[state:])
    else:
        assert find("launch ringer", state) < wait
    assert sum(bool(re.search(r"RILJ\s+: \d+: \[\d+\] SET_LINK_CAPACITY_REPORTING_CRITERIA$", line))
               for line in lines) == 8
    assert not any("UI --- RIL_REQUEST_SET_DATA_PROFILE" in line for line in lines)
    print(f"PASS {path.name}: state L{state+1}, audio L{compare+1}, "
          f"wait L{wait+1}, queued L{enqueued+1}; PID/TID {proc[0]}/{proc[1]}")
