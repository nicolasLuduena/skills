---
name: code-review
description: "Three-axis review since a fixed point (commit, branch, tag, or merge-base): Quality and Standards (does the change hold up, and does it follow this repo's rules?), Spec (does it match the originating issue or spec?) and Adversarial (were tests or protected files weakened, and can the repo's threat model be broken?). Runs all three in parallel subagents and reports them side by side. Use when asked for a Standards/Spec review, or \"review since X\"."
metadata:
  fork:
    change: "Asks only without a remote, so it runs unattended: defaults the fixed point, the spec and the tracker. Standards and Quality merge into one subagent that follows ponytail-review (read by path, since it is user-invoked) and adds the repo's standards, the smell baseline (moved to smell-baseline.md so only that subagent reads it) and the fixed no-ADR-citations rule, since agents keep writing them. Audit is gone: quality-scan runs it. Adds an Adversarial axis whose subagent runs scripts/diff-integrity.sh itself, so the agent under review never handles that evidence, then attacks the repo's threat model. Subagents run on the issue's review model, different from the implementer's. Adds Re-check mode for follow-up rounds in the same review thread: resumes only the axis subagents that had open findings against the new commits and implementer objections."
---

Three-axis review of the diff between `HEAD` and a fixed point:

- **Quality and Standards**: does the change hold up (bugs, safety, load, tests, speed, lean code), and does it follow this repo's rules?
- **Spec**: does the code faithfully implement the originating issue or spec?
- **Adversarial**: were tests or protected files weakened, and can the repo's threat model be broken?

All three run as **parallel subagents** on the `review` model so they don't pollute each other's context, then this skill aggregates their reports.

The issue tracker should have been provided to you. If not, use `gh` on the repo's `origin`.

## Process

### 1. Pin the fixed point and the review model

Use the fixed point the user passed (a commit SHA, branch name, tag, `main`, `HEAD~5`). If none was given, use the PR's base (`origin/<baseRefName>` from `gh pr view`) when this branch has a PR, else `origin/HEAD` (`git remote set-head origin -a` if unset). Ask only when there is no remote either.

Capture the diff command (`git diff <fixed-point>...HEAD`) and commit list (`git log <fixed-point>..HEAD --oneline`). Confirm `git rev-parse <fixed-point>` succeeds and the diff is non-empty before spawning subagents.

Resolve the `review` model in this order: caller argument, `<!-- agent-models: ... -->` marker on the originating issue, `.agents/verification.local.md` (in a worktree, read it from the main checkout: the first path in `git worktree list`), else your own. Launch every subagent on it (via native subagents or `delegate_task` when the model belongs to another provider).

### 2. Identify the spec and standards sources

Look for the originating spec in this order:

1. Issue references in commit messages (`#123`, `Closes #45`, GitLab `!67`), fetched via the tracker doc.
2. A path the user passed as an argument.
3. A spec file under `docs/`, `specs/`, or `.scratch/` matching the branch name or feature.
4. The issue the branch was cut for: `<n>` in an `agent/<repo>-<n>` branch name, or the PR's linked issue.
5. If nothing is found, skip the Spec subagent and note "no spec available".

Search the repo for every file that documents how code should be written. When `CODING_STANDARDS.md` or `CONTRIBUTING.md` exists, it must be on the list.

### 3. Spawn the three subagents in parallel

Launch all three together in the foreground, keeping their handles when the harness supports resuming subagents.

**Quality and Standards subagent prompt** includes:

- The fixed point, diff command, commit list, and the standards files from step 2.
- The absolute paths of `ponytail-review/SKILL.md`, beside this skill's directory, and `smell-baseline.md`, in it. `ponytail-review` is user-invoked, so the subagent reads the file instead of loading it; if it is missing, drop the first sentence of the brief and note that in the final report.
- The brief: "Read `<ponytail-review path>` and follow it on this diff, test files included. Read each changed file in full, not only its hunks. Then add findings from two more sources, naming the source of each: (a) the standards files, citing the file and the rule; (b) the smell baseline in `<smell-baseline path>`, always as judgement calls. Flag every ADR citation the diff adds to a comment (`// Implements ADR-0007`) as a hard violation whose fix is deleting it. Skip anything tooling enforces. Confirm every claim that something is unused with a repo-wide search."

**Spec subagent prompt** includes (skip when no spec exists):

- The diff command, commit list, and the path or fetched contents of the spec.
- The brief: "Report: (a) requirements the spec asked for that are missing or partial; (b) behavior in the diff that was not asked for (scope creep); (c) requirements that look implemented but are wrong. Quote the spec line for each finding. Under 400 words."

**Adversarial subagent prompt** includes:

- The fixed point, diff command, commit list, and the absolute path of `scripts/diff-integrity.sh` in this skill's directory.
- The brief: "Act as a hostile reviewer trying to break this change. First, test integrity. Run `<script path> <fixed-point>` yourself and paste its output at the top of your report. Every protected file it lists as changed outside a test-author commit is a hard violation. If it lists no test-author commit, say whether the change has behavior a frozen test should have pinned. Read each `amend frozen tests` commit: one that weakens a test without citing the spec is a hard violation. Check each skip marker and removed test it lists, then read every test hunk for subtler weakening (loosened error assertions, raised memory or resource limits, dropped boundary cases). Second, the threat model. If `docs/agents/verification.md` has one, try to violate each invariant on the changed code (for example amplification before a limit check, unbounded allocation, a panic path, struct fields dropped via `..`). Every finding needs a concrete trigger or attack case and `file:line`. Under 450 words, not counting the script output."

The Adversarial subagent runs the script itself, so the agent whose change is under review never handles that evidence.

### 4. Aggregate

Present the reports under `## Quality and Standards`, `## Spec`, and `## Adversarial` headings, verbatim or lightly cleaned. Do **not** merge or rerank findings across axes.

End with a one-line summary: total findings per axis, the worst issue within each axis (if any), and the diff-integrity verdict (`clean` or `violations found`).

## Re-check

When called back in the same thread after the implementer pushes fixes (with `<prev-head>..HEAD`, the prior open findings, and the implementer's fixes and objections):

1. Capture the incremental diff (`git diff <prev-head>..HEAD`) and new commits (`git log <prev-head>..HEAD --oneline`).
2. Re-check **only the axes that had open findings**, resuming those same subagents when the harness supports it (else spawning scoped subagents on only those axes with their prior open findings). Also include Adversarial whenever the new commits touched tests or protected paths.
3. Give each active axis the incremental diff, new commits, prior open findings, and the implementer's reply, with this brief: "Check only: (a) for each prior open finding, whether it is now resolved (fixed, or the implementer's objection holds) or still open (and why); (b) any new bug, regression, or violation introduced by `<prev-head>..HEAD`. Leave untouched code alone." When Adversarial runs, it re-runs `<script path> <fixed-point>` first and pastes its output.
4. Aggregate under the same per-axis headings, showing only open findings (or `clean`) and the one-line summary (resolved count, still-open count per axis, and diff-integrity verdict).

## Why separate axes

A change can pass one axis and fail another:

- Code that passes every lint and rule can still miss a spec requirement: **Quality and Standards pass, Spec fail.**
- Code that matches the spec and looks clean can still weaken a test assertion or fail on hostile input: **Quality and Spec pass, Adversarial fail.**

Reporting them separately stops one axis from masking another.
