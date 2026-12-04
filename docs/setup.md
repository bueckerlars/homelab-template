# Setup

```mermaid
flowchart LR
  A[1 Workstation] --> B[2 Describe] --> C[3 Secrets] --> D[4 External] --> E[5 Hosts] --> F[6 Deploy] --> G[7 DNS] --> H[8 Check]
```

Start with one host. Everything marked *optional* can follow later.

## 1. Workstation

Needed: Git, Ansible, prek, Docker and Ruby (shipped with macOS).

```bash
prek install
```

```bash
ansible-galaxy collection install -r ansible/requirements.yml
```

Create an SSH key if you have none:

```bash
ssh-keygen -t ed25519
```

## 2. Describe your lab

| File                                        | Set                                                   |
| ------------------------------------------- | ----------------------------------------------------- |
| `ansible/inventory/group_vars/all/vars.yml` | domain, time zone, user, public SSH key, network      |
| `ansible/inventory/hosts.yml`               | your hosts, by role ([Architecture](architecture.md)) |
| `ansible/inventory/host_vars/<host>.yml`    | services per host, optional `vm:` and routes          |

`admin_ssh_key` is the **public** key and safe to commit.

Check:

```bash
git add -A
```

```bash
prek run --all-files
```

**The following commands run inside `ansible/`.**

## 3. Secrets

```bash
cp inventory/group_vars/all/vault.yml.example inventory/group_vars/all/vault.yml
```

Fill in the values for the services you use; leave the rest empty. Then encrypt:

```bash
ansible-vault encrypt inventory/group_vars/all/vault.yml
```

**Store the vault password outside this lab.** Without it the secrets are lost.

## 4. External services

| Where                 | What                                                                                                           |
| --------------------- | -------------------------------------------------------------------------------------------------------------- |
| Cloudflare            | API token with Zone DNS Edit, as `vault_cloudflare_dns_token`                                                  |
| Cloudflare Zero Trust | tunnel with public hostname `*.your-domain` to `http://traefik:8000`; token as `vault_cloudflare_tunnel_token` |
| NAS (optional)        | NFS shares for the services that use them, restricted to their host; a share for backups                       |
| Tailscale (optional)  | auth key as `vault_tailscale_authkey`                                                                          |

## 5. Hosts

Every host needs Debian 13, a static address, your SSH key and a user named like `admin_user` with passwordless sudo. In a `dns` or `vpn` LXC, `root` is fine (set `ansible_user: root` on that host).

**Optional, on Proxmox:** add the hypervisors to the `proxmox` group, allow your key (`ssh-copy-id root@<address>`), give the host a size and create it:

```yaml
vm: {id: 101, cores: 2, memory: 4096, disk: 40G}
```

```bash
ansible-playbook playbooks/create-vm.yml -e pve=pve1 -e vm=server01 --ask-vault-pass
```

A VPN LXC additionally needs `/dev/net/tun`.

## 6. Deploy

Services listed in `host_vars` are started. When rebuilding from backups, deploy with `-e start_apps=false` first, restore the data, then deploy again.

Deploy the edge host first:

```bash
ansible-playbook playbooks/site.yml --limit server01 --ask-vault-pass
```

## 7. DNS

1. On your local DNS server: `*.your-domain` to the edge host.
2. For every public service, a Cloudflare CNAME to `<tunnel-id>.cfargotunnel.com` (proxied).
3. If Home Assistant is behind the proxy, add the edge host to `http.trusted_proxies` and enable `use_x_forwarded_for`.

## 8. Check

- Create accounts in new services and turn off open registration.
- A public service works over mobile data; an internal one does **not**.
- Set up backups and restore one ([Backup and recovery](backup-recovery.md)).

**Optional, Proxmox firewall:** make sure you have console access (`pve-firewall stop` undoes a lockout), enable the firewall under Datacenter, then run `playbooks/firewall.yml`.
