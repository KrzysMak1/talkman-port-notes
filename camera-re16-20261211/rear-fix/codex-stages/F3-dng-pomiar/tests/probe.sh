#!/bin/bash
set -eu
a=android-19/device/msft/talkman/camera/windows_arc
for key in start_us pe_us egl_us compile_us link_us feed_us output_us; do
  grep -aq "$key=" "$a/rom/talkman-icaros-direct-analyzer"
done
grep -q 'RE16_ARC_TIME.*copy_us' "$a/talkman_icarosd.c"
grep -q 'RE16_ARC_TIME.*jpeg_us' "$a/talkman_icarosd.c"
