#!/usr/bin/env bash
# Find flag debt. Prints one compact line per candidate; nothing else.
#   scan.sh [--days N] [--repo DIR] [--project ID|NAME] [--all]
# Verdicts: orphan (no code refs), settled (same state everywhere, no overrides,
# quiet for N days, still referenced). --all also prints "keep" rows.
set -euo pipefail
DAYS=30; REPO=.; PROJECT=""; ALL=0
while [ $# -gt 0 ]; do case "$1" in
  --days) DAYS=$2; shift 2;; --repo) REPO=$2; shift 2;; --project|-p) PROJECT=$2; shift 2;;
  --all) ALL=1; shift;; *) echo "unknown arg $1" >&2; exit 2;; esac; done
PARGS=(); [ -n "$PROJECT" ] && PARGS=(-p "$PROJECT"); 

if [ -n "$PROJECT" ]; then PID=$(flagsmith project get "$PROJECT" --jq .id)
else PID=$(flagsmith config --jq '.project.value'); fi
[ -z "$PID" ] || [ "$PID" = null ] && { echo "no project: run flagsmith init or pass --project" >&2; exit 1; }
ENVS=$(flagsmith environment list ${PARGS[@]+"${PARGS[@]}"} --jq '.[] | "\(.id)\t\(.name)"')
[ -z "$ENVS" ] && { echo "no environments" >&2; exit 1; }

NOW=$(date -u +%s)
# One API call per environment, filtered server-side to the fields we need.
ROWS=""
while IFS=$'\t' read -r EID ENAME; do
  R=$(flagsmith api "/api/v1/projects/$PID/features/?environment=$EID&page_size=500&is_archived=false" --json \
      | jq -r --arg env "$ENAME" '.results[] | select(.is_archived|not)
        | [.name, $env, (.environment_feature_state.enabled|tostring),
           (.num_segment_overrides|tostring), ((.num_identity_overrides // 0)|tostring),
           .created_date, .last_modified_in_any_environment] | @tsv')
  ROWS+="$R"$'\n'
done <<< "$ENVS"

# Grep once per flag; count references outside the skill itself and node_modules.
refs() {
  if command -v rg >/dev/null; then rg -c --no-messages -F "$1" "$REPO" -g '!node_modules' -g '!.git' -g '!*.lock' -g '!flagsmith.json' 2>/dev/null | awk -F: '{s+=$NF} END{print s+0}' || true
  else grep -rF --exclude-dir=node_modules --exclude-dir=.git --exclude='*.lock' --exclude=flagsmith.json -c "$1" "$REPO" 2>/dev/null | awk -F: '{s+=$NF} END{print s+0}' || true; fi
}

printf '%s' "$ROWS" | awk -F'\t' 'NF>0{ n=$1; names[n]=1; envs[n]++; st[n,$3]++; ov[n]+=$4+$5; cr[n]=$6; lm[n]=$7 }
  END{ for (n in names) printf "%s\t%d\t%d\t%d\t%d\t%s\t%s\n", n, envs[n], st[n,"true"]+0, st[n,"false"]+0, ov[n], cr[n], lm[n] }' \
| sort | while IFS=$'\t' read -r NAME NENV NON NOFF NOV CREATED LASTMOD; do
  C=$(date -u -j -f '%Y-%m-%dT%H:%M:%S' "${CREATED:0:19}" +%s 2>/dev/null || date -u -d "${CREATED:0:19}" +%s)
  M=$(date -u -j -f '%Y-%m-%dT%H:%M:%S' "${LASTMOD:0:19}" +%s 2>/dev/null || date -u -d "${LASTMOD:0:19}" +%s)
  AGE=$(( (NOW-C)/86400 )); QUIET=$(( (NOW-M)/86400 ))
  N=$(refs "$NAME")
  if [ "$N" -eq 0 ]; then V=orphan; STATE="-"
  elif [ "$NOV" -eq 0 ] && [ "$QUIET" -ge "$DAYS" ] && { [ "$NON" -eq "$NENV" ] || [ "$NOFF" -eq "$NENV" ]; }; then
    V=settled; [ "$NON" -eq "$NENV" ] && STATE=on || STATE=off
  else V=keep; STATE="on:$NON off:$NOFF ovr:$NOV"; fi
  [ "$V" = keep ] && [ "$ALL" -eq 0 ] && continue
  printf '%s\t%s\t%s\tenvs=%s\tage=%sd\tquiet=%sd\trefs=%s\n' "$NAME" "$V" "$STATE" "$NENV" "$AGE" "$QUIET" "$N"
done
