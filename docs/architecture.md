# Architecture

Think in **roles**, not machines. One machine can hold several roles; add machines when you need isolation, memory or availability.

## Roles

| Inventory group | Role                                   | Required |
| --------------- | -------------------------------------- | -------- |
| `edge`          | reverse proxy, public tunnel, services | yes, one |
| `docker`        | further service hosts                  | no       |
| `test`          | on-demand test system                  | no       |
| `proxmox`       | hypervisors                            | no       |
| `dns`           | DNS pair with a virtual IP             | no       |
| `vpn`           | VPN subnet router and exit node        | no       |

## Growing

```mermaid
flowchart LR
  s1["Stage 1: one host (edge)"] --> s2["Stage 2: add docker hosts"] --> s3["Stage 3: add DNS pair, VPN, test, isolation"]
```

- Split by **task** when it helps: user-facing services, internal tools, untrusted workloads, infrastructure.
- Put the second DNS server on different hardware than the first.
- Name machines by position (`pve1`) and VMs by task (`apps01`, `agent01`), so names survive hardware changes.

## Sizing

Add up what services use, leave about a quarter free, and keep 1-2 GB for the hypervisor. Databases, document OCR and AI agents are the hungry ones. Measure before buying.

## Storage

| Where                       | Content                   |
| --------------------------- | ------------------------- |
| Local disk, `/srv/appdata/` | databases and app state   |
| NAS (optional)              | media, documents, backups |

## Not managed by Ansible

Hypervisor installation, NAS, router, Cloudflare account, DNS records, Home Assistant OS.

## Known limits

- The edge host is a single point of failure for web access.
- Several hosts spread load; they are not high availability.
