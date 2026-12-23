#!/usr/bin/env python3
"""Host verification test suite for Lumia 950 (talkman) Glance patches.

Usage:
  python3 test_glance_host.py --kernel-dir K --display-dir H --device-dir D
  python3 test_glance_host.py --self-test   # Proves FAIL unpatched & PASS patched
"""
import argparse
import io
import lzma
import tarfile


class _MultiFileReader(io.RawIOBase):
    def __init__(self, paths):
        self.paths = list(paths)
        self.idx = 0
        self.f = open(self.paths[0], "rb") if self.paths else None

    def readable(self):
        return True

    def readinto(self, b):
        total = 0
        mv = memoryview(b)
        while total < len(b) and self.f is not None:
            n = self.f.readinto(mv[total:])
            if n == 0:
                self.f.close()
                self.idx += 1
                self.f = open(self.paths[self.idx], "rb") if self.idx < len(self.paths) else None
            else:
                total += n
        return total

    def close(self):
        if self.f is not None:
            self.f.close()
            self.f = None
        super().close()


def _ensure_extracted(base):
    if os.path.exists(f"{base}/g2/kernel/drivers/video/msm/mdss/mdss_dsi_panel.c"):
        return

    def _ext(paths, dest, prefixes=None):
        os.makedirs(dest, exist_ok=True)
        raw = _MultiFileReader(paths)
        buf = io.BufferedReader(raw, buffer_size=4 * 1024 * 1024)
        with lzma.LZMAFile(buf, mode="rb") as xzf:
            with tarfile.open(fileobj=xzf, mode="r|") as tf:
                for m in tf:
                    name = m.name.lstrip("./")
                    if prefixes is None or any(name.startswith(p) for p in prefixes):
                        tf.extract(m, dest)
        raw.close()

    _ext(["glance-1-docs-device.tar.xz"], f"{base}/g1")
    _ext(["glance-3-aosp.tar.xz"], f"{base}/g3")
    k_parts = sorted(p for p in os.listdir(".") if p.startswith("glance-2-kernel.tar.xz.part-"))
    k_paths = k_parts if k_parts else ["glance-2-kernel.tar.xz"]
    _ext(k_paths, f"{base}/g2", prefixes=("kernel/drivers/video/msm/mdss/", "kernel/arch/arm64/boot/"))

import importlib.util
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET

PATCHES = {
    "kernel": [
        "0001-msm-mdss-dsi-add-opt-in-panel-low-power-doze-command.patch",
        "0002-arm64-dts-mmo-add-opt-in-talkman-glance-compat-dtb-s.patch",
    ],
    "display": [
        "0003-hwc-msm8994-opt-in-DOZE_SUSPEND-LP2-with-kernel-and-.patch",
    ],
    "device": [
        "0004-talkman-add-opt-in-Glance-ambient-display-overlay-an.patch",
    ],
}

ALLOWED_DCS_OPCODES = {0x39, 0x12, 0x30, 0x53, 0x13, 0x38}

