#!/bin/bash
# Kolejka zadań Codexa, maks. 2 naraz. Użycie: queue.sh RUND name:effort ...  (RUND = katalog rundy z prompts/)
W=$WORK; R=$1; shift
C=$HOME/.claude/plugins/cache/openai-codex/codex/1.0.6/scripts/codex-companion.mjs
MAX=2; cd "$W" || exit 1
declare -A RUN
launch() {
  local n=${1%%:*} e=${1#*:} part=""
  [ -n "$(ls -A "$R/$n" 2>/dev/null)" ] && part="PARTIAL WORK: earlier attempts of this task stopped at the Codex usage limit. Their output is already in $R/$n/. Reuse it, do not redo finished steps, continue to the full deliverable. Save intermediate results often (README draft early) because the limit may stop you again."
  local ctx="CURRENT STATE (4.12.2026): the phone runs ROM v21 = test release with EVERY camera option ON (rom-current-20261124/ROM-12L-v21/README.md); the tree == v21. Results go into ROM v22 where the owner wants every option enabled by default (keep code behind a property, state the value to enable). Do not run a full Android build and do not touch android-19/out/. At most one other Codex task runs in parallel."
  local prompt="$(sed "s#<out>#${R#$W/}/$n#g" $R/prompts/common.txt)

$ctx

$(sed "s#<out>#${R#$W/}/$n#g" $R/prompts/$n.md)

$part"
  local out id
  out=$(node $C task --background --write --fresh --effort "$e" "$prompt" 2>&1)
  id=$(echo "$out" | grep -oE "task-[a-z0-9]+-[a-z0-9]+" | head -1)
  if [ -z "$id" ]; then echo "$(date +%H:%M) $n: START FAILED $out"; return 1; fi
  RUN[$id]=$n; echo "$(date +%H:%M) $n: started $id ($e)"; echo "$n $id" >> "$R/launch/jobs.txt"
}
Q=("$@"); LIM=0
while [ ${#Q[@]} -gt 0 ] || [ ${#RUN[@]} -gt 0 ]; do
  while [ ${#RUN[@]} -lt $MAX ] && [ ${#Q[@]} -gt 0 ]; do launch "${Q[0]}"; Q=("${Q[@]:1}"); done
  sleep 60
  for id in "${!RUN[@]}"; do
    s=$(node $C status $id 2>&1 || true)
    st=$(echo "$s" | grep -m1 -oE "^- $id \| [a-z_]+" | awk '{print $4}')
    if echo "$s" | grep -qiE "usage limit|try again at"; then
      echo "$(date +%H:%M) ${RUN[$id]}: LIMIT $(echo "$s" | grep -m1 -oiE 'try again at [^.]*')"; unset "RUN[$id]"; LIM=1
      [ ${#Q[@]} -gt 0 ] && echo "$(date +%H:%M) KOLEJKA ZATRZYMANA (limit), nieuruchomione: ${Q[*]}"; Q=(); continue
    fi
    case "$st" in running|queued|starting|unknown|"") ;; *) echo "$(date +%H:%M) ${RUN[$id]}: $st"; unset "RUN[$id]";; esac
  done
done
echo "$(date +%H:%M) KOLEJKA KONIEC $(basename $R) limit=$LIM"
exit $LIM
