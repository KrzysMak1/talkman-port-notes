#!/bin/bash
# ai.sh SERIAL "cmd" -> adb shell z timeoutem i jednym ponowieniem po reconnect
s=$1; shift
out=$(timeout 15 adb -s $s shell "$*" 2>&1); rc=$?
if [ $rc -eq 124 ]; then timeout 15 adb -s $s reconnect >/dev/null 2>&1; sleep 3; out=$(timeout 15 adb -s $s shell "$*" 2>&1); rc=$?; fi
printf '%s\n' "$out" | tr -d '\r'; exit $rc
