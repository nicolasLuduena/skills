# Verification

Per-repo verification policy read by `implement`, `implement-spec`, `implement-loop`, `code-review`, and `verify-*` skills. Machine-specific bindings (remote hosts and default agent models) live in gitignored `.agents/verification.local.md`; a worktree lacks it, so read it from the main checkout (the first path in `git worktree list`).

## Protected paths

Only a test-author commit (`test(<id>): freeze acceptance tests` or `test(<id>): amend frozen tests`) may change or delete these paths or this file. Anyone may add files under them. The test-author adds the tests and fixtures it creates or changes to this list.

- `<path-or-glob>` (for example, `tests/fixtures/**`, `tests/vectors/**`)

## Threat model and adversarial checks

Read by the Adversarial subagent in `code-review`.

- `<invariant-1>` (for example, check size and depth limits before decoding or allocating from untrusted bytes)
- `<invariant-2>` (for example, match upstream structs and enums exhaustively instead of dropping fields with `..`)
- `<invariant-3>` (for example, no panics, unwraps, or unchecked indexing on untrusted input)

## Verification suites and execution tiers

The one place suite commands live: `verify-<app>` points here and never copies them. Each suite runs where configured during development: `local` (in this checkout), `ci` (verified via CI on the PR), or `remote` (offloaded via `.agents/verification.local.md`).

| Suite | Command | Tier |
| --- | --- | --- |
| `<fast-suite>` | `<command>` | `local` |
| `<heavy-suite>` | `<command>` | `local` / `ci` / `remote` |

## PR state after review

Read by `implement-loop` once the independent `code-review` loop finishes clean.

- `pr-after-review`: `draft` | `ready` (default: `draft`)
