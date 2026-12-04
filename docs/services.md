# Services

Each folder in `apps/` is a service template. Enable one by adding it to `apps:` in a host's `host_vars`. Take only what you need.

URL = `https://<name>.your-domain`. Data = under `/srv/appdata/` on the host.

| Service        | Purpose                   | Where            | Name       | Public | Data                 | Secrets (`vault_…`)                                    |
| -------------- | ------------------------- | ---------------- | ---------- | ------ | -------------------- | ------------------------------------------------------ |
| traefik        | required                  | edge             | -          | -      | traefik/             | cloudflare_dns_token, acme_email, route_redis_password |
| cloudflared    | public access             | edge             | -          | -      | -                    | cloudflare_tunnel_token                                |
| traefik-kop    | routes from further hosts | each docker host | -          | -      | -                    | route_redis_password                                   |
| vaultwarden    | password manager          | edge             | bitwarden  | yes    | vaultwarden/         | vaultwarden_admin_token                                |
| ntfy           | notifications             | edge             | ntfy       | yes    | ntfy/                | ntfy_auth_users                                        |
| authentik      | single sign-on            | edge             | auth       | yes    | authentik/           | authentik\_\*                                          |
| paperless      | documents                 | any              | paperless  | no     | paperless/, NAS      | paperless\_\*                                          |
| audiobookshelf | audiobooks and podcasts   | any              | audiobooks | no     | audiobookshelf/, NAS | -                                                      |
| overseerr      | media requests (Seerr)    | any              | overseerr  | no     | overseerr/           | -                                                      |
| tautulli       | Plex statistics           | any              | tautulli   | no     | tautulli/            | -                                                      |
| homarr         | dashboard                 | any              | homarr     | no     | homarr/              | homarr_encryption_key                                  |
| couchdb        | document database         | any              | couchdb    | no     | couchdb/             | couchdb\_\*                                            |
| bentopdf       | PDF tools                 | any              | pdf        | no     | -                    | -                                                      |
| hermes         | AI agent                  | isolated         | hermes     | no     | hermes/              | hermes\_\*                                             |
| openmemory     | agent memory              | with hermes      | -          | no     | openmemory/          | openmemory\_\*                                         |
| searxng        | web search for the agent  | with hermes      | -          | no     | -                    | searxng_secret_key                                     |
| technitium     | DNS server                | dns              | - (:5380)  | no     | technitium/          | set in the UI                                          |
| uptime-kuma    | monitoring                | any              | uptime     | no     | uptime-kuma/         | set in the UI                                          |
| semaphore      | web UI for Ansible        | any              | semaphore  | no     | semaphore/           | semaphore\_\*                                          |

## Notes

- **No routing labels:** `hermes`, `semaphore`, `uptime-kuma` and `technitium` get their URL from `external_routes`, even on the edge host.
- **Edge only as shipped:** services listed with "edge" publish no port; add one to run them elsewhere.
- **Not on the edge host?** The service needs a published port and the host needs `traefik-kop`.
- **Isolated, dns or other hosts without traefik-kop:** add an entry to `external_routes`.
- **Port clashes:** published ports must be unique per host.
- **Settings** such as NFS paths and languages are in `group_vars/all/vars.yml`.
- **Public** services have the `public` entrypoint label. Remove it if you do not need outside access.
- `semaphore` needs the environment variable `ANSIBLE_CONFIG=ansible/ansible.cfg` for its jobs.
- `traefik/compose.yaml` also runs the Redis that traefik-kop writes to.
