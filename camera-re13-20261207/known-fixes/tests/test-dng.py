"""Validate the v5 worker with a captured RAW packet and LibRaw."""
from pathlib import Path
import struct
import subprocess
import sys
import tempfile

exe = Path(sys.argv[1]).absolute()
dcc = Path("local-resources/extracted/windows-camera-dsp/dcc/0AEACA05.dcc")
nvm = Path("camera-resume-20261104/nvm/original-parsed-nvm.bin")
sample = Path("camera-parity-20261113/full-plan/raw-captures/real-HDR-rear-20261115-12000/input.arc-raw16")
raw = sample.read_bytes()
header = list(struct.unpack_from("<14I", raw))
width, height, stride = header[2:5]
assert (width, height) in {(5344, 3744), (5344, 3008)}, (width, height)


def run(directory, packet, calibration=nvm):
    return subprocess.run([exe, "-", "-", dcc, calibration, directory, "-", packet],
                          check=False).returncode


def validate(output, h, expected):
    data = output.read_bytes()
    assert data[:8] == b"II*\0\x08\0\0\0"
    tags = {}
    count, = struct.unpack_from("<H", data, 8)
    for i in range(count):
        tag, kind, n = struct.unpack_from("<HHI", data, 10 + i * 12)
        value = data[18 + i * 12:22 + i * 12]
        size = {1: 1, 2: 1, 3: 2, 4: 4, 5: 8, 10: 8}[kind] * n
        if size > 4:
            off, = struct.unpack("<I", value)
            value = data[off:off + size]
        else:
            value = value[:size]
        tags[tag] = value
    assert list(tags) == sorted(tags)
    assert tags[50706] == bytes((1, 4, 0, 0))
    assert tags[33422] == bytes((0, 1, 1, 2))
    assert struct.unpack("<II", tags[256] + tags[257]) == (width, h)
    assert struct.unpack("<2i", tags[50721][:8]) == (13534, 10000)
    assert struct.unpack("<2i", tags[50722][:8]) == (10652, 10000)
    assert struct.unpack("<6I", tags[50728]) == (7619, 10000, 10000, 10000, 5192, 10000)
    assert struct.unpack("<H", tags[50714])[0] == 64
    assert struct.unpack("<I", tags[50717])[0] == 1023
    off, = struct.unpack("<I", tags[273])
    size, = struct.unpack("<I", tags[279])
    assert size == len(expected) and data[off:] == expected
    # raw-identify confirms the independent library accepts the DNG profile.
    result = subprocess.check_output(["raw-identify", "-v", output], text=True)
    assert "DNG Version: 1.4.0.0" in result, result
    # unprocessed_raw calls LibRaw unpack(). Keep its temporary output off-tree.
    subprocess.run(["unprocessed_raw", output], cwd=output.parent, check=True,
                   stdout=subprocess.DEVNULL)
    print(f"PASS DNG {width}x{h} decoded by LibRaw, RGGB, {size} identical RAW bytes")


with tempfile.TemporaryDirectory(prefix="known-dng-") as work:
    directory = Path(work)
    output = directory / "frame0-output0.bin"
    assert run(directory, sample) == 0
    expected = b"".join(raw[56 + y * stride:56 + y * stride + width * 2] for y in range(height))
    validate(output, height, expected)
    output.unlink()
    # Padded 16:9 packet must discard the row padding.
    rows = 3008
    padded = b"".join(expected[y * width * 2:(y + 1) * width * 2] + b"\x7f\x7f" for y in range(rows))
    header[3], header[4], header[9] = rows, width * 2 + 2, len(padded)
    packet = directory / "padded.packet"
    packet.write_bytes(struct.pack("<14I", *header) + padded)
    assert run(directory, packet) == 0
    validate(output, rows, expected[:width * rows * 2])
    output.unlink()
    assert run(directory, packet, packet) == 68 and not output.exists()
    packet.write_bytes(struct.pack("<14I", *header) + padded[:-1])
    assert run(directory, packet) == 67 and not output.exists()
    print("PASS wrong calibration and truncated RAW rejected without DNG")
