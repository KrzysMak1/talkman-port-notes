#!/usr/bin/env python3
"""Regenerates patches/01-hill-nvm-dump.patch (E6 state in orig/ -> tree). Run from the E6d directory."""
import subprocess
A = "$WORK/android-19"
FL = "kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash"
edit = [FL + "/msm_flash_hill.c", FL + "/Makefile"]
new = [FL + "/hill_nvm.c"]
out = ("# E6d-hill-nvm: hill_nvm_dump on top of E6-hill-flash (apply with patch -p1 from work/).\n"
       "# msm_flash_hill.c: two single-line edits (export of the flash ctrl pointer); Makefile: +hill_nvm.o; hill_nvm.c: new, GPL-2.0.\n")
for f in edit:
    out += subprocess.run(["diff", "-u", "--label", "a/android-19/" + f, "--label", "b/android-19/" + f,
                           "orig/" + f, A + "/" + f], capture_output=True, text=True).stdout
for f in new:
    out += subprocess.run(["diff", "-u", "--label", "/dev/null", "--label", "b/android-19/" + f,
                           "/dev/null", A + "/" + f], capture_output=True, text=True).stdout
open("patches/01-hill-nvm-dump.patch", "w").write(out)
