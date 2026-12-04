#!/bin/bash
# Tests the secret hooks in a throwaway repository.
# Test values with a literal $ are meant to stay unexpanded
# shellcheck disable=SC2016
set -euo pipefail
unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp "$root/.pre-commit-config.yaml" "$root/.gitleaks.toml" "$tmp/"
mkdir -p "$tmp/scripts/hooks"
cp "$root/scripts/hooks/links.rb" "$tmp/scripts/hooks/"
cd "$tmp"
git init -q
# Only the secret and link hooks; the others need the real repository
export SKIP=mdformat,actionlint,ansible-lint,compose,repo-consistency,ansible,db-dumps-test
fail=0
expect() { # expect <block|allow> <file> <content>
  git rm -rqf --cached . >/dev/null 2>&1 || true
  printf '%s\n' "$3" >"$2"
  git add -f "$2" .pre-commit-config.yaml .gitleaks.toml
  if out=$(prek run 2>&1); then got=allow; else got=block; fi
  [[ $got == "$1" ]] || {
    echo "FAIL expected $1: $2 / $3"
    echo "$out" | tail -n 15
    fail=1
  }
  rm "$2"
}
# Test values are assembled at runtime so this file does not trigger the scan
pw=hunter2hunter2
rnd=Zq8vN3xLk7Rt2Wm9Yb4Hd6Fs1Jc5Pg0A
expect block .env "A=1"
expect block vault.yml "vault_x: abc"
expect allow vault.yml '$ANSIBLE_VAULT;1.1;AES256'
expect block a.yml "db_password: $pw"
expect block a.env.j2 "API_TOKEN='$pw'"
expect block a.txt "-----BEGIN OPENSSH ""PRIVATE KEY-----"
expect block a.txt "tskey-""auth-$rnd"
expect block a.txt "ghp_""${rnd}x7Qa"
expect block a.txt 'x: $argon2''id$v=19$m=65540,t=3,p=4$'"$rnd\$$rnd"
expect block vault.yml.example 'vault_x: "abc"'
expect allow vault.yml.example 'vault_x: ""   # comment'
expect allow a.yml 'db_password: "{{ vault_db_password }}"'
expect allow a.yml 'DB_PASSWORD: "${DB_PASSWORD}"'
expect allow a.yml 'admin_ssh_key: "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIexample"'
expect allow a.yml "db_password: $pw # gitleaks:allow"
expect allow a.md $'# One Two\n[x](#one-two) [y](https://example.com/z) `[z](nope)`'
expect block a.md '[x](missing.md)'
expect block a.md $'# One\n[x](#two)'
[[ $fail == 0 ]] && echo "hook tests OK"
exit $fail
