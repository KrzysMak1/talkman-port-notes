#!/system/bin/sh
# Wszystkie poprawki aparatu z v16-v19 (3.12.2026). Powrót: restore-before.sh
for p in windowscaf=1 afhpf=1 afframe=1 afregions=1 afvideocaf=1 winasf=1 winwnr=1 \
         wingammaauto=1 winltm=1 winltmalgo=1 winsat=1 winlscgain=1 winfrontgain=1 \
         wingainsplit=1 arc_inputs=1 winois=1 ois=1 winflash=1 afposture=shadow; do
  setprop persist.camera.talkman.${p%%=*} ${p#*=}
done
for p in af_wait=1 flash_guard=1 arc_window=1 arc_zoom=1 fnf_order=1 hdrsel=1 llf=1 \
         ui3=1 face3a=1 autohdr_v2=1 hdr_artistic=1 arc_awbmode=1 arc_dng=1; do
  setprop persist.debug.lumia.${p%%=*} ${p#*=}
done
setprop debug.stagefright.talkmanavc 1
