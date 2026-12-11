#!/usr/bin/env python3
from pathlib import Path
import subprocess

out = Path(__file__).resolve().parents[1]
work = out.parents[1]
device = Path('android-19/device/msft/talkman/camera')
kernel = Path('android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2')
groups = {
    '01-pdafall-v22.patch': [
        device / 'sensors/imx230_long_exposure/imx230_longexp_wrapper.c',
        device / 'windows_af/af_pdaf_wire.h',
    ],
    '02-kernel-pdafall-csi-rdi-lab.patch': [
        kernel / 'sensor/csid/msm_csid.c',
        kernel / 'isp/msm_isp_axi_util.c',
    ],
}
for filename, files in groups.items():
    with (out / 'patches' / filename).open('wb') as patch:
        for path in files:
            # One line of context on the wrapper leaves room for pdaf2's
            # independent change to the early exit and probe parameters.
            args = ['diff', '-U1' if path.name.startswith('imx230_') else '-U3',
                    '--label', f'a/{path}', '--label', f'b/{path}', work / path, out / 'src' / path]
            result = subprocess.run(args, stdout=patch)
            assert result.returncode == 1, (path, result.returncode)
