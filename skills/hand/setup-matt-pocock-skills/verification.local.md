# Local Verification Config

Gitignored per-machine settings for this repo. Never commit personal hostnames, environment IDs, or local model preferences.

## Default agent models

Written into the trailing `<!-- agent-models: ... -->` marker when skills apply `ready-for-agent`. `review` should differ from `implement`. `test` is optional and defaults to `review`.

- `implement`: `<model>`
- `review`: `<model>`
- `test`: `<optional-model>`

## Remote execution target

Used only for suites marked `remote` in `docs/agents/verification.md`. Delete this section if all suites run locally or in CI.

- `method`: `<t3-linked-environment | ssh | other>`
- `target`: `<linked environment hint or ssh host/command>`
- `notes`: `<any remote working-directory or sync notes>`
