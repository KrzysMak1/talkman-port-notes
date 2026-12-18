#!/usr/bin/env bash
cd "$(dirname "$0")"
run(){ echo "== $1 [$2] $3"; bash shoot.sh "$1" "$2" $3 2>&1 | grep -E "^$1:|NO JPEG"; }
run T0-base ""
run T1-cafsweep "cafsweep=1"
run T2-arcguard "halarcrawguard=1"
run T3-pdafconf "pdaf=1 pdafrdi=1 nativepdaf=1 pdafmotor=1 pdafconf=1"
run T4-cpp "persist.vendor.camera.talkman.re16.cpp=1"
run T5-tap "" "720 1200"
run T6-base2 ""
