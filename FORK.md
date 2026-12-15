# This fork

A frozen fork of [mattpocock/skills](https://github.com/mattpocock/skills),
owned and edited here. Upstream is read, never merged.

## Why frozen

Skills are prose. Merging prose is conflict after conflict, and upstream
renames things between versions. Once `implement` and `pr` carry our own
phases, every upstream merge would be resolved by hand anyway. So this repo
owns its skills, and upstream is a source of ideas.

- Frozen at upstream commit `49dd158` (2026-10-09), tag `frozen-2026-10-11`.
- Remote `upstream` points at Matt's repo for diffing only.

## Keeping up with upstream

Every two weeks a Research issue runs this and reports what changed and
which parts are worth porting by hand:

```sh
git fetch upstream
git diff frozen-2026-10-11..upstream/main -- skills/
```

After porting, move the `frozen-*` tag to the upstream commit reviewed.

## What was dropped

Everything of Matt's outside the skills kept here (docs pages, changesets,
plugin manifests, the release workflow, `misc/`, `in-progress/`, `ask-matt`)
is gone: this fork installs by symlink and publishes nothing, so a skill edit
is a skill edit. `README.md` has the layout.

An edited upstream skill records what changed and why under `metadata.fork`
in its frontmatter, so a diff against upstream stays readable.

## Edited upstream skills

| Skill | Change |
| --- | --- |
| `loop/implement` | Runs a separate test-author subagent first to commit frozen acceptance tests and record them as protected paths (one-round disputes back to that subagent, ending in an amend commit; a test may fail by not compiling, and the test-author may answer nothing to freeze). Reads issue `agent-models` markers plus `docs/agents/verification.md` and `.agents/verification.local.md`, and runs Build (and any later review fixes) in a subagent when the marker names another `implement` model. Runs the repo's verification skill and each configured suite once (`local`, `ci`, or `remote`), and ends at a draft PR written with `pr` without internal `code-review`. |
| `loop/pr` | A mandatory Evidence section in the PR body: the verification skill's output quoted, its images embedded, plus heavy-check status and frozen-test status (amended tests or `nothing to freeze`). |
| `loop/code-review` | Runs unattended: defaults the fixed point, spec and tracker instead of asking. Three parallel axes on the issue's `review` model. Quality and Standards is one subagent that follows `ponytail-review` and adds repo standards, the smell baseline (now in `smell-baseline.md`) and the fixed no-ADR-citations rule. Spec is unchanged. Adversarial runs `scripts/diff-integrity.sh` itself (protected paths and frozen tests changed outside a test-author commit, skip markers, removed tests), then attacks the repo's threat model. Adds Re-check mode for follow-up rounds in the same review thread, resuming only the axis subagents that had open findings against the new commits and implementer objections. Drops Audit, which lives in `quality-scan`. |
| `loop/tdd` | Distinguishes outer frozen acceptance tests (committed before implementation and immutable to the implementer) from the inner vertical TDD loop. |
| `hand/to-spec` | The spec gets no triage label, so no agent takes it whole; only the tickets `to-tickets` cuts get `ready-for-agent`. Each implementation decision names the user stories that need it, so `to-tickets` can place it by first use. |
| `hand/grilling` | An out-of-scope question before the frontier closes. Implementation rounds: for a code plan, once the product tree is settled, offers a second layer of questions (modules and dependencies, interfaces, seams, data, state, failure, tests) in `codebase-design`'s words. |
| `hand/to-tickets` | The quiz shows each ticket's acceptance criteria and asks the user to confirm them. The slicing rules live in `vertical-slicing`; a wide refactor's expand ships with its first migrate batch. Appends the `agent-models` marker when applying `ready-for-agent` and local defaults exist. |
| `hand/implement-spec` | Runs a test-author subagent before each ticket's implementer to commit frozen acceptance tests and record them as protected paths (one-round disputes), reads per-ticket `agent-models` markers and verification config, copies the gitignored local config into each worktree, and passes the `review` model to `code-review`. |
| `hand/triage` | Appends the `agent-models` marker to the issue description when applying `ready-for-agent` and defaults are configured in `.agents/verification.local.md`. |
| `hand/setup-matt-pocock-skills` | Adds Section D for verification: protected paths written from exploration without asking, threat-model guardrails, discovered suites (`local`, `ci`, `remote`), `pr-after-review` (`draft` or `ready`), and gitignored `.agents/verification.local.md` for default models and remote targets. |
| `hand/teach` | Uses `academic-paper-style` for lessons and reference pages instead of generic Tufte guidance. |

## Our skills (`skills/loop/`)

| Skill | Job |
| --- | --- |
| [`quality-scan`](skills/loop/quality-scan/SKILL.md) | Weekly per repo. Runs ponytail's audit and Matt's deepening scan and files issues, at most five of its own open at once: three pre-approved as `ready-for-agent` + `gardening` (with the `agent-models` marker when configured), two of the rest as `needs-triage`. |