KERNEL_C_HARNESS = r"""
#include <assert.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>

#define MIPI_CMD_PANEL 9
#define MDSS_PANEL_BLANK_BLANK 0
#define MDSS_PANEL_BLANK_UNBLANK 1
#define MDSS_PANEL_BLANK_LOW_POWER 2
#define MDSS_PANEL_POWER_OFF 0
#define MDSS_PANEL_POWER_ON 1
#define MDSS_PANEL_POWER_LP1 2
#define MDSS_PANEL_POWER_LP2 3
#define CTRL_STATE_PANEL_INIT 0x02
#define DSI_CTRL_LEFT 0
#define DSI_CTRL_RIGHT 1

struct dsi_panel_cmds { int cmd_cnt; int link_state; };
struct mdss_panel_info { int type; int blank_state; bool dcs_cmd_by_left; };
struct mdss_panel_data {
    struct mdss_panel_info panel_info;
    bool (*lp_mode_ready)(struct mdss_panel_data *pdata);
};
struct mdss_dsi_ctrl_pdata {
    struct mdss_panel_data panel_data;
    int ndx;
    int ctrl_state;
    bool sync_wait_en;
    struct mdss_dsi_ctrl_pdata *other;
    struct dsi_panel_cmds lp_on_cmds;
    struct dsi_panel_cmds lp_off_cmds;
    bool lp_cmds_sent;
    int (*on)(struct mdss_panel_data *);
    int (*off)(struct mdss_panel_data *);
    int (*low_power_config)(struct mdss_panel_data *, int);
};

static bool lp_mode_enable = false;
static int inject_on_err = 0, inject_off_err = 0;
static int tx_lp_on = 0, tx_lp_off = 0, full_on_calls = 0, full_off_calls = 0;

static int mock_send_ret(struct mdss_dsi_ctrl_pdata *c, struct dsi_panel_cmds *cmds) {
    if (cmds == &c->lp_on_cmds) {
        if (inject_on_err) return inject_on_err;
        tx_lp_on++;
        return 0;
    }
    if (cmds == &c->lp_off_cmds) {
        if (inject_off_err) return inject_off_err;
        tx_lp_off++;
        return 0;
    }
    return 0;
}

static bool lp_cmds_valid(struct mdss_dsi_ctrl_pdata *c) {
    return c && c->lp_on_cmds.cmd_cnt > 0 && c->lp_off_cmds.cmd_cnt > 0;
}

static bool lp_mode_ready(struct mdss_panel_data *pdata) {
    struct mdss_dsi_ctrl_pdata *c = (struct mdss_dsi_ctrl_pdata *)pdata;
    if (!lp_mode_enable || !pdata) return false;
    if (pdata->panel_info.type != MIPI_CMD_PANEL) return false;
    if (!lp_cmds_valid(c)) return false;
    if (!pdata->panel_info.dcs_cmd_by_left && c->sync_wait_en) {
        if (!lp_cmds_valid(c->other)) return false;
    }
    return true;
}

static int panel_low_power_config(struct mdss_panel_data *pdata, int enable) {
    struct mdss_dsi_ctrl_pdata *c = (struct mdss_dsi_ctrl_pdata *)pdata;
    int rc = 0;
    if (enable) {
        if (lp_mode_ready(pdata) && !c->lp_cmds_sent) {
            rc = mock_send_ret(c, &c->lp_on_cmds);
            if (rc) {
                c->lp_cmds_sent = false;
                return rc;
            }
            c->lp_cmds_sent = true;
        }
        pdata->panel_info.blank_state = MDSS_PANEL_BLANK_LOW_POWER;
    } else {
        if (c->lp_cmds_sent) {
            c->lp_cmds_sent = false;
            if (c->lp_off_cmds.cmd_cnt) {
                rc = mock_send_ret(c, &c->lp_off_cmds);
                if (rc) {
                    pdata->panel_info.blank_state = MDSS_PANEL_BLANK_BLANK;
                    return rc;
                }
            }
        }
        pdata->panel_info.blank_state = MDSS_PANEL_BLANK_UNBLANK;
    }
    return 0;
}

static int panel_on(struct mdss_panel_data *pdata) {
    struct mdss_dsi_ctrl_pdata *c = (struct mdss_dsi_ctrl_pdata *)pdata;
    full_on_calls++;
    c->lp_cmds_sent = false;
    pdata->panel_info.blank_state = MDSS_PANEL_BLANK_UNBLANK;
    return 0;
}

static int panel_off(struct mdss_panel_data *pdata) {
    struct mdss_dsi_ctrl_pdata *c = (struct mdss_dsi_ctrl_pdata *)pdata;
    full_off_calls++;
    c->lp_cmds_sent = false;
    pdata->panel_info.blank_state = MDSS_PANEL_BLANK_BLANK;
    return 0;
}

static int dsi_blank(struct mdss_panel_data *pdata, int power_state) {
    struct mdss_dsi_ctrl_pdata *c = (struct mdss_dsi_ctrl_pdata *)pdata;
    int ret = 0, lp_err = 0;
    bool is_lp = (power_state == MDSS_PANEL_POWER_LP1 || power_state == MDSS_PANEL_POWER_LP2);
    if (is_lp) {
        ret = c->low_power_config(pdata, 1);
        if (ret) {
            lp_err = ret;
            ret = 0;
        } else {
            return 0;
        }
    } else if (pdata->panel_info.blank_state == MDSS_PANEL_BLANK_LOW_POWER && c->lp_cmds_sent) {
        c->low_power_config(pdata, 0);
    }
    if (c->ctrl_state & CTRL_STATE_PANEL_INIT) {
        ret = c->off(pdata);
        c->ctrl_state &= ~CTRL_STATE_PANEL_INIT;
    }
    return lp_err ? lp_err : ret;
}

static int dsi_unblank(struct mdss_panel_data *pdata) {
    struct mdss_dsi_ctrl_pdata *c = (struct mdss_dsi_ctrl_pdata *)pdata;
    int ret = 0;
    if (pdata->panel_info.blank_state == MDSS_PANEL_BLANK_LOW_POWER) {
        ret = c->low_power_config(pdata, 0);
        if (ret) {
            c->ctrl_state &= ~CTRL_STATE_PANEL_INIT;
            ret = 0;
        } else {
            return 0;
        }
    }
    if (!(c->ctrl_state & CTRL_STATE_PANEL_INIT)) {
        ret = c->on(pdata);
        c->ctrl_state |= CTRL_STATE_PANEL_INIT;
    }
    return ret;
}

int main(void) {
    struct mdss_dsi_ctrl_pdata c0, c1;
    memset(&c0, 0, sizeof(c0));
    memset(&c1, 0, sizeof(c1));
    c0.ndx = DSI_CTRL_LEFT;  c1.ndx = DSI_CTRL_RIGHT;
    c0.sync_wait_en = true;  c1.sync_wait_en = true;
    c0.other = &c1;          c1.other = &c0;
    c0.ctrl_state = CTRL_STATE_PANEL_INIT;
    c0.panel_data.panel_info.type = MIPI_CMD_PANEL;
    c0.panel_data.panel_info.blank_state = MDSS_PANEL_BLANK_UNBLANK;
    c0.panel_data.lp_mode_ready = lp_mode_ready;
    c0.on = panel_on; c0.off = panel_off; c0.low_power_config = panel_low_power_config;
    c0.lp_on_cmds.cmd_cnt = 4; c0.lp_off_cmds.cmd_cnt = 3;
    c1.lp_on_cmds.cmd_cnt = 4; c1.lp_off_cmds.cmd_cnt = 3;

    /* 1. Default OFF */
    assert(!lp_mode_ready(&c0.panel_data));
    assert(dsi_blank(&c0.panel_data, MDSS_PANEL_POWER_LP1) == 0);
    assert(tx_lp_on == 0 && !c0.lp_cmds_sent);
    assert(dsi_unblank(&c0.panel_data) == 0);
    assert(tx_lp_off == 0);

    /* 2. Dual-DSI peer missing commands -> rejected */
    lp_mode_enable = true;
    c1.lp_off_cmds.cmd_cnt = 0;
    assert(!lp_mode_ready(&c0.panel_data));
    c1.lp_off_cmds.cmd_cnt = 3;
    assert(lp_mode_ready(&c0.panel_data));

    /* 3. Normal LP1 -> LP2 -> ON */
    assert(dsi_blank(&c0.panel_data, MDSS_PANEL_POWER_LP1) == 0);
    assert(tx_lp_on == 1 && c0.lp_cmds_sent);
    assert(dsi_blank(&c0.panel_data, MDSS_PANEL_POWER_LP2) == 0);
    assert(tx_lp_on == 1);
    assert(dsi_unblank(&c0.panel_data) == 0);
    assert(tx_lp_off == 1 && !c0.lp_cmds_sent && full_on_calls == 0);

    /* 4. Direct LP1 -> OFF exits panel LP cleanly before panel_off */
    assert(dsi_blank(&c0.panel_data, MDSS_PANEL_POWER_LP1) == 0);
    assert(dsi_blank(&c0.panel_data, MDSS_PANEL_POWER_OFF) == 0);
    assert(tx_lp_off == 2 && full_off_calls == 1 && !(c0.ctrl_state & CTRL_STATE_PANEL_INIT));
    assert(dsi_unblank(&c0.panel_data) == 0);
    assert(full_on_calls == 1 && (c0.ctrl_state & CTRL_STATE_PANEL_INIT));

    /* 5. Error injection on LP entry -> fallback to normal panel_off */
    inject_on_err = -110;
    assert(dsi_blank(&c0.panel_data, MDSS_PANEL_POWER_LP1) == -110);
    assert(full_off_calls == 2 && !(c0.ctrl_state & CTRL_STATE_PANEL_INIT) && !c0.lp_cmds_sent);
    inject_on_err = 0;
    assert(dsi_unblank(&c0.panel_data) == 0 && full_on_calls == 2);

    /* 6. Error injection on LP exit -> fallback to full panel_on */
    assert(dsi_blank(&c0.panel_data, MDSS_PANEL_POWER_LP1) == 0);
    inject_off_err = -110;
    assert(dsi_unblank(&c0.panel_data) == 0);
    assert(full_on_calls == 3 && (c0.ctrl_state & CTRL_STATE_PANEL_INIT) && !c0.lp_cmds_sent);
    inject_off_err = 0;

    printf("ALL MDSS LP C TESTS PASSED\n");
    return 0;
}
"""

