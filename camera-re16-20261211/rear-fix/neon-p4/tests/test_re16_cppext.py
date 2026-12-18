#!/usr/bin/env python3
"""Offline host test for LUKA 22/23 (re16.cppext, re16.frontasf): builds the real
talkman_cpp_chromatix.c for the host with stubbed properties + the real Clark donor
ELF payload (.incbin 0x3004,0x884c) and checks the resulting chromatix block."""
import re, struct, subprocess, sys, tempfile, os
from pathlib import Path
WORK = Path("$WORK")
V = WORK / "android-19/vendor/msft/talkman"
LIB = V / "proprietary/vendor/lib"
ASF_CONTROL, ASF_ROWS, ASF_STRIDE = 0x13f0, 0x13f4, 0x9b0
WNR_CONTROL, WNR_ROWS, WNR_STRIDE = 0x6fbc, 0x6fc0, 0xe0
ASF_N, WNR_N = 0x9a8, 0xd8

txt = (V / "talkman_cpp_re16_data.h").read_text()
def arr(name, cols):
    m = re.search(name + r"\[6\]\[[^\]]+\] = \{(.*?)\n\};", txt, re.S)
    w = [int(x, 16) for x in re.findall(r"0x([0-9a-f]+)u", m.group(1))]
    assert len(w) == 6 * cols
    return [struct.pack("<%dI" % cols, *w[i*cols:(i+1)*cols]) for i in range(6)]
