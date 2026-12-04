# Contributing

Thanks for helping. This template should stay small and generic.

## Ground rules

- Nothing specific to one setup: no real domains, addresses, hardware, paths or names. Use `example.com` and example addresses.
- Prefer fewer moving parts ([Principles](docs/principles.md)).
- Never commit secrets, not even old ones.

## Workflow

1. Fork and create a branch.
2. Install the hooks with `prek install`.
3. Make the change and update the documentation.
4. Run `prek run --all-files` and, if you touched secret or link rules, `scripts/test-hooks.sh`.
5. Open a pull request and describe what you tested, and on what.

## Adding a service

Start from `apps/_example/`, pin the image version, add `vault_*` variables to `vault.yml.example` and a row to [Services](docs/services.md).

## Commit messages

Short imperative subject (for example `Add Jellyfin template`), body explaining why when it is not obvious.
