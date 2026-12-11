"""Count named phase/autofocus inputs in local Windows MakerNotes."""
from collections import Counter
import json
from pathlib import Path
import re
import sys

WORK = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(WORK / "windows-rear-camera-20261030/pythonlib"), str(WORK / "windows-ref-tools")]
import lumia_makernote as m

root = Path(sys.argv[1])
tables = m.tables(m.DEFAULT_ICAROS)
summary = Counter()
fields = Counter()
for path in sorted(root.rglob("*")):
    if path.suffix.lower() not in (".jpg", ".jpeg", ".dng"):
        continue
    summary["files"] += 1
    try:
        hdr, data = m.decode(m.makernote_bytes(path), *tables)
        if not hdr["length_ok"]:
            raise ValueError("length")
        entries = m.parse_container(data, *tables)
    except (OSError, ValueError, IndexError, TypeError) as exc:
        summary["skipped_" + type(exc).__name__] += 1
        continue
    summary["decoded"] += 1
    keys = {key for key, _, _ in m.flatten(entries)}
    if any("AF.Results/" in key for key in keys):
        summary["af_results"] += 1
    for key in keys:
        if re.search(r"pdaf|defocus|phase.?detect|phase.?diff|iConfidenceLevels|AF[^/]*.*confidence", key, re.I):
            fields[key] += 1
print(json.dumps(dict(count=summary, phase_fields=fields), indent=2))
