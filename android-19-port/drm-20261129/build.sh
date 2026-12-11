#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

android_jar=$WORK/android-19/prebuilts/sdk/32/public/android.jar
r8_jar=$WORK/android-19/prebuilts/r8/r8.jar

mkdir -p out
build_dir=$(mktemp -d out/.build.XXXXXXXX)
trap 'rm -rf -- "$build_dir"' EXIT

javac --release 8 -classpath "$android_jar" -d "$build_dir" WvCheck.java
java -cp "$r8_jar" com.android.tools.r8.D8 \
    --min-api 31 --lib "$android_jar" --output "$build_dir" "$build_dir"/*.class
mv -f -- "$build_dir/classes.dex" out/wvcheck.dex
