# homelab-template

[![check](https://github.com/bueckerlars/homelab-template/actions/workflows/check.yml/badge.svg)](https://github.com/bueckerlars/homelab-template/actions/workflows/check.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A template for a small homelab that stays secure and needs little maintenance: Docker Compose on Debian, configured with Ansible, optionally on Proxmox. It works with one machine and grows to several.

> [!WARNING]
> This is a starting point, not a tested product. The template has not been run end to end on real hardware. Read the playbooks before you run them.

## Contents

- [Features](#features)
- [How it fits together](#how-it-fits-together)
- [Requirements](#requirements)
- [Quick start](#quick-start)
- [Usage](#usage)
- [Repository layout](#repository-layout)
- [Documentation](#documentation)
- [Contributing](#contributing)
- [License](#license)

## Features

- One folder per service; adding a service means adding a folder and one list entry
- One reverse proxy (Traefik) that discovers services from labels, on every host
- Internal by default; public access only through a Cloudflare Tunnel, opt-in per service
- Encrypted secrets in the repository (Ansible Vault), with hooks that block plain-text ones
- Pinned versions, updated through Renovate pull requests
- Nightly database dumps
- Optional: DNS failover, VPN, VM creation, VM firewall, isolation for untrusted workloads

## How it fits together

```mermaid
flowchart LR
  internet((Internet)) --> tunnel[Cloudflare Tunnel] --> proxy
  home((LAN / VPN)) --> proxy[edge host: Traefik]
  proxy --> a[services on the edge host]
  proxy --> b[services on further hosts]
  proxy --> c[devices outside Docker]
```

## Requirements

| What        | Needed                                                    |
| ----------- | --------------------------------------------------------- |
| One server  | any x86-64 or arm64 machine or VM running Debian 13       |
| Domain      | DNS managed by Cloudflare (certificates and tunnel)       |
| Workstation | Git, Ansible, [prek](https://prek.j178.dev), Docker, Ruby |
| Optional    | Proxmox hosts, a NAS with NFS, Tailscale                  |

## Quick start

1. Click **Use this template** on GitHub and create a **private** repository: your copy will describe your network.
2. Clone it and install the tools (macOS shown):
   ```bash
   brew install ansible prek
   ```
   ```bash
   prek install
   ```
   ```bash
   ansible-galaxy collection install -r ansible/requirements.yml
   ```
3. Follow [Setup](docs/setup.md).

## Usage

Run inside `ansible/`. Add `--ask-vault-pass` once you have a vault.

| Task                     | Command                                                               |
| ------------------------ | --------------------------------------------------------------------- |
| Set up a host and deploy | `ansible-playbook playbooks/site.yml --limit server01`                |
| Deploy services          | `ansible-playbook playbooks/deploy.yml`                               |
| Preview changes          | `ansible-playbook playbooks/deploy.yml --check --diff`                |
| Update operating systems | `ansible-playbook playbooks/update.yml`                               |
| Create a Proxmox VM      | `ansible-playbook playbooks/create-vm.yml -e pve=pve1 -e vm=server01` |
| Apply VM firewall rules  | `ansible-playbook playbooks/firewall.yml`                             |
| Edit secrets             | `ansible-vault edit inventory/group_vars/all/vault.yml`               |

## Repository layout

```text
apps/<name>/        service template: compose.yaml, env.j2, optional templates/ and app.yml
apps/_example/      skeleton for a new service
ansible/inventory/  your hosts, variables, secrets and services per host
ansible/playbooks/  entry points
ansible/roles/      reusable steps
scripts/            hook scripts and tests
docs/               documentation
```

## Documentation

| Document                                       | Read it to                               |
| ---------------------------------------------- | ---------------------------------------- |
| [Principles](docs/principles.md)               | understand why the lab is built this way |
| [Architecture](docs/architecture.md)           | plan hosts, roles and sizing             |
| [Network](docs/network.md)                     | plan addresses, DNS, routing and access  |
| [Setup](docs/setup.md)                         | build your lab                           |
| [Services](docs/services.md)                   | pick services and see what each needs    |
| [Operations](docs/operations.md)               | add, expose, update and remove services  |
| [Backup and recovery](docs/backup-recovery.md) | protect and restore data                 |
| [Troubleshooting](docs/troubleshooting.md)     | fix common problems                      |
| [Ansible](docs/ansible.md)                     | learn the automation basics              |

## Contributing

Improvements are welcome, see [CONTRIBUTING.md](CONTRIBUTING.md). Report security problems as described in [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)
