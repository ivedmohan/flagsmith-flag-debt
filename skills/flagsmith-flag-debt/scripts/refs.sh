#!/usr/bin/env bash
# Every code reference to a flag, following constants that hold its name.
#   refs.sh <flag> [DIR]   ->  file:line: code
set -uo pipefail
F=$1; D=${2:-.}
g() { if command -v rg >/dev/null; then rg -n --no-messages -F "$1" "$D" -g '!node_modules' -g '!.git' -g '!*.lock' -g '!flagsmith.json' -g '!*.md'
     else grep -rnF --exclude-dir=node_modules --exclude-dir=.git --exclude='*.lock' --exclude=flagsmith.json --exclude='*.md' "$1" "$D"; fi; }
HITS=$(g "$F")
# Constants defined on the same line as the flag name (NEW_CHECKOUT: "new_checkout", FLAG_X = 'new_checkout').
CONSTS=$(printf '%s\n' "$HITS" | grep -oE '[A-Za-z_][A-Za-z0-9_]*\s*[:=]\s*["'"'"']'"$F"'["'"'"']' | sed -E 's/\s*[:=].*//' | sort -u)
for C in $CONSTS; do [ "$C" = "$F" ] || HITS+=$'\n'"$(g "$C" | grep -vF "$F")"; done
printf '%s\n' "$HITS" | grep -v '^$' | sort -u -t: -k1,1 -k2,2n
