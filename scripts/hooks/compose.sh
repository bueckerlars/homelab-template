#!/bin/bash
# Every compose file is valid and gets all its variables from env.j2.
set -euo pipefail
fail=0
env=$(mktemp)
trap 'rm -f "$env"' EXIT
for f in apps/*/compose.yaml; do
  d=$(dirname "$f")
  grep -oE '^[A-Z_]+=' "$d/env.j2" | sed 's/$/x/' >"$env" || true
  out=$(docker compose --env-file "$env" -f "$f" config -q 2>&1) || {
    echo "ERROR $f: $out"
    fail=1
  }
  [[ $out == *"variable is not set"* ]] && {
    echo "MISSING in $d/env.j2: $out"
    fail=1
  }
done
exit $fail
