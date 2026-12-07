---
name: setup-matt-pocock-skills
description: "Configure this repo for the engineering skills: set up its issue tracker, triage label vocabulary, domain doc layout, verification config, Open Code Review rules, and local model/execution bindings. Run once before first use of the other engineering skills."
disable-model-invocation: true
metadata:
  fork:
    change: "Adds Section D (Verification, guardrails, and execution tiers): explores existing fixtures, tests, and CI workflows first, then writes committed docs/agents/verification.md and .opencodereview/rule.json plus gitignored .agents/verification.local.md for default agent models and optional remote execution targets."
---

# Setup Matt Pocock's Skills

Scaffold the per-repo configuration that the engineering skills assume:

- **Issue tracker**: where issues live (GitHub by default; local markdown is also supported out of the box)
- **Triage labels**: the strings used for the five canonical triage roles
- **Domain docs**: where `GLOSSARY.md` and ADRs live, and the consumer rules for reading them
- **Verification and guardrails**: protected paths, `.opencodereview/rule.json` rules, threat-model checks, suite execution tiers (`local`, `ci`, `remote`), and gitignored local model/remote bindings

This is a prompt-driven skill, not a deterministic script. Explore, present what you found, confirm with the user, then write.

## Process

### 1. Explore

Look at the current repo to understand its starting state. Read whatever exists; don't assume:

- `git remote -v` and `.git/config`: is this a GitHub repo? Which one?
- `AGENTS.md` and `CLAUDE.md` at the repo root: does either exist? Is there already an `## Agent skills` section in either?
- `GLOSSARY.md` and `GLOSSARY-MAP.md` at the repo root
- `docs/adr/` and any `src/*/docs/adr/` directories
- `docs/agents/`: does this skill's prior output already exist?
- `.opencodereview/rule.json` and `.agents/verification.local.md`: do review rules or local verification settings already exist?
- Test suites, heavy checks, and fixtures: inspect `Cargo.toml`, `package.json`, `Makefile`, `fuzz/`, `tests/fixtures/`, `tests/vectors/`, `testdata/`, `.github/workflows/`, and `.gitlab-ci.yml` to discover existing fixture paths, test commands, feature flags, property tests, fuzz targets, and mutation-testing setups.
- `.scratch/`: a sign that a local-markdown issue tracker convention is already in use
- Is the `triage` skill installed? (a `triage` skill folder alongside this one, or `triage` in your available skills.) This decides whether Section B runs at all.
- Monorepo signals: a `pnpm-workspace.yaml`, a `workspaces` field in `package.json`, or a populated `packages/*` with its own `src/`. These are present only in a genuinely large multi-package repo; their absence means single-context, which is almost every repo.

### 2. Present findings and ask

Summarise what's present and what's missing. Then take the sections in order. One section, one answer, then the next.

Lead each section with the recommended answer so the user can accept it in a word. Give a one-line explainer only when the choice genuinely branches; skip the section entirely when exploration already settled it (Section B when `triage` isn't installed, Section C when there's no monorepo).

**Section A: Issue tracker.**

> Explainer: The "issue tracker" is where issues live for this repo. Skills like `to-tickets`, `triage`, and `to-spec` read from and write to it. They need to know whether to call `gh issue create`, write a markdown file under `.scratch/`, or follow some other workflow you describe. Pick the place you actually track work for this repo.

Default posture: these skills were designed for GitHub. If a `git remote` points at GitHub, propose that. If a `git remote` points at GitLab (`gitlab.com` or a self-hosted host), propose GitLab. Otherwise (or if the user prefers), offer:

- **GitHub**: issues live in the repo's GitHub Issues (uses the `gh` CLI)
- **GitLab**: issues live in the repo's GitLab Issues (uses the [`glab`](https://gitlab.com/gitlab-org/cli) CLI)
- **Local markdown**: issues live as files under `.scratch/<feature>/` in this repo (good for solo projects or repos without a remote)
- **Other** (Jira, Linear, etc.): ask the user to describe the workflow in one paragraph; the skill will record it as freeform prose

Record the choice in `docs/agents/issue-tracker.md`. The GitHub and GitLab templates carry a "PRs as a request surface" flag, defaulted **off**. Leave it off and don't raise it: a user who wants external PRs in the triage queue can flip the flag in the file later.

**Section B: Triage label vocabulary.** Skip this section entirely if the `triage` skill isn't installed (exploration told you), since an uninstalled skill needs no labels.

If it is installed, ask exactly one question:

> Do you want to keep the default triage labels? (recommended: **yes**)

The defaults are the five canonical roles, each label string equal to its name: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. On **yes**, write them as-is. Only if the user says no, usually because their tracker already uses other names (e.g. `bug:triage` for `needs-triage`), collect the overrides so `triage` applies existing labels instead of creating duplicates.

