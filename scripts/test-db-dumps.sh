#!/bin/bash
# Tests the dump runner with fake apps.
set -euo pipefail
cd "$(dirname "$0")/.."
run=ansible/roles/compose_apps/files/db-dumps
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$t/apps/good" "$t/apps/bad" "$t/out/good" "$t/out/bad"
echo 'echo data' >"$t/apps/good/dump.sh"
printf 'echo partial\nfalse\n' >"$t/apps/bad/dump.sh"
for i in 1 2 3 4 5 6 7 8; do touch "$t/out/good/good-2000010$i.dump" "$t/out/bad/bad-2000010$i.dump"; done
if APPS_DIR=$t/apps DUMP_DIR=$t/out "$run" 2>/dev/null; then
  echo "FAIL: a failed dump must exit non-zero"
  exit 1
fi
good=("$t"/out/good/*) bad=("$t"/out/bad/*)
[[ ${#good[@]} == 7 && ! -e $t/out/good/good-20000102.dump && -e $t/out/good/good-20000103.dump ]] || {
  echo "FAIL: retention"
  exit 1
}
[[ ${#bad[@]} == 8 ]] || {
  echo "FAIL: failed run must keep old dumps and no partial file"
  exit 1
}
echo "dump tests OK"