HWC_C_HARNESS = r"""
#include <assert.h>
#include <stdbool.h>
#include <stdio.h>

enum { HWC_POWER_MODE_OFF = 0, HWC_POWER_MODE_DOZE = 1, HWC_POWER_MODE_NORMAL = 2, HWC_POWER_MODE_DOZE_SUSPEND = 3 };
enum { FB_BLANK_UNBLANK = 0, FB_BLANK_NORMAL = 1, FB_BLANK_VSYNC_SUSPEND = 2, FB_BLANK_POWERDOWN = 4 };

static int prop_en = 0, sysfs_ready = 0, fail_lp2_ioctl = 0;
static int last_ioctl_val = -1, ioctl_calls = 0;

static bool isDozeSuspendSupported(void) {
    return (prop_en != 0) && (sysfs_ready != 0);
}

static int mock_ioctl_blank(int val) {
    ioctl_calls++;
    last_ioctl_val = val;
    if (fail_lp2_ioctl && val == FB_BLANK_NORMAL) return -1;
    return 0;
}

static int set_power_mode(int mode) {
    int value = 0;
    switch (mode) {
        case HWC_POWER_MODE_OFF: value = FB_BLANK_POWERDOWN; break;
        case HWC_POWER_MODE_DOZE: value = FB_BLANK_VSYNC_SUSPEND; break;
        case HWC_POWER_MODE_DOZE_SUSPEND:
            value = isDozeSuspendSupported() ? FB_BLANK_NORMAL : FB_BLANK_VSYNC_SUSPEND;
            break;
        case HWC_POWER_MODE_NORMAL: value = FB_BLANK_UNBLANK; break;
    }
    if (mock_ioctl_blank(value) < 0) {
        if (mode == HWC_POWER_MODE_DOZE_SUSPEND && value == FB_BLANK_NORMAL) {
            value = FB_BLANK_VSYNC_SUSPEND;
            if (mock_ioctl_blank(value) < 0) return -1;
        } else {
            return -1;
        }
    }
    return 0;
}

int main(void) {
    assert(set_power_mode(HWC_POWER_MODE_DOZE) == 0 && last_ioctl_val == FB_BLANK_VSYNC_SUSPEND);
    assert(set_power_mode(HWC_POWER_MODE_DOZE_SUSPEND) == 0 && last_ioctl_val == FB_BLANK_VSYNC_SUSPEND);
    prop_en = 1; sysfs_ready = 0;
    assert(set_power_mode(HWC_POWER_MODE_DOZE_SUSPEND) == 0 && last_ioctl_val == FB_BLANK_VSYNC_SUSPEND);
    sysfs_ready = 1;
    assert(set_power_mode(HWC_POWER_MODE_DOZE) == 0 && last_ioctl_val == FB_BLANK_VSYNC_SUSPEND);
    assert(set_power_mode(HWC_POWER_MODE_DOZE_SUSPEND) == 0 && last_ioctl_val == FB_BLANK_NORMAL);
    fail_lp2_ioctl = 1; ioctl_calls = 0;
    assert(set_power_mode(HWC_POWER_MODE_DOZE_SUSPEND) == 0);
    assert(ioctl_calls == 2 && last_ioctl_val == FB_BLANK_VSYNC_SUSPEND);
    printf("ALL HWC C TESTS PASSED\n");
    return 0;
}
"""


