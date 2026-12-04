# Ansible in five minutes

Ansible connects over SSH and makes a system match a description. Nothing is installed as an agent, and running a playbook again only changes what differs.

```mermaid
flowchart LR
  inv["inventory: which systems"] --> pb["playbook: what to do where"]
  vars["group_vars / host_vars: differences"] --> pb
  vault["vault.yml: encrypted secrets"] --> pb
  pb --> role["roles: reusable steps"] --> host[(target hosts)]
```

| Term      | Here                                                                               |
| --------- | ---------------------------------------------------------------------------------- |
| Inventory | `ansible/inventory/hosts.yml`                                                      |
| Variables | `group_vars/all/vars.yml` (everyone), `host_vars/<host>.yml` (one host; overrides) |
| Vault     | `group_vars/all/vault.yml`                                                         |
| Playbook  | `ansible/playbooks/*.yml`                                                          |
| Role      | `ansible/roles/*`                                                                  |
| Template  | `*.j2`; `{{ name }}` is replaced by a variable                                     |

| Playbook        | Does                                                  |
| --------------- | ----------------------------------------------------- |
| `site.yml`      | base system, Docker, keepalived, Tailscale, then apps |
| `deploy.yml`    | apps only                                             |
| `update.yml`    | OS upgrades, one host at a time, reboots if needed    |
| `create-vm.yml` | creates a VM on a Proxmox host                        |
| `firewall.yml`  | VM firewall rules                                     |

Useful options (run inside `ansible/`):

| Option             | Effect                               |
| ------------------ | ------------------------------------ |
| `--ask-vault-pass` | needed once `vault.yml` exists       |
| `--limit server01` | only that host                       |
| `--check --diff`   | preview; not complete for every step |
| `-v`               | more output                          |
| `-e name=value`    | set a variable for this run          |

Reading the result: `ok` unchanged, `changed` modified, `failed` stopped for that host, `unreachable` no SSH.
Secrets are hidden (`no_log`), so errors in those steps are terse; check the variable names in the vault.
