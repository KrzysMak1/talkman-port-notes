#!/system/bin/sh
# sfprio.sh fifo|other : switch SurfaceFlinger threads that were FIFO (saved list) between SCHED_FIFO and SCHED_OTHER
P=$(pidof surfaceflinger); L=/data/local/tmp/sf_rt_tids
if [ ! -f $L ]; then for t in /proc/$P/task/*; do id=${t##*/}; pr=$(grep ^prio $t/sched | awk '{print $3}'); pol=$(grep ^policy $t/sched | awk '{print $3}'); [ "$pol" = 1 ] && echo "$id $((99-pr))" >> $L; done; fi
while read id rp; do
  if [ "$1" = fifo ]; then chrt -f -p $id $rp >/dev/null; else chrt -o -p $id 0 >/dev/null; fi
done < $L
for t in /proc/$P/task/*; do grep ^policy $t/sched | awk '{print $3}'; done | sort | uniq -c | tr '\n' ' '; echo
