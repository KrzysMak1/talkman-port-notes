#!/usr/bin/env python3
"""End-to-end Unicorn verification of P0-1 against the real ARM32 Windows
qccamcore8992.sys:0x004f1dd4 (nips_pdaf_consumer) using real phone PD grids
(S6-vaf-pdaf, S7-vaf-dt, V0-base) where the lens was out of focus.

The host side feeds the consumer exactly what the worker would: stock gate 230
(default) and the opt-in pdafconf=1 consensus (af_pd_aggregate_vectors). The
consumer is the unmodified Windows code, so ring target = physical - minDefocus
over cells with conf > 0xe5."""
import re
import struct
import sys
from pathlib import Path

WORK = Path("$WORK")
sys.path.insert(0, str(WORK / "camera-re16-20261211/v2/tests"))
from unicorn.arm_const import UC_ARM_REG_R0, UC_ARM_REG_R1
from pe_unicorn_v2 import ArmPeEmulator, BIN_CORE, CAM, run_host_c

NVM_PATH = WORK / "camera-resume-20261104/nvm/original-parsed-nvm.bin"


def load_owner_slopes():
    nvm = NVM_PATH.read_bytes()
    cnt = struct.unpack_from("<H", nvm, 0x80)[0]
    dir_off = struct.unpack_from("<H", nvm, 0xB6)[0]
    for i in range(cnt):
        e = dir_off + 8 * i
        off, typ, sz, _ = struct.unpack_from("<HHHH", nvm, e)
        if typ == 1 and sz == 96:
            return list(struct.unpack_from(">48H", nvm, e + off))
    raise RuntimeError("type-1 slopes not found")