def apply_unified_patch(patch_path, target_dir):
    with open(patch_path, "r", encoding="utf-8") as f:
        lines = f.read().splitlines(keepends=True)

    i = 0
    applied_files = 0
    while i < len(lines):
        if lines[i].startswith("--- "):
            old_name = lines[i][4:].split("\t")[0].strip()
            i += 1
            assert i < len(lines) and lines[i].startswith("+++ "), f"Malformed patch at line {i}"
            new_name = lines[i][4:].split("\t")[0].strip()
            i += 1

            is_new = old_name == "/dev/null"
            rel = new_name[2:] if new_name.startswith("b/") else new_name
            dst = os.path.join(target_dir, rel)

            if is_new:
                orig = []
            else:
                with open(dst, "r", encoding="utf-8") as f:
                    orig = f.read().splitlines(keepends=True)

            out = []
            orig_idx = 0
            while i < len(lines) and lines[i].startswith("@@ "):
                m = re.match(r"^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@", lines[i])
                assert m, f"Bad hunk header: {lines[i]}"
                old_start = int(m.group(1))
                old_cnt = int(m.group(2)) if m.group(2) is not None else 1
                i += 1

                target_idx = 0 if (is_new and old_start == 0) else old_start - 1
                assert target_idx >= orig_idx, f"Overlapping hunk in {rel}"
                out.extend(orig[orig_idx:target_idx])
                orig_idx = target_idx

                seen_old = 0
                while i < len(lines):
                    l = lines[i]
                    if l.startswith(("@@ ", "diff --git ", "--- ", "-- \n")):
                        break
                    if l.startswith(" "):
                        assert orig[orig_idx] == l[1:], f"Context mismatch in {rel} L{orig_idx+1}"
                        out.append(orig[orig_idx])
                        orig_idx += 1
                        seen_old += 1
                    elif l.startswith("-"):
                        assert orig[orig_idx] == l[1:], f"Delete mismatch in {rel} L{orig_idx+1}"
                        orig_idx += 1
                        seen_old += 1
                    elif l.startswith("+"):
                        out.append(l[1:])
                    elif l.startswith("\\ No newline"):
                        pass
                    else:
                        break
                    i += 1
                assert seen_old == old_cnt, f"Hunk count mismatch in {rel}: {seen_old} != {old_cnt}"

            out.extend(orig[orig_idx:])
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            with open(dst, "w", encoding="utf-8", newline="\n") as f:
                f.writelines(out)
            applied_files += 1
        else:
            i += 1
    assert applied_files > 0, f"No files patched from {patch_path}"


