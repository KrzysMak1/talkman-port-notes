#!/usr/bin/env python3
"""cmp-symbols.py NM VMLINUX_E6 VMLINUX_E6D: whole-kernel symbol/size comparison. Exit 1 on unexpected differences."""
import re, subprocess, sys, collections
NM, A, B = sys.argv[1:4]
def syms(p):
    c = collections.Counter()
    for l in subprocess.run([NM, "-S", p], capture_output=True, text=True).stdout.splitlines():
        f = l.split()
        if len(f) != 4: continue
        name = re.sub(r'\.\d+$', '', f[3])
        if name.startswith("e843419@"): continue          # linker erratum veneers (addresses)
        c[(name, f[2], int(f[1], 16))] += 1
    return c
a, b = syms(A), syms(B)
new = b - a; gone = a - b
ok_new = re.compile(r'^(hill_nvm|__param_(str_)?hill_nvm|talkman_hill_ctrl$|hx$|__func__$|CSWTCH$)')
bad = 0
for k in sorted(new):
    if k[0] == "msm_flash_platform_probe": print("size change (expected, +4 = one store): %s %#x -> %s" % (k[0], [g for g in gone if g[0] == k[0]][0][2], hex(k[2]))); continue
    if not ok_new.match(k[0]): print("UNEXPECTED new/changed:", k); bad = 1
for k in sorted(gone):
    if k[0] in ("msm_flash_platform_probe",): continue
    if ok_new.match(k[0]) and k[0] in ("CSWTCH",): continue
    print("UNEXPECTED removed/changed:", k); bad = 1
added = sorted({k[0] for k in new if ok_new.match(k[0])})
print("added symbols:", ", ".join(added))
print("total symbols E6=%d E6d=%d" % (sum(a.values()), sum(b.values())))
sys.exit(bad)
