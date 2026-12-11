#!/bin/bash
# Kolejka zadań re8: maks. 2 naraz. Użycie: queue.sh name:effort ...  (log: queue.log)
W=$WORK; R=$W/camera-re8-20261203
C=$HOME/.claude/plugins/cache/openai-codex/codex/1.0.6/scripts/codex-companion.mjs
MAX=2; cd "$W" || exit 1
declare -A RUN   # id -> name
launch() {
  local n=${1%%:*} e=${1#*:} part=""
  [ -n "$(ls -A "$R/$n" 2>/dev/null)" ] && part="PARTIAL WORK: earlier attempts of this task stopped at the Codex usage limit. Their output is already in $R/$n/ (tools, tests, build/ disassembly, evidence). Reuse it, do not redo finished steps, continue to the full deliverable. Save intermediate results often (README draft early) because the limit may stop you again."
  local ctx="CURRENT STATE (4.12.2026): the phone runs v19 with the owner's camera fixes enabled; v20 (tree content) is built and not flashed; results of this round go into ROM v21. No full Android build is running; still do not run one and do not touch android-19/out/. Only ONE other re8 task runs in parallel."
  local prompt="$(sed "s#<out>#camera-re8-20261203/$n#g" $R/prompts/common.txt)

$ctx

$(cat $R/prompts/$n.md)

$part"
  local out id
  out=$(node $C task --background --write --fresh --effort "$e" "$prompt" 2>&1)
  id=$(echo "$out" | grep -oE "task-[a-z0-9]+-[a-z0-9]+" | head -1)
  if [ -z "$id" ]; then echo "$(date +%H:%M) $n: START FAILED $out"; return 1; fi
  RUN[$id]=$n; echo "$(date +%H:%M) $n: started $id ($e)"; echo "$n $id" >> "$R/launch/jobs.txt"
}
Q=("$@")
while [ ${#Q[@]} -gt 0 ] || [ ${#RUN[@]} -gt 0 ]; do
  while [ ${#RUN[@]} -lt $MAX ] && [ ${#Q[@]} -gt 0 ]; do launch "${Q[0]}"; Q=("${Q[@]:1}"); done
  sleep 60
  for id in "${!RUN[@]}"; do
    s=$(node $C status $id 2>&1 || true)
    st=$(echo "$s" | grep -m1 -oE "^- $id \| [a-z_]+" | awk '{print $4}')
    if echo "$s" | grep -qiE "usage limit|try again at"; then
      echo "$(date +%H:%M) ${RUN[$id]}: LIMIT $(echo "$s" | grep -m1 -oiE 'try again at [^.]*')"; unset "RUN[$id]"
      echo "$(date +%H:%M) KOLEJKA ZATRZYMANA (limit), nieuruchomione: ${Q[*]}"; Q=(); continue
    fi
    case "$st" in running|queued|starting|"") ;; *) echo "$(date +%H:%M) ${RUN[$id]}: $st"; unset "RUN[$id]";; esac
  done
done
echo "$(date +%H:%M) KOLEJKA KONIEC"
