#!/usr/bin/env bash
# Ciemna scena (Opus 20.12): afaedark 0/1, po dwa przebiegi, 30 zrzutów podglądu bez dotyku.
set -u; cd "$(dirname "$0")"; export LUMIA=${LUMIA:-<PHONE-IP>:5555}
V=persist.vendor.camera.talkman.re16; D=persist.camera.talkman.afdiag; OUT=w20-polmrok.txt; : > $OUT
for run in B0a:0 B1a:1 B0b:0 B1b:1; do n=P-${run%%:*}; v=${run#*:}
  SHOTS=30 bash ./run-test.sh $n 3 "$V.afaedark=$v $D=1" >/dev/null 2>&1
  l=$(for i in $(seq 1 30); do magick $n.shot$i.png -gravity center -crop 60%x50%+0+0 +repage -colorspace gray -format '%[fx:int(mean*255)] ' info: 2>/dev/null; done)
  ev=$(for k in ORIGINAL_AF_BEGIN CAF_SWEEP_ARMED RE16_AF_AE_DARK WAIT_ORIGINAL_WINDOW RESTORE_NATIVE SETTLED; do printf "%s=%s " $k $(grep -c "$k" $n.logcat.txt); done)
  echo "$n afaedark=$v luma: $l" | tee -a $OUT; echo "   $ev" | tee -a $OUT
  python3 -c "import sys;v=[int(x) for x in sys.argv[1:]];d=[abs(a-b) for a,b in zip(v,v[1:])];print('   min',min(v),'max',max(v),'skoki>8:',sum(x>8 for x in d),'max_skok',max(d))" $l | tee -a $OUT
done
