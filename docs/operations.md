# Operations

All commands run inside `ansible/`.

## Change something

```mermaid
flowchart LR
  A[edit] --> B[test] --> C[commit] --> D["preview --check --diff"] --> E[deploy] --> F[verify]
```

The preview is not complete for every module. A commit runs the [checks](#commit-checks).

If a `test` host is off, run `site.yml` with `--limit '!test'`. If Semaphore manages the host it runs on, deploy that host from the workstation.

## Add an app

1. Create `apps/<name>/compose.yaml` and `apps/<name>/env.j2` (may be empty). Pin the image version.
2. Data goes to `/srv/appdata/<name>`. For a non-root container add `app.yml`:
   ```yaml
   data_dirs:
     - { path: data, uid: 1000 }
   ```
3. Files in `templates/*.j2` are rendered into `./config/` next to the compose file.
4. Add secrets as `vault_*` to the vault **and** to `vault.yml.example`.
5. Add the routing labels and join the `proxy` network:
   ```yaml
   services:
     myapp:
       image: example/myapp:1.0.0
       restart: unless-stopped
       networks: [proxy, default]
       labels:
         - traefik.enable=true
         - traefik.http.routers.myapp.rule=Host(`myapp.${DOMAIN}`)
         - traefik.http.services.myapp.loadbalancer.server.port=8080
   networks:
     proxy:
       external: true
   ```
   With `${DOMAIN}`, put `DOMAIN='{{ domain }}'` into `env.j2`.
6. Add the name to `inventory/host_vars/<host>.yml`, add a row to [Services](services.md) and deploy.

`apps/_example/` is a skeleton to copy.

| Host                       | Extra requirement                                                   |
| -------------------------- | ------------------------------------------------------------------- |
| edge                       | none                                                                |
| docker                     | `traefik-kop` enabled and a free published port (`ports:`)          |
| isolated, dns or no Docker | add it to `external_routes` of the edge host and redeploy that host |

## Make an app public

Add this label, redeploy, and add the Cloudflare DNS record:

```yaml
- traefik.http.routers.myapp.entrypoints=websecure,public
```

Check that it has its own strong login first.

## Test an app

Add a host to the `test` group, give its `host_vars` an `apps:` list (with `traefik`) and `domain: test.your-domain`, and point that wildcard at it. Set it up once with `site.yml --limit test01`, then:

```bash
ansible-playbook playbooks/deploy.yml -e target=test01 --ask-vault-pass
```

Never put `cloudflared` on a test host. It uses the production vault unless its `host_vars` override secrets.

## Move or remove an app

Removing it from the list does **not** stop it. On the old host:

```bash
cd /srv/apps/<name> && sudo docker compose down
```

To move: stop it, copy `/srv/appdata/<name>` to the new host, change both `host_vars` lists, adjust published ports, deploy.

## Updates

| What                                                              | How                                                                                                                             |
| ----------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| Container images                                                  | Renovate opens pull requests; patch updates automerge; databases, Vaultwarden and Authentik are manual. Merging does not deploy |
| Debian hosts                                                      | automatic security updates; full upgrade with `update.yml`                                                                      |
| Hypervisor, NAS, Home Assistant, anything outside this repository | in their own UIs                                                                                                                |

Install the [Renovate app](https://github.com/apps/renovate) for your repository. The GitHub workflow `check` runs the commit checks on every pull request; automerge waits for it. Back up before database or major updates.

Renovate covers images in `apps/*/compose.yaml` (floating tags by pinning their digest), the hooks and the workflow. It does **not** cover anything installed outside this repository.

## Secrets

```bash
ansible-vault edit inventory/group_vars/all/vault.yml
```

Deploy afterwards. Database passwords are set only when the database is first created; changing them later also needs a change inside the database.

## Single sign-on (Authentik)

1. Add `authentik` to the edge host, deploy.
2. **Immediately** open `https://auth.your-domain/if/flow/initial-setup/`; it is public.
3. Enforce 2FA, create groups, connect apps one by one (OIDC preferred).
4. Forward auth: label `traefik.http.routers.<name>.middlewares=authentik@docker`, plus a proxy provider assigned to the embedded outpost in Authentik. The `/outpost.goauthentik.io/` route already exists.

Keep a local admin account in admin tools in case Authentik is down.

## Commit checks

[prek](https://prek.j178.dev) runs the hooks in `.pre-commit-config.yaml`. Enable once per clone with `prek install`. Hooks run when matching files are staged.

| Hook                                                                                                             | Blocks on                                                                                       |
| ---------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| `trailing-whitespace`, `end-of-file-fixer`, `mixed-line-ending`                                                  | untidy files; **fixed automatically**                                                           |
| `yamlfmt` (settings: `.yamlfmt`), `shfmt`                                                                        | unformatted YAML and shell; **fixed automatically** (the encrypted vault is excluded)           |
| `mdformat`                                                                                                       | untidy Markdown (tables, spacing, lists); **fixed automatically**                               |
| `shellcheck`                                                                                                     | shell script mistakes                                                                           |
| `ansible-lint` (settings: `.ansible-lint`)                                                                       | Ansible bad practices                                                                           |
| `actionlint`                                                                                                     | mistakes in the GitHub workflow                                                                 |
| `markdown-links`                                                                                                 | relative links or headings that do not exist                                                    |
| `check-json`, `check-toml`, `check-merge-conflict`, `check-added-large-files`, `check-executables-have-shebangs` | broken files, leftover conflict markers, large files                                            |
| `check-yaml`, `compose`, `repo-consistency`                                                                      | invalid files, variables missing in `env.j2` or the vault example, listed apps without a folder |
| `ansible`                                                                                                        | syntax errors, undefined variables in templates (dummy secrets, no vault password needed)       |
| `ansible` (`scripts/test-firewall.yml`)                                                                          | the VM firewall template loses its isolation rules                                              |
| `gitleaks`, `detect-private-key`                                                                                 | keys, tokens, password hashes, literal passwords (own rules in `.gitleaks.toml`)                |
| `forbidden-files`, `vault-encrypted`, `vault-example-empty`                                                      | `.env`, key and state files, plain-text `vault.yml`, filled-in example values                   |
| `db-dumps-test` (`scripts/test-db-dumps.sh`)                                                                     | the dump script loses retention or failure handling                                             |

When a hook fixed files, the commit stops: review the change, `git add` it and commit again.

Run everything by hand (tracked and staged files only, so `git add` new files first):

```bash
prek run --all-files
```

Test the secret and link hooks after changing them:

```bash
scripts/test-hooks.sh
```

Mark a gitleaks false positive with `gitleaks:allow` on that line. No scanner catches every secret. If one was committed anyway, **rotate it**; removing it from history is not enough.
