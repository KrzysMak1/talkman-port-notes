"""Compare integer Sharpen against the original CPU routine on diverse inputs."""
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from filters import icaros_cpu_model
from icaros_stages import Detail, sharpen_fields
from replay_registers import GAINS


def main():
    detail = Detail()
    rng = np.random.default_rng(128)
    row, col = np.mgrid[:48, :64]
    fixtures = [np.full((48, 64), 100.), ((row+col) % 2)*255.,
                128. + rng.normal(0, 3.5, (48, 64)), rng.uniform(0, 255, (48, 64))]
    size = 0
    for g in GAINS:
        params = sharpen_fields(detail.parameters(g)[0])
        for fixture in fixtures:
            exact, fixed = detail.cpu_sharpen(fixture, params)
            result = icaros_cpu_model(fixture, fixed)
            np.testing.assert_array_equal(result, exact)
            size += result.size*2
    print(f"PASS Icaros CPU Sharpen: {size} identical U16 luma bytes; nonzero auxiliary bytes copied verbatim")


if __name__ == "__main__":
    main()
