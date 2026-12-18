#!/usr/bin/env python3
"""cmp-objs.py OBJDUMP DIR_E6 DIR_E6D  -- per-function machine-code comparison of every flash/*.o.
Prints one line per object; exits 1 if any function other than the allowed one differs.
Normalised: addresses, intra-object branch/call encodings (bl/b imm), section addends and numeric symbol suffixes."""
import re, subprocess, sys, os
OD, A, B = sys.argv[1:4]
# Expected, benign differences (reason in the report): the new global talkman_hill_ctrl (8 bytes of .bss)
# shifts the .bss offsets of the other statics (msm_flash_config), and msm_flash_platform_probe gets ONE extra
# store (hill_ctrl = talkman_hill_ctrl = flash_ctrl), which also moves one conditional-branch displacement.
ALLOWED = {"msm_flash_platform_probe": 1, "msm_flash_config": 0}   # name -> number of inserted `str` allowed
BR = re.compile(r'^[0-9a-f]{8}\s+(b|b\.\w+|cbz|cbnz|tbz|tbnz)\s')
def mask(lines):
    out = []
    for l in lines:
        if BR.match(l): l = re.sub(r'^[0-9a-f]{8}', 'W', l)
        if re.search(r'\b(?:ldr|str|ldrb|strb|ldrh|strh|ldp|stp|ldrsw)\b.*\[x\d+,#-?\d+\]', l):
            l = re.sub(r'^[0-9a-f]{8}', 'W', re.sub(r'(\[x\d+,#)-?\d+\]', r'\1I]', l))
        out.append(l)
    return out
import difflib
def explain(k, a, b):
    """True if the only differences are the permitted ones."""
    ins = 0
    for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, mask(a), mask(b), autojunk=False).get_opcodes():
        if tag == 'equal': continue
        if tag == 'insert' and j2 - j1 == 1 and re.search(r'\bstr\b', b[j1]): ins += 1; continue
        return False
    return ins <= ALLOWED[k]
def funcs(path):
    txt = subprocess.run([OD, "-d", "-r", path], capture_output=True, text=True).stdout
    d, cur = {}, None
    for l in txt.splitlines():
        m = re.match(r'^[0-9a-f]+ <(.+)>:$', l)
        if m: cur = m.group(1); d[cur] = []; continue
        if cur is None or not l.strip(): continue
        if re.match(r'^\s*[0-9a-f]+:\s+[0-9a-f]{8}\s', l):
            l = re.sub(r'^\s*[0-9a-f]+:\s*', '', l)
            mm = re.match(r'([0-9a-f]{8})\s+(bl?|b\.\w+|cbz|cbnz|tbz|tbnz)\s+.*?<([^>+]+)(\+0x[0-9a-f]+)?>', l)
            if mm and mm.group(2) in ("bl", "b"):
                l = "%s %s <%s>" % (mm.group(2), "", mm.group(3))      # drop encoded displacement and offset
            l = re.sub(r'\+0x[0-9a-f]+', '+X', l)
            l = re.sub(r'\b0x[0-9a-f]+\b(?=\s*<)', 'A', l)
            l = re.sub(r'(\.\w+?)\.\d+\b', r'\1.N', l)
            l = re.sub(r'\b[0-9a-f]+ <', 'A <', l)
            d[cur].append(l.strip())
        else:
            d[cur].append(re.sub(r'\+0x[0-9a-f]+', '+X', re.sub(r'^\s*[0-9a-f]+:\s*', '', l)).strip())
    return d
bad = 0
for f in sorted(os.listdir(A)):
    if not f.endswith(".o") or f == "built-in.o": continue
    pa, pb = os.path.join(A, f), os.path.join(B, f)
    if not os.path.exists(pb): print("MISSING in E6d:", f); bad = 1; continue
    if f == "msm_flash.o": continue                        # link of msm_flash_hill.o (+ hill_nvm.o): compared via its parts
    a, b = funcs(pa), funcs(pb)
    diff = sorted(k for k in set(a) | set(b) if a.get(k) != b.get(k))
    extra = [k for k in diff if k not in ALLOWED or not explain(k, a[k], b[k])]
    print("%-28s funcs=%-3d differing=%s%s" % (f, len(a), diff or "-", "  <-- UNEXPECTED" if extra else ""))
    if extra: bad = 1
sys.exit(bad)