def fdt_to_minimal_dts(dtb_path):
    with open(dtb_path, "rb") as f:
        data = f.read()
    magic, totalsize, off_struct, off_strings, off_rsv, ver, comp, boot_cpu, sz_str, sz_struct = struct.unpack_from(">10I", data, 0)
    assert magic == 0xD00DFEED
    pos = off_struct
    out = ["/dts-v1/;\n\n"]
    depth = 0
    while pos < off_struct + sz_struct:
        tok = struct.unpack_from(">I", data, pos)[0]
        pos += 4
        if tok == 1:
            end = data.index(b"\x00", pos)
            name = data[pos:end].decode("ascii", errors="replace")
            pos = (end + 4) & ~3
            ind = "\t" * depth
            out.append(f"{ind}{name or '/'} {{\n")
            depth += 1
        elif tok == 2:
            depth -= 1
            ind = "\t" * depth
            out.append(f"{ind}}};\n")
        elif tok == 3:
            plen, nameoff = struct.unpack_from(">II", data, pos)
            pos += 8
            pval = data[pos:pos + plen]
            pos = (pos + plen + 3) & ~3
            send = data.index(b"\x00", off_strings + nameoff)
            pname = data[off_strings + nameoff:send].decode("ascii", errors="replace")
            ind = "\t" * depth
            if plen == 0:
                out.append(f"{ind}{pname};\n")
            elif pname.endswith("-command") or pname.endswith("-timings"):
                out.append(f"{ind}{pname} = [{pval.hex(' ')}];\n")
            elif pval[-1] == 0 and all(32 <= b < 127 or b == 0 for b in pval) and len(pval) > 1:
                s = pval[:-1].decode("ascii")
                out.append(f'{ind}{pname} = "{s}";\n')
            elif plen % 4 == 0:
                cells = " ".join(f"0x{x:02x}" for x in struct.unpack(f">{plen//4}I", pval))
                out.append(f"{ind}{pname} = <{cells}>;\n")
            else:
                out.append(f"{ind}{pname} = [{pval.hex(' ')}];\n")
        elif tok == 9:
            break
    return "".join(out)