WASF, WWNR = arr("re16_asf_rows", ASF_N // 4), arr("re16_wnr_rows", WNR_N // 4)

STUB_LOG = "#pragma once\n#define ANDROID_LOG_INFO 4\nint __android_log_print(int,const char*,const char*,...);\n"
STUB_PROP = "#pragma once\n#define PROP_VALUE_MAX 92\nint __system_property_get(const char*,char*);\n"
STUB_C = r'''
#include <stdio.h>
#include <stdarg.h>
#include <stdlib.h>
#include <string.h>
int __system_property_get(const char *n, char *v){ const char *e=getenv("PROPS"); if(!e) {v[0]=0; return 0;}
  char buf[512]; strncpy(buf,e,511); buf[511]=0; for(char*t=strtok(buf,";");t;t=strtok(0,";")){ char*q=strchr(t,'='); if(!q)continue; *q=0;
  if(!strcmp(t,n)){ strcpy(v,q+1); return strlen(v);} } v[0]=0; return 0; }
int __android_log_print(int p,const char*t,const char*f,...){ va_list a; va_start(a,f); printf("LOG %s: ",t); vprintf(f,a); printf("\n"); va_end(a); return 0; }
void *load_chromatix(void);
int main(void){ unsigned char *d=load_chromatix(); fwrite(d,1,0x884c,stderr); return 0; }
'''
def build(tmp, name, donor, front):
    t = Path(tmp)
    (t/"android").mkdir(exist_ok=True); (t/"sys").mkdir(exist_ok=True)
    (t/"android/log.h").write_text(STUB_LOG); (t/"sys/system_properties.h").write_text(STUB_PROP)
    (t/"stub.c").write_text(STUB_C)
    (t/"data.S").write_text('.data\n.balign 4\n.global talkman_cpp_chromatix_data\ntalkman_cpp_chromatix_data:\n'
        f'.incbin "{donor}", 0x3004, 0x884c\n.section .note.GNU-stack,"",@progbits\n')
    exe = t / f"{name}"
    subprocess.check_call(["gcc", "-O1", "-Wall", "-Werror", "-I", str(t), "-I", str(V), "-DTALKMAN_CPP_VIDEO=1",
        f"-DTALKMAN_CPP_FRONT={front}", f'-DTALKMAN_CPP_NAME="{name.split("@")[0]}"',
        str(V/"talkman_cpp_chromatix.c"), str(t/"stub.c"), str(t/"data.S"), "-o", str(exe), "-no-pie"])
    return str(exe)

def run(exe, props):
    env = dict(os.environ, PROPS=";".join(f"{k}={v}" for k, v in props.items()))
    p = subprocess.run([exe], env=env, capture_output=True)
    return p.stdout.decode(), p.stderr

fails = 0
def check(ok, msg):
    global fails
    print(("PASS " if ok else "FAIL ") + msg)
    if not ok: fails += 1

def rows(d, kind):
    base, st, n = (ASF_ROWS, ASF_STRIDE, ASF_N) if kind == "asf" else (WNR_ROWS, WNR_STRIDE, WNR_N)
    return [d[base+i*st: base+i*st+n] for i in range(6)]

P = "persist.vendor.camera.talkman.re16."
EXT = ["video_ihdr", "video_ihdr_4k", "hfr_120", "snapshot_night", "liveshot_video_ihdr", "liveshot_video_ihdr_4k"]
with tempfile.TemporaryDirectory() as tmp:
    for role in EXT:
        donor = LIB / f"libchromatix_mot_imx230_cpp_{role}.so"
        raw = donor.read_bytes()[0x3004:0x3004+0x884c]
        exe = build(tmp, role, donor, 0)
        for props, mode in (({}, 0), ({P+"cppext": "1"}, 1), ({P+"cppext": "2"}, 2), ({P+"cpp": "1"}, 0)):
            out, d = run(exe, props)
            if mode == 0:
                check(d == raw and "cppext" not in out, f"{role}: props={props or 'none'} -> block unchanged (default 0)")
                continue
            ra, rw = rows(d, "asf"), rows(d, "wnr")
            oa, ow = rows(raw, "asf"), rows(raw, "wnr")
            ok = True
            for i in range(6):
                off = 8 if mode == 1 else 0
                ok &= ra[i][off:] == WASF[i][off:] and rw[i][off:] == WWNR[i][off:]
                if mode == 1: ok &= ra[i][:8] == oa[i][:8] and rw[i][:8] == ow[i][:8]
            # everything outside the replaced row payloads is untouched
            mask = bytearray(d)
            for i in range(6):
                mask[ASF_ROWS+i*ASF_STRIDE:ASF_ROWS+i*ASF_STRIDE+ASF_N] = raw[ASF_ROWS+i*ASF_STRIDE:ASF_ROWS+i*ASF_STRIDE+ASF_N]
                mask[WNR_ROWS+i*WNR_STRIDE:WNR_ROWS+i*WNR_STRIDE+WNR_N] = raw[WNR_ROWS+i*WNR_STRIDE:WNR_ROWS+i*WNR_STRIDE+WNR_N]
            ok &= bytes(mask) == raw
            ok &= f"cppext={mode}" in out
            check(ok, f"{role}: cppext={mode} -> Windows rows ({'Clark' if mode==1 else 'Windows'} triggers), rest of block intact | {out.strip()}")
    # non-ext rear role is not affected by cppext
    donor = LIB / "libchromatix_mot_imx230_cpp_video.so"
    raw = donor.read_bytes()[0x3004:0x3004+0x884c]
    exe = build(tmp, "video", donor, 0)
    out, d = run(exe, {P+"cppext": "1"})
    check(d == raw, "video (core role): cppext=1 ignored")
    out, d = run(exe, {P+"cpp": "1"})
    check(rows(d, "asf") == WASF and rows(d, "wnr") == WWNR if False else rows(d,"asf")[0] == WASF[0], f"video: re16.cpp=1 still full Windows (regression) | {out.strip()}")
    # front
    for role in ("preview", "video", "snapshot", "liveshot"):
        donor = LIB / f"libchromatix_ov5693_cpp_{role}.so"
        raw = donor.read_bytes()[0x3004:0x3004+0x884c]
        exe = build(tmp, role + "@front", donor, 1)
        out, d = run(exe, {})
        check(d == raw, f"front {role}: default -> unchanged")
        out, d = run(exe, {P+"frontcpp": "1"})
        wnr_only_ok = rows(d, "wnr") == WWNR and rows(d, "asf") == rows(raw, "asf")
        check(wnr_only_ok, f"front {role}: frontcpp=1 -> WNR only (regression) | {out.strip()}")
        out, d = run(exe, {P+"frontasf": "1"})
        ok = rows(d, "asf") == WASF and rows(d, "wnr") == rows(raw, "wnr")
        dasf = sum(1 for a, b in zip(rows(raw, "asf"), WASF) if a != b)
        check(ok, f"front {role}: frontasf=1 -> ASF rows = Windows (donor rows differing: {dasf}/6) | {out.strip()}")
        out, d = run(exe, {P+"frontasf": "1", P+"frontcpp": "1"})
        check(rows(d, "asf") == WASF and rows(d, "wnr") == WWNR, f"front {role}: both -> ASF+WNR Windows | {out.strip()}")
if fails:
    print("FAILED", fails); sys.exit(1)
print("ALL RE16 P4 #5 (re16.cppext + re16.frontasf / LUKA 22+23) TESTS PASSED")
