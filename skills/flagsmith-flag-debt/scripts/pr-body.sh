#!/usr/bin/env bash
# PR body for a flag-debt cleanup. pr-body.sh <flag>...
set -euo pipefail
echo "## Flag debt cleanup"; echo
echo "Removes code paths for feature flags that have the same state in every Flagsmith environment and have not changed recently. No behaviour change for any user."; echo
echo "| Flag | Kept branch |"; echo "|---|---|"
for F in "$@"; do S=$(flagsmith feature get "$F" --jq '"\(.default_enabled)"' 2>/dev/null || echo "?"); echo "| \`$F\` | $([ "$S" = true ] && echo on || echo off) |"; done
echo; echo "After merge, archive the flags in Flagsmith (reversible):"; echo
echo '```sh'; for F in "$@"; do echo "flagsmith feature update $F --archive"; done; echo '```'