Planned, not yet written: the merge-conflict flow.

## Our skills (`skills/hand/`)

| Skill | Job |
| --- | --- |
| [`implement-loop`](skills/hand/implement-loop/SKILL.md) | Agrees a batch of `ready-for-agent` tickets with me, runs `implement` on each in its own thread and worktree, then runs an independent `code-review` loop (up to 5 rounds, reusing the same review thread for incremental re-checks on flagged axes). Marks clean PRs ready when `docs/agents/verification.md` sets `pr-after-review: ready`, and starts stackable tickets only after their blocker's review finishes clean. |
| [`manual-pr-review`](skills/hand/manual-pr-review/SKILL.md) | The human reviewer's. Reads the PR and its sources, gives an ELI5 and a before/after walkthrough, a leaf-to-complex reading order with per-stop questions, findings that are reproduced and cited, and the in/out boundary. Understands and judges a change; a compliance verdict is `loop/code-review`'s job. |
| [`vertical-slicing`](skills/hand/vertical-slicing/SKILL.md) | Shared reference for `to-spec` and `to-tickets`. Each ticket is a vertical slice, and every definition (function, constant, class, type, column, endpoint) lands in the ticket that first uses it, because a human reviews each PR alone. Names the one allowed horizontal cut and how to mark it. |
| [`academic-paper-style`](skills/hand/academic-paper-style/SKILL.md) | Default visual style for HTML visual artifacts, explainers, tutorials, guides, and reports. Flowing two-column offprint in EB Garamond, one red accent, booktabs, and `.wide` full-width blocks. Inspired by @jasperbellx's guide "How to Use Statistics to Win on Prediction Markets"; the template uses placeholder words. |

## Ponytail's review and audit

`skills/loop/ponytail-review` and `skills/loop/ponytail-audit` come from
[ponytail](https://github.com/DietrichGebert/ponytail) by Dietrich Gebert, MIT,
copied at `96608e0` (v5.3.3) on 2026-11-06 with the license beside them. Only
these two: the plugin's hooks, band and always-on `ponytail` skill stay out, so
nothing here changes a prompt until one is called.

Both are user-invoked. `code-review` and `quality-scan` run them by reading the
`SKILL.md`, because the Skill tool refuses a user-invoked skill.

## shadcn's improve

`skills/hand/improve` comes from [shadcn/improve](https://github.com/shadcn/improve)
by shadcn, MIT, copied at `cac56e1` on 2026-11-09 with the license beside it.
Changes: it is user-invoked, and its em-dashes are rewritten as commas, colons,
semicolons or parentheses. The wording is otherwise upstream's.

## blader's humanizer

`skills/hand/humanizer` comes from [blader/humanizer](https://github.com/blader/humanizer)
by Siqi Chen (blader), MIT, copied at `a32f244` (v4.0.0) on 2026-11-24 with the
license beside it. Changes: it is user-invoked, and section 8 names the dash
characters by code point and shows double hyphens in its example, so the file
holds no em-dash. The wording is otherwise upstream's.

## Jane Street's socratic-tutor

`skills/hand/socratic-tutor` comes from [janestreet/agent_skills](https://github.com/janestreet/agent_skills)
by Jane Street, MIT, copied at `45a7e47` on 2026-12-07 with the license beside
it. Changes: it is user-invoked, and its em-dashes are rewritten as commas or
colons. The wording is otherwise upstream's. `hand/teach` keeps lessons in a
workspace across sessions; this one quizzes in the chat.

## Verification: Lauren Tan's, with credit

`skills/verify/` holds two skills from [pstack](https://github.com/cursor/plugins/tree/main/pstack)
by Lauren Tan ([poteto](https://github.com/poteto)), MIT, copied at
`cursor/plugins@9d76bca` on 2026-10-11 with her license beside them. Her
"trust first, then parallel" and verification-as-evidence are the ideas this
whole fork is built around. Read them in her words: the
[generator](https://github.com/cursor/plugins/blob/main/pstack/skills/create-verification-skill/SKILL.md)
and the [upkeep pass](https://github.com/cursor/plugins/blob/main/pstack/skills/maintain-verification-skill/SKILL.md).

| Skill | Hers, repointed |
| --- | --- |
| `verify/create-verification-skill` | Generates a repo's `verify-<app>` skill and feature map. Output lands in `.agents/skills/` so every Harness finds it; Evidence goes to `.evidence/<issue>/`, kept out of git and shown in the PR body. Supports library repos directly and points at the suite table in `docs/agents/verification.md` instead of copying its commands. |
| `verify/maintain-verification-skill` | Keeps the feature map honest. Looks under `.agents/skills/verify-*/` and replaces suite commands copied from `docs/agents/verification.md` with a pointer. |

Pilot repo: `txpipe-shop/audit-notes`.
