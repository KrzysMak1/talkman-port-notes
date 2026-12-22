#!/usr/bin/env python3
"""Summarize all decoded DCC components and fields from 0AEACA05 (blocks 0x0006, 0xFE9B, 0x0021)."""
import json
from pathlib import Path

WORK = Path("$WORK")
SRC = WORK / "windows-rear-camera-20261030/parser-port"
OUT = WORK / "camera-re16-20261211/rear-fix/neon-tuning/dcc-decoded"


def summarize(src_name, out_name):
    d = json.load(open(SRC / src_name))
    summary = {
        "source": src_name,
        "source_profile": d.get("source_profile"),
        "source_sha256": d.get("source_sha256"),
        "original_parser_va": d.get("original_parser_va"),
        "components": [],
    }
    for idx, c in enumerate(d.get("components", [])):
        comp_out = {
            "index": idx,
            "object_offset": c.get("object_offset"),
            "serializer_va": c.get("original_serializer_va"),
            "field_count": len(c.get("fields", [])),
            "fields": {},
        }
        for f in c.get("fields", []):
            name = f.get("name", f"unnamed_{len(comp_out['fields'])}")
            kind = f.get("kind") or f.get("type")
            val = f.get("value")
            if isinstance(val, list) and len(val) > 24:
                comp_out["fields"][name] = {
                    "kind": kind,
                    "shape": f.get("shape") or f.get("dims") or [len(val)],
                    "len": len(val),
                    "min": min(val) if val and isinstance(val[0], (int, float)) else None,
                    "max": max(val) if val and isinstance(val[0], (int, float)) else None,
                    "head": val[:12],
                    "tail": val[-6:],
                }
            else:
                comp_out["fields"][name] = val
        summary["components"].append(comp_out)
    out_path = OUT / out_name
    out_path.write_text(json.dumps(summary, indent=2) + "\n")
    print(f"Wrote {out_path}: {len(summary['components'])} components, total fields={sum(c['field_count'] for c in summary['components'])}")
    for c in summary["components"]:
        fnames = list(c["fields"].keys())
        print(f"  [{c['index']:2d}] off={c['object_offset']} va={c['serializer_va']} n={c['field_count']:2d} : {', '.join(fnames[:6])}")


summarize("complete-parameters-0006.json", "0AEACA05-block-0006-summary.json")
summarize("complete-parameters-fe9b.json", "0AEACA05-block-fe9b-summary.json")
summarize("parameters-0021.json", "0AEACA05-block-0021-summary.json")
