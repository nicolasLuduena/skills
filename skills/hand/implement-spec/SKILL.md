---
name: implement-spec
description: "Implement the result of /to-spec and /to-tickets in code."
disable-model-invocation: true
metadata:
  fork:
    change: "Runs a separate test-author subagent before each implementer to commit frozen acceptance tests and record them as protected paths (a test may fail by not compiling, the test-author may answer nothing to freeze, and a one-round dispute back to it ends in an amend commit noted in the PR body), reads per-ticket agent-models markers and verification configs, copies the gitignored local config into each worktree, and passes the review model to code-review."
---

You have been provided a spec. This spec should have tickets associated with it, describing how to implement the spec.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`.

The goal is the entire spec implemented on a single **integration branch**, with every ticket resolved the way the issue tracker closes work.

The tickets are not a list of steps. They are a **task graph** with blocking relationships between them. This means there is always a **frontier** of tickets which are ready to be grabbed.

Communication to and from subagents should be sparse. Communicate primarily through **context pointers**: to the spec, tickets, research notes, and previous commits. Don't duplicate information already available via pointers.

**Implementer subagents** should be run in the background where possible for maximum concurrency.

## Steps

1. Read the spec, tickets, `docs/agents/verification.md`, and `.agents/verification.local.md` (when present) to understand the task graph, protected paths, and any `<!-- agent-models: implement=<model>, review=<model>, test=<model> -->` markers (`test` is optional and defaults to `review`).

2. (optional) Use an **exploration subagent** to conduct any exploration required by the tickets: relevant codebase files or external documentation. Ensure the exploration subagent can save files; it should save its markdown notes in a directory outside the repo, accessible by all future subagents. This lets **implementer subagents** focus on implementation rather than exploration.

3. Create the integration branch. If the issue tracker closes work through PRs, or the user asks for one, open a draft PR after the first merge in step 5 (a branch with no commits ahead of main can't open one), marked as closing the spec and tickets.

4. For each ready ticket, create its own worktree on its own branch based on the integration branch, copy `.agents/verification.local.md` into it when the main checkout has one (it is gitignored, so the worktree lacks it), and run two subagents in sequence:
   - First, a **test-author subagent** (on the ticket's `test` model, or `review` when omitted) given only the spec, ticket, `GLOSSARY.md`, fixtures, and existing public types. It writes failing contract and adversarial tests for the acceptance criteria, adds each test and fixture file it created or changed to `## Protected paths` in `docs/agents/verification.md` unless a path there already covers it (creating the file with that heading when missing), and commits both as `test(<id>): freeze acceptance tests`. It changes an older protected test only where the ticket changes that behavior. A test may fail by not compiling: it calls new functions and types by the names the ticket gives, and where the ticket gives none the test-author picks them and lists each signature in the commit message. When the ticket changes no behavior a test could pin (a deletion, a refactor, docs), it commits nothing and answers `nothing to freeze` with its reason, which goes in the PR body. Record the freeze commit SHA.
   - Second, an **implementer subagent** (on the ticket's `implement` model) starting on top of that freeze commit. It:
     - confirms its worktree is based on the freeze commit, or on the integration branch when nothing was frozen, before starting, and builds to the names the frozen tests and that commit's message use;
     - never changes or deletes a protected path or `docs/agents/verification.md`, and puts its own tests in new files (if a frozen test conflicts with the spec, it sends the spec citation back to the original test-author subagent, or a fresh one if resuming is unavailable, for at most one round; the test-author rejects the claim or amends the test in a `test(<id>): amend frozen tests` commit whose message cites the spec; unresolved conflicts stop as blocked, and amended tests are noted for the PR body);
     - calls the Skill tool with `tdd` for inner unit tests while turning the frozen tests green, respecting `.opencodereview/rule.json` and `docs/agents/verification.md`;
     - merges the integration branch tip into its own branch before reporting done.

5. Once an **implementer subagent** completes, merge its work to the integration branch with a **merger subagent**, which keeps both sides' entries when `## Protected paths` conflicts.

6. If this changes the **frontier** of available tickets, kick off more ticket worktrees to work on the new tickets. This allows for maximum concurrency.

7. Once all tickets are complete, call the Skill tool with `code-review` on the integration branch, passing the `review` model (different from the implementing model when configured). Fix all issues raised by the code review in a single **implementer subagent**.

8. If a draft PR exists, include any amended frozen tests in its body and mark it ready for review. Otherwise, resolve each ticket the way the issue tracker closes work, and report the integration branch.

9. Clean up all **implementer subagent** worktrees.
