#!/bin/bash
# ROM v23 = v22 + telefonia (tel1-20261206: rilcalls 0001-0002, volte 01-03 + 90). Claude, 6.12.2026.
set -euo pipefail
W=$WORK; cd "$W"; MODE=${1:-check}
P=(tel1-20261206/rilcalls/patches/0001-qcril-voice-audio-hal.patch tel1-20261206/rilcalls/patches/0002-rilj-no-pending-legacy-requests.patch
   tel1-20261206/volte/patches/01-bridge.patch tel1-20261206/volte/patches/02-carriers.patch tel1-20261206/volte/patches/03-ims-socket.patch tel1-20261206/volte/patches/90-test-default.patch)
FILES=$(for p in "${P[@]}"; do grep -E '^\+\+\+ b/' "$p" | awk '{print $2}' | sed 's#^b/##'; done | LC_ALL=C sort -u)
if [ "$MODE" = check ]; then ROOT=$(mktemp -d /tmp/claude-1000/v23check.XXXX); for f in $FILES; do [ -f "$f" ] && { mkdir -p "$ROOT/$(dirname "$f")"; cp -p "$f" "$ROOT/$f"; }; done
elif [ "$MODE" = apply ]; then B=android-19-port/fixes-20261129-orig/v23; [ -e "$B" ] && { echo "Kopia $B istnieje"; exit 1; }; mkdir -p "$B"
  for f in $FILES; do [ -f "$f" ] && { mkdir -p "$B/$(dirname "$f")"; cp -p "$f" "$B/$f"; }; done; printf '%s\n' $FILES > "$B/FILES.txt"; ROOT=$W
else echo "użycie: $0 check|apply"; exit 2; fi
for p in "${P[@]}"; do patch -d "$ROOT" -p1 --fuzz=0 --forward --batch -s < "$p" || { echo "FAIL $p"; exit 1; }; echo "OK   $p"; done
echo "NAŁOŻONO ${#P[@]} łatek ($MODE)"
