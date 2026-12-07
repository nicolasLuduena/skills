---
name: implement-loop
description: "Agree with me on which ready tickets to work, then run implement on each in its own thread."
disable-model-invocation: true
---

Work this repo's ready tickets: agree on a **batch** with the user, then run `implement` on each ticket in its own thread and worktree, on the model the ticket names.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`.

## 1. Find the frontier

Read every open ticket labelled `ready-for-agent`. The **frontier** is each one that can start now: it has no open PR and no `agent/<repo>-<n>` branch, and its blockers are all closed, or all closed but one that has an open PR. The second kind is **stacked** on that blocker's branch.

A ticket whose one open blocker is itself on the frontier is **stackable**: it can start once that blocker's PR opens in this run.

Take each frontier ticket's models from its `<!-- agent-models: ... -->` marker. Without a marker, use the defaults in `.agents/verification.local.md` (in a worktree, read it from the main checkout: the first path in `git worktree list`).

Done when every ready ticket is on the frontier, stackable, or carries the reason it is neither.

## 2. Agree on the batch

Show the user:

- one line per frontier or stackable ticket: number, title, its `implement` and `review` models, and the ticket it stacks on, if any;
- your recommended batch and order, with the reason. A ticket that unblocks others goes first. Two tickets that touch the same files go in different waves;
- the other ready tickets, each with the reason it waits.

Ask which tickets to run and how many at once (three unless they say otherwise). The batch is what the user names, in the order they name it.

Done when the user has named the batch.

## 3. Run the batch

Start one thread per ticket, at most the agreed number at once:

- in its own worktree, on branch `agent/<repo>-<n>`, cut from the remote's default branch, or from the blocker's remote branch when stacked;
- on the ticket's `implement` model. If that model is unavailable, leave the ticket out and say so;
- with the prompt `/implement <ticket reference>`, plus `on base <blocker's branch>` when stacked.

A stackable ticket starts after its blocker's thread ends in a draft PR. If that thread ends blocked, leave the ticket out and say so.

In T3 Code, start it with `t3_thread_launch` and wait with `t3_thread_wait`. In a harness that cannot start a thread on a named model in its own worktree, say so and stop.

When a thread finishes, read its result and start the next ticket in the batch.

Done when every ticket in the batch ended in a draft PR or reported itself blocked.

## 4. Report

One line per ticket: its thread, then its draft PR or what blocked it. For a stacked PR, name the PR it sits on and say it needs a rebase when that one changes or merges: nothing restacks it. Then name the tickets that join the frontier once those PRs merge.
