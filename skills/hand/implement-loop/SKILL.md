---
name: implement-loop
description: "Agree with me on which ready tickets to work, then run implement and an independent code-review loop on each."
disable-model-invocation: true
---

Work this repo's ready tickets: agree on a **batch** with the user, then run `implement` and an independent `code-review` loop on each ticket in its own worktree, on the models the ticket names.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`. Read `docs/agents/verification.md` (when present) for `pr-after-review` (`draft` or `ready`, defaulting to `draft`).

## 1. Find the frontier

Read every open ticket labelled `ready-for-agent`. The **frontier** is each one that can start now: it has no open PR and no `agent/<repo>-<n>` branch, and its blockers are all closed, or all closed but one that has an open PR. The second kind is **stacked** on that blocker's branch (note whether that blocker PR is still a draft so the user can decide whether to stack on it).

A ticket whose one open blocker is itself on the frontier is **stackable**: it can start once that blocker's review loop finishes clean in this run.

Take each frontier ticket's models from its `<!-- agent-models: ... -->` marker. Without a marker, use the defaults in `.agents/verification.local.md` (in a worktree, read it from the main checkout: the first path in `git worktree list`).

Done when every ready ticket is on the frontier, stackable, or carries the reason it is neither.

## 2. Agree on the batch

Show the user:

- one line per frontier or stackable ticket: number, title, its `implement` and `review` models, and the ticket it stacks on (noting if its open PR is still a draft), if any;
- your recommended batch and order, with the reason. A ticket that unblocks others goes first. Two tickets that touch the same files go in different waves;
- the other ready tickets, each with the reason it waits.

Ask which tickets to run and how many at once (three unless they say otherwise). The batch is what the user names, in the order they name it.

Done when the user has named the batch.

## 3. Run the batch

Start one implementer thread per ticket, at most the agreed number at once:

- in its own worktree, on branch `agent/<repo>-<n>`, cut from the remote's default branch, or from the blocker's remote branch when stacked;
- on the ticket's `implement` model. If that model is unavailable, leave the ticket out and say so;
- with the prompt `/implement <ticket reference>`, plus `on base <blocker's branch>` when stacked.

Once an implementer thread ends in a draft PR, run an independent **review loop** on that worktree (up to 5 rounds):

1. Start one review thread on the ticket's `review` model (separate from the implementer thread, bound to the ticket's worktree via `existing_worktree` in T3 Code) with `/code-review` against `origin/<base>` (the default branch, or the blocker's branch when stacked) and the ticket reference. Record the reviewed head SHA.
2. When `code-review` reports open findings (or diff-integrity violations), send those findings back to the **implementer thread** (`t3_thread_send`). The implementer decides what to fix and what to push back on (with reasons), commits fixes, re-runs Verify if code changed, pushes, and replies with each fix, objection, and `<prev-head>..HEAD`.
3. Send the implementer's reply and `<prev-head>..HEAD` back to **that same review thread** (`t3_thread_send`) for a `Re-check` of only the flagged axes and the new commits.
4. Repeat steps 2 and 3 until `code-review` reports clean (no open findings and diff-integrity clean) or 5 review rounds are complete.

When a ticket's review loop finishes clean:

- If `docs/agents/verification.md` sets `pr-after-review: ready`, mark the PR ready for review (`gh pr ready <pr>` or `glab mr update <mr> --ready`). Otherwise leave it as a draft.
- Any `stackable` ticket waiting on this blocker can now start on its branch. If the blocker ended blocked or still has unresolved findings after 5 rounds, leave the stackable ticket out and say so.

In T3 Code, launch threads with `t3_thread_launch`, follow up with `t3_thread_send`, and wait with `t3_thread_wait`. In a harness that cannot start threads on named models in their own worktree, say so and stop.

When a ticket finishes (clean, unresolved after 5 rounds, or blocked), start the next ticket in the batch.

Done when every ticket in the batch ended in a reviewed PR (clean or unresolved after 5 rounds) or reported itself blocked.

## 4. Report

One line per ticket: its implement thread, its review thread, its PR (draft or ready), and review outcome (clean in N rounds, unresolved findings after 5 rounds with the remaining disagreements, or what blocked it). For a stacked PR, name the PR it sits on and say it needs a rebase when that one changes or merges: nothing restacks it. Then name the tickets that join the frontier once those PRs merge.
