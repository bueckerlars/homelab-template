#!/bin/bash
# Listed apps exist and are documented, and every vault_ variable is in the example file.
set -euo pipefail
fail=0
for a in $(ruby -ryaml -e 'puts Dir["ansible/inventory/host_vars/*.yml"].flat_map { |f| YAML.load_file(f)["apps"] || [] }'); do
  grep -qE "^\| $a +\|" docs/services.md || {
    echo "MISSING in docs/services.md: $a"
    fail=1
  }
  [[ -f apps/$a/compose.yaml && -f apps/$a/env.j2 ]] || {
    echo "MISSING apps/$a"
    fail=1
  }
done
# Variable names contain no spaces
# shellcheck disable=SC2013
for v in $(grep -rhoE 'vault_[a-z0-9_]+' apps ansible/roles | sort -u); do
  grep -q "^$v:" ansible/inventory/group_vars/all/vault.yml.example || {
    echo "MISSING in vault.yml.example: $v"
    fail=1
  }
done
exit $fail
