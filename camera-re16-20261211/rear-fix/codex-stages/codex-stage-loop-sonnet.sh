#!/bin/bash
# Wariant z 22.12.2026: przy limicie kończy z kodem 75 (przejmuje Sonnet). ATTACH=task-... dołącza do trwającego zadania.
# Pętla Codexa dla etapu aż do "STAN ETAPU $N: zakończony offline".
# Użycie: codex-stage-loop.sh <katalog-etapu> <N np. W7> <dodatkowe-zdanie-do-promptu>
# Limit rozpoznaje z rollout-*.jsonl Codexa (rate_limits), nie z logu zadania (companion je usuwa).
cd $WORK
C=$HOME/.claude/plugins/cache/openai-codex/codex/1.0.6/scripts/codex-companion.mjs
d=$1; N=$2; EXTRA=$3
done_(){ grep -q "STAN ETAPU $N: zakończony offline" $d/RAPORT.md 2>/dev/null; }
st(){ node $C status "$1" --json 2>/dev/null | python3 -c 'import json,sys
try: print(json.load(sys.stdin)["job"]["status"])
except Exception: print("gone")'; }
# echo epoch until which to wait (0 = no limit)
limit_until(){ python3 - <<'PY'
import glob,os,json,time
fs=sorted(glob.glob(os.path.expanduser('~/.codex/sessions/**/rollout-*.jsonl'),recursive=True),key=os.path.getmtime)[-200:]
best=None
for f in fs:
    for line in open(f,errors='ignore'):
        if '"rate_limits"' in line:
            try:
                o=json.loads(line);
                def find(x):
                    if isinstance(x,dict):
                        if 'rate_limits' in x and isinstance(x['rate_limits'],dict): return x['rate_limits']
                        for v in x.values():
                            r=find(v)
                            if r: return r
                    return None
                r=find(o)
                if r and r.get('primary'): best=r
            except Exception: pass
t=0
if best:
    for k in ('primary','secondary'):
        w=best.get(k) or {}
        if (w.get('used_percent') or 0)>=99 and (w.get('resets_at') or 0)>time.time(): t=max(t,w['resets_at'])
print(int(t))
PY
}
fails=0
for round in $(seq 1 200); do
  done_ && { echo "${N}_DONE $(date '+%F %T')"; exit 0; }
  if [ -n "$ATTACH" ]; then ID=$ATTACH; ATTACH=; start=$(date +%s)
    while :; do s=$(st $ID); case "$s" in running|queued|starting|unknown) sleep 30;; *) break;; esac; done
    echo "job $ID -> $s $(date '+%F %T')"; continue; fi
  t=$(limit_until); now=$(date +%s)
  if [ "$t" -gt "$now" ]; then echo "CODEX_LIMIT do $(date -d @$t '+%F %T'), przejmuje Sonnet"; exit 75; fi
  P="Etap $N projektu Lumia 950 (aparat 1:1 z Windows). Katalog roboczy $WORK. Wykonawca: Codex (podpis „Codex ($N)”). Przeczytaj $d/BRIEF.md oraz $d/PLAN.md i $d/RAPORT.md (jeśli istnieją) i KONTYNUUJ od miejsca przerwania (lub zacznij, jeśli RAPORT.md nie istnieje) – nie zaczynaj od nowa, nie cofaj zrobionego; sprawdź camera-re16-20261211/rear-fix/LOCKS.md. Graf przed grep. Build przez flock $WORK/.android-build.lock; Soong w piaskownicy pada → Ninja z grafu. Bez adb i commitów. $EXTRA Zapisuj postęp w RAPORT/PLAN na bieżąco. Raport po polsku; gdy etap zrobiony – na końcu RAPORT.md „STAN ETAPU $N: zakończony offline”."
  start=$(date +%s)
  out=$(node $C task --background --write --fresh --model gpt-6.3-astra --effort high "$P" 2>&1)
  ID=$(echo "$out" | grep -m1 -oE "task-[a-z0-9]+-[a-z0-9]+")
  echo "== $N round $round codex $ID $(date '+%F %T')"
  [ -n "$ID" ] || { echo "start failed: $(echo "$out" | tail -2)"; sleep 1800; continue; }
  while :; do s=$(st $ID); case "$s" in running|queued|starting|unknown) sleep 60;; *) break;; esac; done
  dur=$(( $(date +%s) - start ))
  echo "job $ID -> $s po ${dur}s $(date '+%F %T')"
  if [ $dur -lt 300 ]; then
    fails=$((fails+1)); t=$(limit_until); now=$(date +%s)
    if [ "$t" -gt "$now" ]; then continue; fi
    # krótkie niepowodzenie bez widocznego limitu: odczekaj rosnąco (30, 60, 120 min max)
    w=$((1800*fails)); [ $w -gt 7200 ] && w=7200
    echo "krótkie niepowodzenie nr $fails bez widocznego limitu, czekam ${w}s"; sleep $w
  else fails=0; fi
done
echo "${N}_LOOP_GAVE_UP $(date '+%F %T')"
