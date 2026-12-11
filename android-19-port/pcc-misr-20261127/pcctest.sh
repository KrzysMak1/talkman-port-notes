#!/system/bin/sh
# PCC coefficient format test via MISR (run as root). Screen is uniform grey 128 during the test.
M=/data/local/tmp/talkman_misr; F=/sys/class/graphics/fb0; t=0.50196078
service call SurfaceFlinger 1022 f 1.0 >/dev/null
service call SurfaceFlinger 1015 i32 1 f 0 f 0 f 0 f 0 f 0 f 0 f 0 f 0 f 0 f 0 f 0 f 0 f $t f $t f $t f 1 >/dev/null
sleep 1
measure() { $M arm 1 >/dev/null; $M arm 2 >/dev/null; service call SurfaceFlinger 1004 >/dev/null; sleep 0.4; echo "$1 dsi0=$($M get 1) dsi1=$($M get 2)"; }
setpcc() { echo $1 > $F/pcc_format; echo "$2" > $F/pcc_matrix; sleep 0.5; }
setpcc sm "32768 0 0 0 32768 0 0 0 32768"; measure ref; measure ref
setpcc sm "16384 0 0 0 32768 0 0 0 32768"; measure control_halfR; measure control_halfR
for f in sm twos; do setpcc $f "32768 32768 -32768 -32768 32768 32768 32768 -32768 32768"; measure neg_$f; measure neg_$f; done
setpcc sm "32768 0 0 0 32768 0 0 0 32768"; measure ref_end
service call SurfaceFlinger 1015 i32 0 >/dev/null
service call SurfaceFlinger 1022 f 1.1 >/dev/null
echo "restored: format=$(cat $F/pcc_format) matrix=$(cat $F/pcc_matrix)"
