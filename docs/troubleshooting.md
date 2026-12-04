# Troubleshooting

On a host, in `/srv/apps/<name>`:

```bash
sudo docker compose ps
```

```bash
sudo docker compose logs --tail=100
```

| Symptom                                          | Check                                                                                                                                                |
| ------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| Route missing (404) on the edge host             | `traefik.enable=true`, network `proxy`, Traefik logs                                                                                                 |
| Route missing on another host                    | port published? `traefik-kop` logs; host reaches the edge host on 6379; Redis password                                                               |
| Works internally, 404 publicly                   | `entrypoints=websecure,public` label; tunnel rule; CNAME points to the tunnel                                                                        |
| Certificate warning                              | Traefik logs; Cloudflare API token; wait a few minutes after first start                                                                             |
| 502                                              | app container running? port label correct? VM firewall?                                                                                              |
| Home Assistant returns 400                       | `trusted_proxies`                                                                                                                                    |
| NFS volume fails                                 | share allows the host's address; after changing volume options: `docker compose down`, `docker volume rm <name>`, deploy (does not delete NAS files) |
| Changed `.env` or config not applied             | deploy again; check the file in `/srv/apps/<name>`                                                                                                   |
| DNS down                                         | `ip a` on the DNS pair shows who holds the virtual IP; `sudo systemctl status keepalived`                                                            |
| Locked out by the firewall                       | Proxmox console: `pve-firewall stop`                                                                                                                 |
| Ansible `UNREACHABLE`                            | host running? SSH key? right user (`ansible_user`)?                                                                                                  |
| `create-vm.yml` failed halfway and a rerun skips | the half-built VM exists: check its ID, remove it on that host with `qm destroy <id>`, run again (same for template 9000)                            |
| `role ... was not found`                         | run inside `ansible/`, or set `ANSIBLE_CONFIG=ansible/ansible.cfg`                                                                                   |
| Ansible vault error                              | wrong password, or `vault.yml` not encrypted/created                                                                                                 |

Routes that traefik-kop wrote (on the edge host, in `/srv/apps/traefik`):

```bash
sudo docker compose exec redis sh -c 'redis-cli -a "$1" --scan --pattern "traefik/*"' _ "$(sudo sed -n "s/^REDIS_PASSWORD='\(.*\)'/\1/p" .env)"
```