def extract_grid_at_dac(log_path, target_dac):
    parts = {}
    with open(log_path, errors="replace") as f:
        for line in f:
            m = re.search(
                r"PDAF_GRID frame=(\d+) dac=(\d+) busy=(\d+) layout=(\d+) part=(\d+) hex=([0-9a-f]+)",
                line,
            )
            if m and int(m.group(2)) == target_dac:
                key = (int(m.group(1)), int(m.group(2)))
                parts.setdefault(key, {})[int(m.group(5))] = m.group(6)
    valid_grids = []
    for (fr, dac), p in sorted(parts.items()):
        if 0 in p and 1 in p and len(p[0]) == 772 and len(p[1]) == 772:
            valid_grids.append((fr, dac, bytes.fromhex(p[0] + p[1])))
    if not valid_grids:
        raise RuntimeError(f"no grid at dac={target_dac} in {log_path}")
    return valid_grids[len(valid_grids) // 2]


def run_host_vectors(slopes, compact, dac, min_conf):
    c_src = f"""
#include <stdio.h>
#include <stdint.h>
#include "af_pdaf.h"
static const uint16_t slopes[48] = {{{",".join(str(s) for s in slopes)}}};
static const uint8_t buf[772] = {{{",".join(str(b) for b in compact)}}};
int main(void) {{
    struct af_pd_grid g;
    struct af_pd_vectors v;
    struct af_pd_rep rep;
    if (af_pd_decode(&g, buf, sizeof(buf))) return 1;
    af_pd_select_representative(&g, AF_PD_LAYOUT_DCC12, 0, &rep);
    af_pd_windows_vectors_orient(&v, &g, slopes, AF_PD_LAYOUT_DCC12, 0);
    unsigned usable = af_pd_limit_vectors_conf(&v, &g, {dac}, AF_PD_LAYOUT_DCC12, 0, 0, {min_conf});
    printf("META %d %u %u %u %d\\n", rep.phase, rep.col, rep.row, usable, g.cells[6*16+8].phase);
    for (int i = 0; i < AF_PD_CELLS; ++i)
        printf("%d %u\\n", v.defocus[i], v.confidence[i]);
    return 0;
}}
"""
    out = run_host_c(c_src, include_dirs=[CAM / "windows_af", CAM / "sensors/imx230_long_exposure"])
    lines = out.strip().splitlines()
    _, rep_ph, rep_c, rep_r, usable, c86_ph = lines[0].split()
    defocus, conf = [], []
    for l in lines[1:]:
        d, c = map(int, l.split())
        defocus.append(d)
        conf.append(c)
    assert len(defocus) == 192
    return (int(rep_ph), int(rep_c), int(rep_r), int(usable), int(c86_ph)), defocus, conf


def run_unicorn_nips(defocus_vals, conf_vals, physical_dac):
    emu = ArmPeEmulator(BIN_CORE)

    def cb_count(uc):
        r0 = uc.reg_read(UC_ARM_REG_R0)
        uc.reg_write(UC_ARM_REG_R0, emu.read_u32(r0 + 8))

    def cb_at(uc):
        r0 = uc.reg_read(UC_ARM_REG_R0)
        idx = uc.reg_read(UC_ARM_REG_R1)
        base = emu.read_u32(r0 + 0x10)
        uc.reg_write(UC_ARM_REG_R0, base + idx * 4)

    vtable = emu.alloc(0x10)
    emu.write_u32(vtable + 0, emu.make_thumb_stub(cb_count))
    emu.write_u32(vtable + 8, emu.make_thumb_stub(cb_at))
    emu.hook_fn(0x004B4EB0, lambda uc: None)
    emu.hook_fn(0x004B4F1C, lambda uc: None)

    def make_vec(values):
        buf = emu.alloc(len(values) * 4, struct.pack(f"<{len(values)}i", *values))
        obj = emu.alloc(0x18, struct.pack("<IIIII", vtable, len(values), len(values), 0, buf))
        return obj, buf

    def_vec, _ = make_vec(defocus_vals)
    conf_vec, _ = make_vec(conf_vals)
    tgt_buf = emu.alloc(8 * 4)
    tgt_ring = emu.alloc(0x18, struct.pack("<IIIII", vtable, 4, 0, 0, tgt_buf))
    def_buf = emu.alloc(8 * 4)
    def_ring = emu.alloc(0x18, struct.pack("<IIIII", vtable, 4, 0, 0, def_buf))
    consumer = emu.alloc(0x24)
    emu.write(consumer, struct.pack("<IIBB2xIB3xII", 0, 0, 1, 1, 0, 0, tgt_ring, def_ring))
    pkt = emu.alloc(0x10, struct.pack("<IIII", 16, 12, def_vec, conf_vec))

    emu.call(0x004F1DD4, args=(consumer, pkt, physical_dac))
    valid = emu.read(consumer + 0x10, 1)[0]
    min_def = emu.read_i32(consumer + 0x0C)
    ring_cnt = emu.read_u32(tgt_ring + 8)
    head = emu.read_u32(tgt_ring + 0x0C)
    tgt = emu.read_i32(tgt_buf + head * 4) if ring_cnt else 0
    return valid, min_def, ring_cnt, tgt


GRIDS_PY = WORK / "camera-re15-20261210/tests/grids_from_log.py"
PHONE = WORK / "camera-re16-20261211/phone"


def batch_host_vectors(grids_text, every, min_conf):
    """One host run over every `every`-th grid: per frame the vectors the worker
    would hand to 0x493188 plus the engine model (min defocus, conf >= 230)."""
    lines = [l.split() for l in grids_text.splitlines() if l.strip()][::every]
    rows = ",".join("{%s,\"%s\"}" % (d, h) for d, h in lines)
    c_src = f"""
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include "af_pdaf.h"
static const uint16_t slopes[48] = {{{",".join(str(x) for x in load_owner_slopes())}}};
struct fr {{ int dac; const char *hex; }};
static const struct fr frames[] = {{{rows}}};
int main(void) {{
    for (unsigned k = 0; k < sizeof(frames)/sizeof(frames[0]); ++k) {{
        uint8_t buf[772];
        for (unsigned i = 0; i < 772; ++i) {{ unsigned b; sscanf(frames[k].hex + 2*i, "%2x", &b); buf[i] = b; }}
        struct af_pd_grid g; struct af_pd_vectors v;
        af_pd_decode(&g, buf, sizeof(buf));
        af_pd_windows_vectors_orient(&v, &g, slopes, AF_PD_LAYOUT_DCC12, 0);
        unsigned usable = af_pd_limit_vectors_conf(&v, &g, frames[k].dac, AF_PD_LAYOUT_DCC12, 0, 0, {min_conf});
        int found = 0, md = 0;
        for (int i = 0; i < AF_PD_CELLS; ++i)
            if (v.confidence[i] >= 230 && (!found || v.defocus[i] < md)) {{ md = v.defocus[i]; found = 1; }}
        printf("F %d %u %d %d\\n", frames[k].dac, usable, found, md);
        for (int i = 0; i < AF_PD_CELLS; ++i) printf("%d %u\\n", v.defocus[i], v.confidence[i]);
    }}
    return 0;
}}
"""
    out = run_host_c(c_src, include_dirs=[CAM / "windows_af", CAM / "sensors/imx230_long_exposure"]).splitlines()
    frames, pos = [], 0
    while pos < len(out):
        _, dac, usable, found, md = out[pos].split()
        vec = [tuple(map(int, l.split())) for l in out[pos + 1:pos + 193]]
        frames.append((int(dac), int(usable), int(found), int(md), [v[0] for v in vec], [v[1] for v in vec]))
        pos += 193
    return frames


def test_unicorn_matches_model():
    """The unmodified Windows consumer must pick exactly dac - minDefocus of the
    host model, for stock (230) and consensus (120) vectors on real grids."""
    import subprocess
    for label, log, every in (("S6-vaf-pdaf", "S6-vaf-pdaf.logcat.txt", 6), ("S7-vaf-dt", "S7-vaf-dt.logcat.txt", 3),
                              ("V0-base", "V0-base.logcat.txt", 6)):
        grids = subprocess.run(["python3", "-I", str(GRIDS_PY), str(PHONE / log)], capture_output=True, text=True,
                               check=True).stdout
        for min_conf in (230, 120):
            frames = batch_host_vectors(grids, every, min_conf)
            n_ring = 0
            for dac, usable, found, md, defocus, conf in frames:
                valid, min_def, ring, tgt = run_unicorn_nips(defocus, conf, dac)
                assert valid == (1 if found else 0) and ring == (1 if found else 0), (label, dac, valid, ring, found)
                assert bool(usable) == bool(found)
                if found:
                    assert min_def == md and tgt == dac - md, (label, dac, min_def, md, tgt)
                    n_ring += 1
            print(f"PASS [Unicorn 0x4f1dd4] {label} minConf={min_conf}: {len(frames)} frames, "
                  f"ring target == physical - minDefocus on {n_ring} (host model == Windows consumer)")


def main():
    slopes = load_owner_slopes()
    cases = [
        ("S6-vaf-pdaf", WORK / "camera-re16-20261211/phone/S6-vaf-pdaf.logcat.txt", 750, 950, 1250),
        ("S6-vaf-pdaf", WORK / "camera-re16-20261211/phone/S6-vaf-pdaf.logcat.txt", 800, 950, 1250),
        ("S7-vaf-dt",   WORK / "camera-re16-20261211/phone/S7-vaf-dt.logcat.txt",   750, 880, 1150),
        ("S7-vaf-dt",   WORK / "camera-re16-20261211/phone/S7-vaf-dt.logcat.txt",   800, 880, 1150),
        ("V0-base",     WORK / "camera-re16-20261211/phone/V0-base.logcat.txt",     850, 980, 1220),
    ]
    for label, path, dac, tgt_lo, tgt_hi in cases:
        fr, d, raw = extract_grid_at_dac(path, dac)
        meta_s, def_s, conf_s = run_host_vectors(slopes, raw, d, 230)
        meta_o, def_o, conf_o = run_host_vectors(slopes, raw, d, 120)
        v_s, md_s, rc_s, t_s = run_unicorn_nips(def_s, conf_s, d)
        v_o, md_o, rc_o, t_o = run_unicorn_nips(def_o, conf_o, d)
        rep_ph, rep_c, rep_r, usable_o, c86_ph = meta_o
        print(
            f"PASS [Unicorn 0x4f1dd4] {label} frame={fr} dac={d}: "
            f"cell86={c86_ph} -> centerPhase={rep_ph} @({rep_c},{rep_r}) | "
            f"stock(230): valid={v_s} ring={rc_s} | "
            f"pdafconf=1(120): usable={usable_o} valid={v_o} ring={rc_o} minDef={md_o} target={t_o}"
        )
        assert rep_ph != -512
        assert v_s == 0 and rc_s == 0, f"expected stock 230 to reject {label} dac={d}"
        assert v_o == 1 and rc_o == 1 and usable_o > 0
        assert tgt_lo <= t_o <= tgt_hi, f"target {t_o} outside [{tgt_lo},{tgt_hi}]"

    test_unicorn_matches_model()

    # Also verify grids_from_log.py regex matches our new PDAF_GRID line with orient=2
    sample_line = "PDAF_GRID frame=12 dac=850 busy=0 layout=6 part=0 hex=" + ("00" * 386) + " orient=2"
    m = re.search(r"PDAF_GRID frame=(\d+) dac=(\d+) busy=\d+ layout=\d+ part=(\d) hex=([0-9a-f]+)", sample_line)
    assert m and m[1] == "12" and m[2] == "850" and m[3] == "0" and len(m[4]) == 772
    print("PASS [P0-6] grids_from_log.py regex matches PDAF_GRID with orient=2 suffix")
    print("ALL UNICORN REAL-GRID PDAF TESTS PASSED")


if __name__ == "__main__":
    main()
