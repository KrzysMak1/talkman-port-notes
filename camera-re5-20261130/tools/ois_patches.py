#!/usr/bin/env python3
"""Produce OIS patches from the current tree and its round-5 copies."""
from pathlib import Path
import subprocess

OUT = Path(__file__).resolve().parents[1]
AF = 'android-19/device/msft/talkman/camera/windows_af/'
ACT = 'android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/actuator/'


def patch(destination, paths):
    with (OUT / destination).open('wb') as output:
        for path in paths:
            old = OUT.parent / path
            diff = subprocess.run(['diff', '-u', '--label', 'a/' + path if old.is_file() else '/dev/null',
                                   '--label', 'b/' + path, str(old) if old.is_file() else '/dev/null',
                                   str(OUT / 'src' / path)], stdout=output, check=False)
            if diff.returncode != 1:
                raise SystemExit(f'Expected a diff for {path}, got {diff.returncode}')


if __name__ == '__main__':
    patch('patches/01-windows-ois.patch', [AF + 'af_live_bridge.c', AF + 'talkman_ois_mode.h',
                                         'android-19/device/msft/talkman/camera/QCamera2/HAL3/QCamera3HWI.cpp'])
    patch('proposals/01-ois-transitions-kernel.patch', [ACT + 'talkman_eaca_actuator.inc'])
