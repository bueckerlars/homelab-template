#!/bin/bash
# Syntax and templates, on a copy without the real vault so no password is needed.
set -euo pipefail
command -v ansible-playbook >/dev/null || {
  echo "ERROR ansible is not installed (brew install ansible)"
  exit 1
}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R ansible apps "$tmp/"
rm -f "$tmp/ansible/inventory/group_vars/all/vault.yml"
sed 's/: *""/: "dummy"/' ansible/inventory/group_vars/all/vault.yml.example >"$tmp/vault.yml"
cp scripts/render-test.yml "$tmp/ansible/playbooks/"
cd "$tmp/ansible"
export PYTHONWARNINGS=ignore
for p in playbooks/*.yml; do
  out=$(ansible-playbook "$p" --syntax-check -e pve=pve1 -e vm=server01 2>&1) || {
    echo "ERROR syntax $p: $out"
    exit 1
  }
done
out=$(ansible-playbook playbooks/render-test.yml -e "@$tmp/vault.yml" 2>&1) || {
  echo "ERROR templates:"
  echo "$out" | grep -E 'ERROR|fatal' | head -n 10
  exit 1
}
# Firewall rules against a made-up lab with all roles
cp "$OLDPWD"/scripts/test-firewall*.yml "$tmp/"
mkdir -p "$tmp/scripts" && mv "$tmp"/test-firewall*.yml "$tmp/scripts/"
out=$(ansible-playbook -i "$tmp/scripts/test-firewall.inventory.yml" "$tmp/scripts/test-firewall.yml" 2>&1) || {
  echo "ERROR firewall test:"
  echo "$out" | grep -E 'ERROR|fatal|assertion' | head -n 10
  exit 1
}