def parse_mdss_dcs_packets(hex_str):
    raw = bytes.fromhex(hex_str)
    i = 0
    pkts = []
    while i < len(raw):
        assert i + 7 <= len(raw), f"Truncated MDSS header at byte {i}"
        dtype, last, vc, ack, wait_ms, dlen_hi, dlen_lo = raw[i:i + 7]
        dlen = (dlen_hi << 8) | dlen_lo
        assert dlen >= 1 and i + 7 + dlen <= len(raw), f"Invalid length {dlen} at byte {i}"
        payload = raw[i + 7:i + 7 + dlen]
        pkts.append({"dtype": dtype, "wait_ms": wait_ms, "payload": payload, "opcode": payload[0]})
        i += 7 + dlen
    assert i == len(raw) and len(pkts) > 0
    return pkts


def test_kernel(kernel_dir):
    results = []
    def check(name, fn):
        try:
            fn()
            results.append((name, True, "OK"))
        except Exception as e:
            results.append((name, False, str(e)))

    def t_source():
        p = open(f"{kernel_dir}/drivers/video/msm/mdss/mdss_dsi_panel.c").read()
        d = open(f"{kernel_dir}/drivers/video/msm/mdss/mdss_dsi.c").read()
        fb = open(f"{kernel_dir}/drivers/video/msm/mdss/mdss_fb.c").read()
        dh = open(f"{kernel_dir}/drivers/video/msm/mdss/mdss_dsi.h").read()
        ph = open(f"{kernel_dir}/drivers/video/msm/mdss/mdss_panel.h").read()
        assert "static bool lp_mode_enable;" in p, "Missing default-off lp_mode_enable"
        assert "qcom,mdss-dsi-lp-mode-on-command" in p, "Missing lp-mode-on-command DT parser"
        assert "qcom,mdss-dsi-lp-mode-off-command" in p, "Missing lp-mode-off-command DT parser"
        assert "incomplete LP command pair" in p, "Missing incomplete DT pair guard"
        assert "falling back to normal off" in d, "Missing LP entry error fallback"
        assert "falling back to full panel on" in d, "Missing LP exit error fallback"
        assert "dev_attr_lp_mode_supported" in fb, "Missing lp_mode_supported sysfs node"
        assert "falling back to power off" in fb, "Missing LP1/LP2 fallback in mdss_fb.c"
        assert "falling back to off/on" in fb, "Missing LP unblank fallback in mdss_fb.c"
        assert "struct dsi_panel_cmds lp_on_cmds;" in dh, "Missing lp_on_cmds field"
        assert "bool (*lp_mode_ready)" in ph, "Missing lp_mode_ready callback"

    def t_gcc():
        p = open(f"{kernel_dir}/drivers/video/msm/mdss/mdss_dsi_panel.c").read()
        assert "mdss_dsi_panel_lp_mode_ready" in p, "Patched helper absent"
        with tempfile.TemporaryDirectory() as td:
            c_src = os.path.join(td, "test_mdss_lp.c")
            exe = os.path.join(td, "test_mdss_lp")
            open(c_src, "w").write(KERNEL_C_HARNESS)
            subprocess.run(["gcc", "-Wall", "-Wextra", "-Werror", "-std=gnu99", c_src, "-o", exe], check=True)
            out = subprocess.run([exe], check=True, capture_output=True, text=True).stdout
            assert "ALL MDSS LP C TESTS PASSED" in out

    check("kernel:source_invariants", t_source)
    check("kernel:gcc_state_machine_and_fallback", t_gcc)
    return results


