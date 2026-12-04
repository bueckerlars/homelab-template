# Network

## Address plan

Reserve blocks before assigning addresses, and keep DHCP out of them. Example for a `/24`:

| Range     | Use                                 |
| --------- | ----------------------------------- |
| .1-.9     | router, DNS and its virtual IP, VPN |
| .10       | NAS                                 |
| .11-.19   | hypervisors                         |
| .20-.39   | VMs                                 |
| .40-.49   | switches and bridges                |
| .50-.250  | DHCP                                |
| .251-.254 | reserve                             |

Your addresses live in `ansible/inventory/hosts.yml` and `group_vars/all/vars.yml`.

## Request routing

```mermaid
flowchart LR
  user((Public user)) --> cloudflare --> cloudflared
  cloudflared -->|"entrypoint public :8000"| T[Traefik]
  home((LAN / VPN)) -->|"DNS *.your-domain = edge host"| W["entrypoint websecure :443"] --> T
  T -->|Docker labels| A1[services on the edge host]
  T -->|Redis routes| A2[services on docker hosts]
  T -->|external_routes| X[devices outside Docker]
  kop[traefik-kop on docker hosts] -->|writes routes| R[(Redis on the edge host)]
  R --> T
```

- Routes are internal unless they also list the `public` entrypoint.
- Certificates: one Let's Encrypt wildcard through the Cloudflare DNS challenge, so internal names get valid certificates too.
- Devices without labels: `external_routes` in the edge host's `host_vars`.

## DNS

Point `*.your-domain` to the edge host on your local DNS server (for example Technitium, Pi-hole or AdGuard Home).

For failover, put two hosts in the `dns` group. keepalived gives them a shared virtual IP (`dns_server`):

```yaml
# host_vars of the first server; the second uses BACKUP and a lower priority
keepalived_state: MASTER
keepalived_priority: 150
keepalived_interface: eth0
```

The router hands out only the virtual IP. Also set or disable its IPv6 DNS, and keep both servers' records identical.

## VM firewall

`firewall.yml` writes Proxmox firewall rules for every `edge` or `docker` host that has `vm:` in its `host_vars`.

| Host type | Allowed inbound                                   |
| --------- | ------------------------------------------------- |
| edge      | LAN: 22, 80, 443; hosts running traefik-kop: 6379 |
| docker    | LAN: 22; edge: all TCP                            |
| isolated  | LAN: 22; edge: `firewall_ports`                   |

Mark untrusted hosts with:

```yaml
isolated: true
firewall_ports: [9119] # ports the reverse proxy may reach
```

An isolated host reaches the internet, DNS and the proxy on 443, nothing else in the LAN. Other VMs drop its traffic, and so they do for `test` hosts. Because it runs no traefik-kop, add its routes to `external_routes`.

## Remote access

A host in the `vpn` group advertises your LAN through Tailscale. Do not forward ports on the router.
