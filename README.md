# skills

The skills my agents and I run on. A frozen fork of
[mattpocock/skills](https://github.com/mattpocock/skills) plus two of
[pstack](https://github.com/cursor/plugins/tree/main/pstack)'s, two of
[ponytail](https://github.com/DietrichGebert/ponytail)'s, [improve](https://github.com/shadcn/improve) from shadcn,
[humanizer](https://github.com/blader/humanizer) from blader,
[socratic-tutor](https://github.com/janestreet/agent_skills) from Jane Street and eight of our own; `FORK.md` says what was taken from where and what was changed.

## Layout

- `skills/loop/`: the skills an agent runs on its own. `implement`, `code-review`,
  `research` and `quality-scan` are the entry points (`implement-loop` runs
  `implement` then `code-review`); `pr`, `tdd`, `codebase-design`,
  `ponytail-review` and `ponytail-audit` are reached from them.
- `skills/verify/`: `create-verification-skill` and
  `maintain-verification-skill`, which make and keep a Repo's `verify-<app>`
  skill, the thing `implement` drives. Its Evidence ends up in the PR body.
- `skills/hand/`: skills I invoke myself. `setup-matt-pocock-skills` is the
  one-time setup a Repo needs before `loop/` and `hand/` can read its tracker
  and verification config. `academic-paper-style` is the default visual style
  for HTML visual artifacts, explainers, tutorials, guides, and reports: a
  flowing two-column journal offprint. The manner was inspired by
  [@jasperbellx](https://x.com/jasperbellx)'s guide "How to Use Statistics to
  Win on Prediction Markets"; the template uses placeholder words, not that guide.

Every skill is one folder with a `SKILL.md`, and an `agents/openai.yaml` for
codex's invocation policy.

## How a ticket moves

![State machine of a ticket, from triage to a draft PR](docs/ticket-states.png)

Blue is a triage label, green a phase of `implement`, orange the independent
`code-review` thread, yellow waits on me, red stops. `/implement-loop` agrees a
batch of `ready-for-agent` tickets with me, runs `implement` on each, then runs
an independent `code-review` loop (up to 5 rounds) before marking the PR ready
(when `pr-after-review: ready`) and starting any ticket stacked on it.

The agent running `implement` coordinates Freeze tests and Build (on the models
the ticket's `agent-models` marker names), while `code-review` runs its three
axes in an independent thread on the `review` model:

![The subagents implement launches, and what each one does](docs/subagents.png)

Each diagram's source is the `.excalidraw` file beside it in `docs/`: open it
at [excalidraw.com](https://excalidraw.com) and export the PNG over the old one.

## Install

`scripts/link-skills.sh` symlinks every skill into `~/.claude/skills`,
`~/.agents/skills` and `~/.gemini/config/skills`, so a `git pull` keeps them
current. Re-run it after adding, removing or renaming a skill; it also drops
the links to skills that moved or went. Leave the `mattpocock-skills` plugin
uninstalled: every skill would show twice.

## Machine setup

`machine/opencode/commands/` holds OpenCode slash commands for the skills
OpenCode has no command for; `scripts/link-machine.sh` links them into place.