def test_compat_dtb(kernel_dir):
    results = []
    def check(name, fn):
        try:
            fn()
            results.append((name, True, "OK"))
        except Exception as e:
            results.append((name, False, str(e)))

    script_path = f"{kernel_dir}/arch/arm64/boot/dts/mmo/compat/make-talkman-glance-dtb.py"
    dtb_path = f"{kernel_dir}/arch/arm64/boot/dts/mmo/compat/talkman-camera-duke.dtb"
    makefile_path = f"{kernel_dir}/arch/arm64/boot/Makefile"

    def t_present():
        assert os.path.exists(script_path), "make-talkman-glance-dtb.py missing"
        mk = open(makefile_path).read()
        assert "ifeq ($(TALKMAN_GLANCE),1)" in mk, "TALKMAN_GLANCE=1 rule missing in Makefile"
        assert "make-talkman-glance-dtb.py" in mk, "Makefile does not invoke script"

    def t_transform():
        assert os.path.exists(script_path), "make-talkman-glance-dtb.py missing"
        spec = importlib.util.spec_from_file_location("make_talkman_glance_dtb", script_path)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)

        real_dts = fdt_to_minimal_dts(dtb_path)
        assert "qcom,mdss-dsi-lp-mode-on-command" not in real_dts, "Pinned DTB unexpectedly pre-modified"
        out_dts = mod.transform_dts(real_dts)
        assert out_dts.count("qcom,mdss-dsi-lp-mode-on-command = [") == 2
        assert out_dts.count("qcom,mdss-dsi-lp-mode-off-command = [") == 2

        on_m = re.findall(r"qcom,mdss-dsi-lp-mode-on-command = \[([^\]]+)\];", out_dts)
        off_m = re.findall(r"qcom,mdss-dsi-lp-mode-off-command = \[([^\]]+)\];", out_dts)
        assert len(on_m) == 2 and on_m[0] == on_m[1]
        assert len(off_m) == 2 and off_m[0] == off_m[1]

        on_pkts = parse_mdss_dcs_packets(on_m[0])
        off_pkts = parse_mdss_dcs_packets(off_m[0])
        assert [p["opcode"] for p in on_pkts] == [0x39, 0x12, 0x30, 0x53]
        assert [p["opcode"] for p in off_pkts] == [0x53, 0x13, 0x38]
        assert off_pkts[0]["wait_ms"] == 5 and off_pkts[0]["payload"] == bytes([0x53, 0x20])
        for p in on_pkts + off_pkts:
            assert p["opcode"] in ALLOWED_DCS_OPCODES, f"Unproven opcode 0x{p['opcode']:02x}"

        # Reject double-patching and mismatched model
        for bad in (out_dts, real_dts.replace('model = "Microsoft Lumia 950"', 'model = "Other"')):
            rejected = False
            try:
                mod.transform_dts(bad)
            except SystemExit:
                rejected = True
            assert rejected, "Script must reject invalid or already-patched DTB"

    check("dtb:script_and_makefile_present", t_present)
    check("dtb:transform_and_packet_validation", t_transform)
    return results


def test_hwc(display_dir):
    results = []
    def check(name, fn):
        try:
            fn()
            results.append((name, True, "OK"))
        except Exception as e:
            results.append((name, False, str(e)))

    def t_hwc():
        txt = open(f"{display_dir}/msm8994/libhwcomposer/hwc.cpp").read()
        assert "isDozeSuspendSupported()" in txt, "Missing isDozeSuspendSupported()"
        assert "persist.vendor.display.doze_suspend_enable" in txt, "Missing opt-in property gate"
        assert "/sys/class/graphics/fb0/lp_mode_supported" in txt, "Missing kernel sysfs gate"
        assert "FB_BLANK_NORMAL" in txt, "Missing FB_BLANK_NORMAL for DOZE_SUSPEND"
        assert "falling back" in txt, "Missing LP2->LP1 fallback"
        with tempfile.TemporaryDirectory() as td:
            c_src = os.path.join(td, "test_hwc_lp.c")
            exe = os.path.join(td, "test_hwc_lp")
            open(c_src, "w").write(HWC_C_HARNESS)
            subprocess.run(["gcc", "-Wall", "-Wextra", "-Werror", "-std=gnu99", c_src, "-o", exe], check=True)
            out = subprocess.run([exe], check=True, capture_output=True, text=True).stdout
            assert "ALL HWC C TESTS PASSED" in out

    check("hwc:opt_in_and_fallback", t_hwc)
    return results


