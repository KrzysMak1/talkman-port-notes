#!/usr/bin/env python3
"""Exercise the client wire format and exact output length on local AF_UNIX."""
from array import array
import os
from pathlib import Path
import socket
import struct
import subprocess
from tempfile import TemporaryDirectory

OUT = Path(__file__).resolve().parents[1]
HEADER = OUT.parents[1] / "android-19/device/msft/talkman/camera/windows_arc/talkman_arc_protocol.h"
MAGIC = 0x43524154


def check_client(exe, scratch, name, command, frames, encoded_mode, partial=False):
    packet = scratch / "packet"
    output = scratch / name
    socket_path = scratch / "arc.sock"
    expected = b"123456" * (2 if command == "artistic" and not partial else 1)
    with socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET) as listener:
        listener.bind(str(socket_path.relative_to(scratch)))
        listener.listen()
        listener.settimeout(3)
        with subprocess.Popen([exe, command, output, *([packet] * frames)], cwd=scratch,
                              stdout=subprocess.PIPE) as client:
            conn, _ = listener.accept()
            with conn:
                conn.settimeout(3)
                message, ancillary, flags, _ = conn.recvmsg(20, socket.CMSG_SPACE(16))
                assert not flags & (socket.MSG_TRUNC | socket.MSG_CTRUNC)
                magic, version, mode, size, seq = struct.unpack("<5I", message)
                assert (magic, version, mode, size) == (MAGIC, 1 if frames == 1 else 2,
                                                       encoded_mode, 56)
                level, kind, payload = ancillary[0]
                assert (level, kind) == (socket.SOL_SOCKET, socket.SCM_RIGHTS)
                fds = array("i", payload)
                try:
                    assert len(fds) == frames + 1
                    for fd in fds[:-1]:
                        assert os.pread(fd, size, 0) == packet.read_bytes()
                    assert os.pwrite(fds[-1], expected, 0) == len(expected)
                    conn.sendall(struct.pack("<8I", MAGIC, 1, seq, 0, len(expected), 2, 2, 2))
                finally:
                    for fd in fds:
                        os.close(fd)
            stdout, _ = client.communicate(timeout=3)
            assert b"REPLY status=0" in stdout
            assert client.returncode == (71 if partial else 0)
            if partial:
                assert not output.exists()
            else:
                assert output.read_bytes() == expected
    socket_path.unlink()


def main():
    with TemporaryDirectory(prefix="replay.", dir=OUT / "build") as directory:
        scratch = Path(directory)
        header = HEADER.read_text().replace("/data/vendor/camera/windows-arc.sock", "arc.sock")
        (scratch / HEADER.name).write_text(header)
        (scratch / "packet").write_bytes(bytes(range(56)))
        exe = scratch / "arc_replay"
        subprocess.run(["cc", "-std=c11", "-O2", "-Wall", "-Wextra", "-Werror",
                        "-I", scratch, OUT / "tests/arc_replay.c", "-o", exe],
                       check=True, env={**os.environ, "TMPDIR": str(scratch)})
        start = Path.cwd()
        try:
            os.chdir(scratch)
            for name, count, bits in (("arc", 1, 0), ("front", 1, 1), ("fnf", 2, 0x20200),
                                      ("hdr", 3, 0x30300), ("artistic", 3, 0x1030300)):
                check_client(exe, scratch, name, name, count, bits)
            check_client(exe, scratch, "partial", "artistic", 3, 0x1030300, partial=True)
        finally:
            os.chdir(start)
    print("PASS replay protocols v1/v2, SCM_RIGHTS, byte comparison, Artistic-only fallback rejected")


if __name__ == "__main__":
    main()
