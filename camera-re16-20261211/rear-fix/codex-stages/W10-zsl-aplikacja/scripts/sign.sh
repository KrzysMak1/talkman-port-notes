#!/bin/bash
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
A=$(cd "$D/../../../../lumia-camera-app" && pwd)
apk=$D/deploy/new/Aparat-Lumia-9666-w10.apk
python3 "$A/sign-apk-re16.py" --unsigned "$D/build/apk/unsigned.apk" --out "$apk" --sig-out "$D/logs/signature.txt" --json-out "$D/logs/apk-validation.json"
mv "$apk.idsig" "$D/build/apk/"
grep -Fx 'Signer #1 certificate SHA-256 digest: 25b90711c47a4da53101b253406d3757e59f204064d3059db9df0fbb8d3d03c4' "$D/logs/signature.txt"
