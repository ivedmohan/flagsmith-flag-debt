#!/usr/bin/env bash
# Archive features (reversible). archive.sh [--project ID] <flag> [<flag>...]
set -euo pipefail
PARGS=(); if [ "${1:-}" = "--project" ] || [ "${1:-}" = "-p" ]; then PARGS=(-p "$2"); shift 2; fi
[ $# -eq 0 ] && { echo "usage: archive.sh [-p PROJECT] <flag>..." >&2; exit 2; }
for F in "$@"; do
  flagsmith feature update "$F" ${PARGS[@]+"${PARGS[@]}"} --archive --yes --jq '"\(.name): archived"' || echo "$F: FAILED"
done
