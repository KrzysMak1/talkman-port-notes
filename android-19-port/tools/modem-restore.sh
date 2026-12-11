#!/bin/bash
# Przywraca oryginalne partycje modemu z kopii (TWRP, Lumia). Użycie: modem-restore.sh <katalog-kopii>
set -e; L=<SERIAL>; B=${1:?podaj katalog kopii}
cd $WORK
(cd "$B" && sha256sum --strict -c SHA256SUMS)
for p in modemst1 modemst2 fsg fsc; do
  t=/dev/block/bootdevice/by-name/$p
  adb -s $L push "$B/$p.img" /tmp/$p.img
  adb -s $L shell "dd if=/tmp/$p.img of=$t bs=1048576; sync"
  got=$(adb -s $L shell "sha256sum $t" | awk '{print $1}')
  want=$(grep " $p.img\$" "$B/SHA256SUMS" | awk '{print $1}')
  echo "$p przywrócone: $([ "$got" = "$want" ] && echo OK || echo BŁĄD)"
done
