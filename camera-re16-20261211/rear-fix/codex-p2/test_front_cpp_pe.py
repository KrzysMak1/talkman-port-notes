"""Verify Ducati's routed Windows provider and Clark's four front payloads."""
import hashlib
import pathlib
import sys

RE16 = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RE16 / "rear-fix/codex-p1/tests"))
from test_cpp_abi import BIN_REAR, LIB, CPP_SIZE, ArmPeEmulator, Clark, callback, verify_wnr, word
from elftools.elf.elffile import ELFFile

front = BIN_REAR.with_name("qccamfrontsensor_secondarySMIApp8992.sys")
vm = ArmPeEmulator(front)
command, out, length, cfg = (vm.alloc(n) for n in (16, CPP_SIZE, 4, 4))

def copy(dest, source, count, _):
    assert source == 0x449ca8 and count == CPP_SIZE
    vm.write(dest, vm.read(source, count))

callback(vm, 0x401580, copy)
assert vm.call(0x402138, (cfg, 0x72, command, 16), (out, CPP_SIZE, length)) == 0
assert vm.read(length, 4) == word(CPP_SIZE)
payload = vm.read(out, CPP_SIZE)
assert hashlib.sha256(payload).hexdigest() == "c1a677823e8cbdccb9590272239a989f1558807c87111135d6af93c2f338a722"
print("PASS Ducati op=0x72: 0x884c bytes, common Windows CPP block")
for name in ("preview", "video", "snapshot", "liveshot"):
    path = LIB / f"libchromatix_ov5693_cpp_{name}.so"
    donor = Clark(path)
    with path.open("rb") as f:
        sym = ELFFile(f).get_section_by_name(".dynsym").get_symbol_by_name("load_chromatix")
        assert len(sym) == 1
        address = sym[0]["st_value"]
    block = donor.read(donor.call(address), CPP_SIZE)
    assert block == donor.raw[0x3004:0x3004 + CPP_SIZE]
    assert block[0x6fbc] == 1
    differences = sum(block[i] != payload[i] for row in range(6)
                      for i in range(0x6fc0 + row * 0xe0, 0x6fc0 + row * 0xe0 + 0xd8))
    assert (differences == 0) == (name == "preview")
    print(f"PASS ov5693 {name}: load_chromatix valid, WNR differing bytes={differences}")
verify_wnr(payload)