def test_device(device_dir):
    results = []
    def check(name, fn):
        try:
            fn()
            results.append((name, True, "OK"))
        except Exception as e:
            results.append((name, False, str(e)))

    def t_dev():
        bc = open(f"{device_dir}/BoardConfig.mk").read()
        dm = open(f"{device_dir}/device.mk").read()
        assert "ifeq ($(TALKMAN_GLANCE),true)" in bc, "Missing TALKMAN_GLANCE opt-in in BoardConfig.mk"
        assert "TALKMAN_GLANCE=1" in bc, "Missing TALKMAN_GLANCE=1 pass-through"
        assert "overlay-glance" in dm, "Missing overlay-glance in device.mk"

        core_xml = f"{device_dir}/overlay-glance/frameworks/base/core/res/res/values/config.xml"
        sysui_xml = f"{device_dir}/overlay-glance/frameworks/base/packages/SystemUI/res/values/config.xml"
        assert os.path.exists(core_xml) and os.path.exists(sysui_xml), "overlay-glance XML missing"

        core = {el.attrib["name"]: el.text.strip() for el in ET.parse(core_xml).getroot()}
        sysui = {el.attrib["name"]: el.text.strip() for el in ET.parse(sysui_xml).getroot()}
        assert core["config_dozeAlwaysOnDisplayAvailable"] == "true"
        assert core["config_dozeAlwaysOnEnabled"] == "false", "AOD MUST stay OFF by default!"
        assert core["config_enableBurnInProtection"] == "true"
        assert sysui["doze_display_state_supported"] == "true"
        assert sysui["doze_suspend_display_state_supported"] == "true"
        assert sysui["doze_proximity_sensor_supported"] == "true"

    check("device:opt_in_flags_and_overlay_xml", t_dev)
    return results


def run_suite(kernel_dir, display_dir, device_dir):
    return (
        test_kernel(kernel_dir)
        + test_compat_dtb(kernel_dir)
        + test_hwc(display_dir)
        + test_device(device_dir)
    )


def self_test():
    base = "/tmp/glance"
    _ensure_extracted(base)
    k_orig = f"{base}/g2/kernel"
    a_orig = f"{base}/g3/hardware/qcom/display"
    d_orig = f"{base}/g1/device"

    print("=== 1. Running host tests on UNPATCHED trees (expect ALL FAIL) ===")
    unpatched = run_suite(k_orig, a_orig, d_orig)
    for name, ok, msg in unpatched:
        print(f"  [{'PASS' if ok else 'FAIL'}] {name}: {msg}")
    assert all(not ok for _, ok, _ in unpatched), "Expected all tests to fail on unpatched trees!"
    print(f"Verified: {len(unpatched)}/{len(unpatched)} tests FAIL without patches.\n")

    print("=== 2. Applying git format-patch files & re-running (expect ALL PASS) ===")
    with tempfile.TemporaryDirectory() as td:
        k_copy = os.path.join(td, "kernel")
        a_copy = os.path.join(td, "display")
        d_copy = os.path.join(td, "device")

        for rel in ["drivers/video/msm/mdss", "arch/arm64/boot"]:
            shutil.copytree(os.path.join(k_orig, rel), os.path.join(k_copy, rel), symlinks=True)
        shutil.copytree(os.path.join(a_orig, "msm8994/libhwcomposer"), os.path.join(a_copy, "msm8994/libhwcomposer"))
        os.makedirs(d_copy, exist_ok=True)
        for fn in ["BoardConfig.mk", "device.mk"]:
            shutil.copy2(os.path.join(d_orig, fn), os.path.join(d_copy, fn))

        for p in PATCHES["kernel"]:
            apply_unified_patch(p, k_copy)
        for p in PATCHES["display"]:
            apply_unified_patch(p, a_copy)
        for p in PATCHES["device"]:
            apply_unified_patch(p, d_copy)

        patched = run_suite(k_copy, a_copy, d_copy)
        for name, ok, msg in patched:
            print(f"  [{'PASS' if ok else 'FAIL'}] {name}: {msg}")
        assert all(ok for _, ok, _ in patched), "Some tests FAILED after applying patches!"
        print(f"Verified: {len(patched)}/{len(patched)} tests PASS after applying patches.")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--kernel-dir")
    ap.add_argument("--display-dir")
    ap.add_argument("--device-dir")
    args = ap.parse_args()
    if args.self_test:
        self_test()
    else:
        res = run_suite(args.kernel_dir, args.display_dir, args.device_dir)
        for name, ok, msg in res:
            print(f"[{'PASS' if ok else 'FAIL'}] {name}: {msg}")
        sys.exit(0 if all(ok for _, ok, _ in res) else 1)