**Section C: Domain docs.** Default to **single-context** (one `GLOSSARY.md` + `docs/adr/` at the repo root). This fits almost every repo; write it without asking.

Offer **multi-context** (a root `GLOSSARY-MAP.md` pointing to per-context `GLOSSARY.md` files) only when exploration found monorepo signals. Then confirm which layout they want.

**Section D: Verification, guardrails, and execution tiers.** Use what exploration found so the user only confirms or overrides:

1. **Protected paths**: put the fixture, vector, and snapshot directories exploration found into the draft without asking. Test-author subagents add the tests and fixtures they create later.
2. **Domain guardrails (`.opencodereview/rule.json` and threat model)**: propose starter path rules and adversarial invariants matched to the repo type (for example, pre-decode size limits, untrusted allocation checks, panic paths, and exhaustive struct matching without `..` for parsers/decoders; auth and tenant scoping for APIs; or a minimal default). Ask to confirm or adjust.
3. **Suite execution tiers**: list the test suites, features, and heavy checks discovered in the repo and CI (unit tests, property tests, fuzzing, mutation testing, feature-matrix builds, e2e). Ask which sets should run **locally**, in **CI**, or on an **external machine (`remote`)** during development.
4. **Local bindings (gitignored `.agents/verification.local.md`)**: ask for the default `implement`, `review` (different from `implement`), and optional `test` models for the `<!-- agent-models: ... -->` issue marker. Only if any suite was set to `remote`, ask how to reach the external machine (for example, a linked T3 environment hint or SSH command). Never commit personal machine details or environment IDs into tracked files.

### 3. Confirm and edit

Show the user a draft of:

- The `## Agent skills` block to add to whichever of `CLAUDE.md` / `AGENTS.md` is being edited (see step 4 for selection rules)
- The contents of `docs/agents/issue-tracker.md`, `docs/agents/domain.md`, `docs/agents/verification.md`, `.opencodereview/rule.json` (when rules were configured), `.agents/verification.local.md` (gitignored), and `docs/agents/triage-labels.md` (the last only when `triage` is installed)

Let them edit before writing.

### 4. Write

**Pick the file to edit:**

- If `CLAUDE.md` exists, edit it.
- Else if `AGENTS.md` exists, edit it.
- If neither exists, ask the user which one to create; don't pick for them.

Never create `AGENTS.md` when `CLAUDE.md` already exists (or vice versa); always edit the one that's already there.

If an `## Agent skills` block already exists in the chosen file, update its contents in-place rather than appending a duplicate. Don't overwrite user edits to the surrounding sections.

The block:

```markdown
## Agent skills

### Issue tracker

[one-line summary of where issues are tracked]. See `docs/agents/issue-tracker.md`.

### Triage labels

[one-line summary of the label vocabulary]. See `docs/agents/triage-labels.md`.

### Domain docs

[one-line summary of layout: "single-context" or "multi-context"]. See `docs/agents/domain.md`.

### Verification

[one-line summary of guardrails and execution tiers]. See `docs/agents/verification.md` (and gitignored `.agents/verification.local.md` for local models and remote targets).
```

Include the `### Triage labels` sub-block, and write `docs/agents/triage-labels.md`, only when `triage` is installed and Section B ran. When it isn't, both are omitted.

When Section B ran on GitHub or GitLab, create each configured label the tracker lacks (`gh label create` / `glab label create`).

Ensure `.agents/verification.local.md` is listed in `.gitignore` before writing it.

Then write the docs files using the seed templates in this skill folder as a starting point:

- [issue-tracker-github.md](./issue-tracker-github.md): GitHub issue tracker
- [issue-tracker-gitlab.md](./issue-tracker-gitlab.md): GitLab issue tracker
- [issue-tracker-local.md](./issue-tracker-local.md): local-markdown issue tracker
- [triage-labels.md](./triage-labels.md): label mapping (only if `triage` is installed)
- [domain.md](./domain.md): domain doc consumer rules + layout
- [verification.md](./verification.md): protected paths, threat model, and verification suite tiers
- [verification.local.md](./verification.local.md): gitignored local agent models and optional remote execution target

Write `.opencodereview/rule.json` when domain guardrails were confirmed in Section D (use `merge_system_rule: true` on entries that extend built-in rules).

For "other" issue trackers, write `docs/agents/issue-tracker.md` from scratch using the user's description.

### 5. Done

Tell the user the setup is complete and which engineering skills will now read from these files. Mention they can edit `docs/agents/*.md` directly later; re-running this skill is only necessary if they want to switch issue trackers or restart from scratch.
