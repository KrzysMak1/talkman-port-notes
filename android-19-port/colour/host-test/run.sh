#!/bin/sh
# Host check of LumiaColorProfileController math against the Windows-derived spec (PASS < 1e-6).
set -e
H=$(cd "$(dirname "$0")" && pwd); W=$H/../../..
O=$(mktemp -d)
cp "$W/android-19/frameworks/base/services/core/java/com/android/server/display/color/LumiaColorProfileController.java" "$H/src/com/android/server/display/color/"
javac -d "$O" $(find "$H/src" -name '*.java')
LC_ALL=C java -cp "$O" com.android.server.display.color.LumiaTest "$W/windows-display-20261125/dpp/MMO/Display/linearDispCalProd.bin"
rm -f "$H/src/com/android/server/display/color/LumiaColorProfileController.java"
