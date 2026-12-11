#!/usr/bin/env python3
"""Package the WLAN lifecycle fix with this phone's exact ramdisk and DTBs."""
from pathlib import Path
import hashlib
import json
import struct
import zlib

root = Path(__file__).resolve().parent
raw = (root / "kernel-before/boot-stable.img").read_bytes()
sha = lambda data: hashlib.sha256(data).hexdigest()
assert sha(raw) == "5ed0e6e0d550fae9fb6660d6c8ccfa1ca7c6b6cb5f68feaa0d63f0835a290caf"
assert raw[:8] == b"ANDROID!"
ks, rs, ss, page, ds = [struct.unpack_from("<I", raw, offset)[0] for offset in (8, 16, 24, 36, 40)]
assert page == 4096 and ss == ds == 0
align = lambda size: (size + page - 1) // page * page
old_kernel = raw[page:page + ks]
ramdisk = raw[page + align(ks):page + align(ks) + rs]
decoder = zlib.decompressobj(31)
old_plain = decoder.decompress(old_kernel)
assert decoder.eof
dtbs = decoder.unused_data
first_size = struct.unpack_from(">I", dtbs, 4)[0]
assert sha(dtbs[:first_size]) == "c46eb44cb87b655b6fde0055dd7c5115e0787e5080fd230a02264136777bc175"
assert sha(dtbs[first_size:]) == "42303af184d71fa2521ffc1ad08a4426d52b6d95e93335367ba9366d0b7b7c7f"
compiled = root.parent / "android/out/target/product/talkman/obj/KERNEL_OBJ/arch/arm64/boot/Image.gz"
code = compiled.read_bytes()
decoder = zlib.decompressobj(31)
plain = decoder.decompress(code)
assert decoder.eof and not decoder.unused_data
for marker in (b"mot_imx230", b"talkman-cci-scan", b"MBA metadata DMA buffer"):
    assert marker in plain + dtbs
config = root.parent / "android/out/target/product/talkman/obj/KERNEL_OBJ/.config"
assert config.read_bytes() == (root / "kernel-before/kernel.config").read_bytes()

def boot_id(kernel):
    digest = hashlib.sha1()
    for blob in (kernel, ramdisk, b"", b""):
        digest.update(blob)
        digest.update(struct.pack("<I", len(blob)))
    return digest.digest() + bytes(12)

assert raw[576:608] == boot_id(old_kernel)
kernel = code + dtbs
header = bytearray(raw[:page])
struct.pack_into("<I", header, 8, len(kernel))
header[576:608] = boot_id(kernel)
image = bytes(header) + kernel + bytes(-len(kernel) % page) + ramdisk + bytes(-len(ramdisk) % page)
assert len(image) <= len(raw)
image = image.ljust(len(raw), b"\0")
assert image[64:576] == raw[64:576] and image[608:1632] == raw[608:1632]
candidate = root / "boot-hotspot.img"
candidate.write_bytes(image)
report = {"base_sha256": sha(raw), "candidate_sha256": sha(image), "bytes": len(image),
          "kernel_gzip_sha256": sha(code), "ramdisk_sha256": sha(ramdisk),
          "talkman_dtb_sha256": sha(dtbs[:first_size]), "secondary_dtb_sha256": sha(dtbs[first_size:]),
          "config_unchanged": True, "ramdisk_unchanged": True, "DTBs_unchanged": True,
          "command_line_unchanged": True, "only_source_change": "static WLAN AP interface initialization",
          "install_method": "boot partition only, then ordinary reboot; do not use fastboot boot (known display handoff failure)"}
(root / "boot-hotspot-manifest.json").write_text(json.dumps(report, indent=2) + "\n")
print(json.dumps(report, indent=2))
