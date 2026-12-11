#!/usr/bin/env python3
"""Replay the matching stock NVM parser on a private, live OTP capture."""
import argparse
import hashlib
from pathlib import Path
import struct
import sys

from dcc_readback import select
from patch_matrix import ROOT

sys.path.insert(0, str(ROOT / "camera-resume-20261104/nvm"))
sys.path.insert(0, str(ROOT / "camera-lsc-20261105"))

# Only the two measured parser/OTP pairings have local replay evidence.
FORMATS = {
    "0AEACA05": (768, 0x418B50, 0x4192D4),
    "0A214000": (704, 0x418B70, 0x4192F4),
}


def decode(identity, raw):
    if identity not in FORMATS:
        raise ValueError(f"Brak potwierdzonego formatu OTP dla {identity}")
    raw_size, size_entry, parse_entry = FORMATS[identity]
    if len(raw) != raw_size:
        raise ValueError(f"Niepoprawny rozmiar OTP, oczekiwano {raw_size} B")
    if identity == "0AEACA05":
        from decode_original_nvm import Nvm
        decoder = Nvm()
        config_address = 0x83B3AC
    else:
        from parse_front_owner_nvm import Front
        decoder = Front()
        config_address = decoder.r32(((0x419346 + 4) & ~3) + 0x340)

    # Same opaque configuration as the existing two original-parser harnesses.
    decoder.w32(config_address, decoder.alloc(0x100))
    source = decoder.alloc(len(raw))
    decoder.u.mem_write(source, raw)
    size = decoder.call(size_entry, source, len(raw), budget=30_000_000)
    if not 188 <= size <= 8192:
        raise ValueError(f"Rozmiar zwrócony przez parser: {size}")
    target = decoder.alloc(size + 64)
    canary = b"\xa7" * 64
    decoder.u.mem_write(target + size, canary)
    status = decoder.call(parse_entry, target, source, len(raw), budget=30_000_000)
    parsed = bytes(decoder.u.mem_read(target, size))
    if (status or struct.unpack_from("<I", parsed, 0x98)[0] or
            bytes(decoder.u.mem_read(target + size, 64)) != canary):
        raise ValueError(f"Oryginalny parser odrzucił OTP lub zmienił wartownik, status={status}")
    return parsed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--identity", required=True, help="Odczyt WINMODES_ID z tego modułu")
    parser.add_argument("--otp", type=Path, required=True)
    parser.add_argument("--installed-nvm", type=Path)
    parser.add_argument("--dcc-dir", type=Path)
    parser.add_argument("--installed-dcc", type=Path)
    parser.add_argument("--parsed-stdout", action="store_true",
                        help="Wypisz prywatny rekord binarny po pomyślnej walidacji")
    args = parser.parse_args()
    try:
        # Validate/resolve the selected DCC before accepting calibration input.
        options = {"root": args.dcc_dir} if args.dcc_dir else {}
        dcc, _ = select(args.identity, **options)
        if args.installed_dcc and args.installed_dcc.read_bytes() != dcc.read_bytes():
            raise ValueError("Zainstalowany DCC różni się od pliku wybranego według SMIA")
        parsed = decode(args.identity, args.otp.read_bytes())
        if args.installed_nvm and args.installed_nvm.read_bytes() != parsed:
            raise ValueError("Zainstalowany NVM różni się od rekordu obliczonego z OTP")
    except (OSError, ValueError, RuntimeError) as error:
        parser.exit(1, f"{error}\n")
    print(f"NVM_VERIFY dcc={dcc.name} bytes={len(parsed)} "
          f"sha256={hashlib.sha256(parsed).hexdigest()} "
          f"installed={'match' if args.installed_nvm else 'unchecked'} "
          f"installed_dcc={'match' if args.installed_dcc else 'unchecked'}",
          file=sys.stderr if args.parsed_stdout else sys.stdout)
    if args.parsed_stdout:
        sys.stdout.buffer.write(parsed)


if __name__ == "__main__":
    main()
