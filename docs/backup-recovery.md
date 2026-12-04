# Backup and recovery

## What is covered

| Data                                           | Method                           | State                  |
| ---------------------------------------------- | -------------------------------- | ---------------------- |
| VMs and containers                             | hypervisor backup job to the NAS | set up by hand         |
| NAS datasets                                   | snapshots and replication        | set up by hand         |
| Vaultwarden, Paperless and Authentik databases | nightly dumps (below)            | automatic after deploy |
| Off-site copy of irreplaceable data            | your choice                      | **set this up**        |
| Repository                                     | Git remote                       | push your changes      |
| Vault password                                 | stored outside the lab           | your job               |

## Database dumps

At 02:00 each Docker host writes dumps to `/srv/dumps/<app>/` and keeps the newest 7. Schedule your machine backup **after** 03:00 so it includes them.

Run now, then check the result:

```bash
sudo db-dumps
```

```bash
sudo ls -l /srv/dumps/*/
```

**Failures are not reported anywhere.** Look now and then:

```bash
systemctl status db-dumps
```

A new database app gets a `dump:` command in its `app.yml` that writes the dump to stdout. After removing or moving an app, delete `/srv/apps/<name>/dump.sh` on the old host.

Restore:

- **Paperless, Authentik:** start only the database service with an empty data directory, then `pg_restore -U <user> -d <db> --no-owner --exit-on-error` with the dump on stdin (`docker compose exec -T <service> ...`).
- **Vaultwarden:** stop it, copy the dump to `/srv/appdata/vaultwarden/db.sqlite3`, delete `db.sqlite3-wal` and `db.sqlite3-shm`, start it. Attachments and keys come from the machine backup.

## Other apps

File-based apps: stop first, then archive.

```bash
cd /srv/apps/<name> && sudo docker compose stop && sudo tar cpf ~/<name>.tar -C /srv/appdata/<name> . && sudo docker compose start
```

## Recovery

```mermaid
flowchart TD
  Q{What broke?}
  Q -->|one app| A[restore its data directory or dump]
  Q -->|a VM| B[restore it from the hypervisor backup]
  Q -->|a host| C[reinstall, restore guests or deploy again]
  Q -->|everything but the backups| D[follow Setup, then restore data]
```

**One app:** `docker compose down`, move `/srv/appdata/<name>` aside, extract the archive with `sudo tar xpf`, deploy. For databases, see above.

**A VM:** restore it with the same ID, make sure the original is off, start it, then run `playbooks/firewall.yml` if you use it.

**A host:** reinstall with the same name and address, then restore guests, or run `site.yml` with `-e start_apps=false`, restore data and deploy.

**Tunnel trouble:** public access stops; on the LAN or VPN the services keep working.

Test a restore a few times a year; an untested backup is a guess.
