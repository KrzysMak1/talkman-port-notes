"""Validate invariants and tabulate the original WhiteNoise GPU preset proxy."""
import json
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from filters import icaros_gpu_white_noise
from fit import noise_inputs, noise_response, scenes
from icaros_stages import Detail
from replay_registers import GAINS


def main():
    detail = Detail()
    params = detail.gpu_white_noise_config()
    assert params == {"KWeiMul": 2., "KCenterWei": 8., "KThreshold": .1875, "KThreshold2": .375}
    flat = np.full((80, 80), 128., dtype=np.float32)
    np.testing.assert_allclose(icaros_gpu_white_noise(flat, params), flat, atol=.0001)
    _, noise = scenes(holdout=True)
    rows = {}
    for gain in GAINS:
        rows[gain*50] = [noise_response(icaros_gpu_white_noise(x, params), x).tolist()
                         for x in noise_inputs(noise[0], gain)]
    print(json.dumps({"constants": params, "iso_noise_response": rows}, indent=2))


if __name__ == "__main__":
    main()
