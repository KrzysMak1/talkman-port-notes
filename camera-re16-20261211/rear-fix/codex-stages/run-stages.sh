#!/usr/bin/env bash
# Sequential Codex stages; on usage limit waits for reset and resumes the same thread.
cd $WORK
S=camera-re16-20261211/rear-fix/codex-stages; C=$HOME/.claude/plugins/cache/openai-codex/codex/1.0.6/scripts/codex-companion.mjs
log(){ echo "$(date '+%d.%m %H:%M') $*" >> $S/stages.log; }
waitlimit(){ # parse "try again at 1:55 PM" or default 60 min
  t=$(grep -o -E "try again at [^.]*" "$1" | tail -1 | sed 's/try again at //'); s=0
  [ -n "$t" ] && s=$(( $(date -d "$(echo "$t" | sed 's/Dec /Dec /')" +%s 2>/dev/null || echo 0) - $(date +%s) + 120 ))
  [ "$s" -gt 0 ] 2>/dev/null || s=3600; [ $s -gt 172800 ] && s=3600; log "limit: czekam $((s/60)) min ($t)"; sleep $s; }
for st in E1-arc-still E2-front-start E3-af-awb-lsc E4-speed-cpu E5-la40-color E6-hill-flash; do
  [ -f $S/$st/DONE ] && continue
  log "start $st"; out=$S/$st/codex.out
  node $C task --write --fresh --effort high "$(cat $S/$st/BRIEF.md)" > $out 2>&1
  n=0; while grep -q -i "usage limit" $out && [ $n -lt 8 ]; do n=$((n+1)); waitlimit $out; out=$S/$st/codex-resume$n.out
    node $C task --write --resume-last "Kontynuuj ETAP $st od miejsca przerwania (stan w $S/$st/RAPORT.md). Dokończ wszystkie punkty briefu." > $out 2>&1; done
  touch $S/$st/DONE; log "koniec $st ($(tail -c 200 $out | tr '\n' ' '))"
done
log "WSZYSTKIE ETAPY ZAKOŃCZONE"
