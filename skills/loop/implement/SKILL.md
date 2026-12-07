---
name: implement
description: "Implement a piece of work based on a spec or set of tickets."
disable-model-invocation: true
metadata:
  fork:
    change: "Adds Freeze tests: an isolated test-author subagent commits failing contract and adversarial tests before implementation and records them as protected paths, so later tickets cannot weaken them either; one-round disputes end in an amend commit. A frozen test may fail by not compiling, with names from the ticket or the freeze commit message, and the test-author may answer nothing to freeze. Reads per-issue agent-models markers plus docs/agents/verification.md and .agents/verification.local.md (from the main checkout, since a worktree lacks the gitignored file), and runs Build in a subagent when the marker names another implement model. Adds the Verify step: the change ships with Evidence from the repo's verification skill and configured heavy checks, not only green tests. Ends at a draft PR whose body the pr skill writes, after acting on code-review's findings (on the review model), not at a commit: an Implementer told only to commit stopped with no PR (#14). Re-drives Verify after code-review fixes, so Evidence matches the pushed head (#20). Evidence lives in the PR body: text quoted, images pushed to an orphan branch and embedded. A feature file's end state restates the ticket's acceptance criteria."
---

Implement the work described by the user in the spec or tickets.

If the user passes a ticket reference, fetch it from the issue tracker and state its title before starting. If the reference is ambiguous, ask.

Read `docs/agents/verification.md` and `.agents/verification.local.md` if either exists. The second is gitignored, so in a worktree read it from the main checkout: the first path in `git worktree list`. Check the ticket for an `<!-- agent-models: implement=<model>, review=<model>, test=<model> -->` marker (`test` is optional and defaults to `review`). Where the marker omits a field, fall back to `.agents/verification.local.md`.

If `implement` names a model other than the one you run on, do Build, and every fix after code-review, in a subagent on that model, handing it the Build section and the rules below. The rest stays with you.

## Freeze tests

Before writing product code, launch an isolated test-author subagent on the `test` model (or `review` when `test` is omitted). Give it only the spec or ticket acceptance criteria, `GLOSSARY.md`, existing fixtures or vectors, and existing public types or signatures.

1. The test-author writes failing contract and adversarial tests for the acceptance criteria. It adds each test and fixture file it created or changed to `## Protected paths` in `docs/agents/verification.md`, unless a path there already covers it (creating the file with that heading when missing), and commits both as `test(<id>): freeze acceptance tests`. It changes an older protected test only where the ticket changes that behavior.
   - A test may fail by not compiling. It calls new functions and types by the names the ticket gives; where the ticket gives none, the test-author picks them and lists each signature in the commit message. Build to those names.
   - When the ticket changes no behavior a test could pin (a deletion, a refactor, docs), the test-author commits nothing and answers `nothing to freeze` with its reason. Go on to Build and note the reason for the PR body.
2. While implementing, never change or delete a protected path or `docs/agents/verification.md`. Adding files is fine, so your own tests go in new files.
3. If a frozen test conflicts with the spec, do not edit it. Send the spec citation and conflict back to the original test-author subagent (or start a fresh one if your tool cannot resume it). It either rejects the claim or amends the test in a `test(<id>): amend frozen tests` commit whose message cites the spec. Cap disputes at one round; if still unresolved, stop and report the ticket blocked. Note any amended frozen test for the PR body.

## Build

Call the Skill tool with "tdd" for inner unit and behavior tests while building code to turn the frozen tests green. Respect any domain guardrails in `.opencodereview/rule.json` and `docs/agents/verification.md`.

Run typechecking regularly, single test files regularly, and the full test suite once at the end.

## Verify

Tests prove the code; Evidence proves the app. Look for the repo's verification skill at `.agents/skills/verify-*/` and read its `SKILL.md` and `features/README.md`.

With one present, drive the change the way a user would:

1. Set `VERIFY_RUN_ID` to the ticket's identifier (its number, or `local` without one) and follow the skill's Launch and Doctor sections (or Build and Doctor for library repos).
2. Pick the feature files the change touches. When it touches none, pick the one closest to it. Drive each, capturing Evidence where the skill says, under `.evidence/<VERIFY_RUN_ID>/`.
3. Run each suite in `docs/agents/verification.md`'s table once, where its tier says: `local` in this checkout, `remote` via `.agents/verification.local.md`, or `ci` deferred to CI and noted in Evidence.
4. When the change adds or alters a user-facing feature, update its feature file, or add one in the map's shape, in this same change. Its observable end state is the ticket's acceptance criteria, restated as what a user sees.
5. Run the skill's Cleanup (when present).

Done when every driven feature's observed end state matches its feature file, configured local or remote heavy checks pass, and the Evidence files exist at their named location after Cleanup. A mismatch is a bug in the change or drift in the map: fix the one it is, and drive again.

Without a verification skill, run any local or remote heavy checks from `docs/agents/verification.md`, note "No verification skill in this repo" for the PR body, and let the test run stand as Evidence.

## Finish

1. Commit your work.
2. Call the Skill tool with "code-review" since `origin/<base>` (the branch the user named, else the default), passing the ticket or spec and the `review` model (different from the implementing model when configured).
3. Fix its findings and commit, or say in the PR body why not. If a fix touched code, run Verify again, from Launch to Cleanup, for the feature files or suites it affects, and commit what that run changes.
4. Push. When the Evidence holds images, publish them on a branch that shares no history with the code, and note the commit for the body's links:

   ```sh
   export GIT_INDEX_FILE="$(mktemp -u)"
   git add -f .evidence/<VERIFY_RUN_ID>/
   commit=$(git commit-tree "$(git write-tree)" -m "Evidence for <VERIFY_RUN_ID>")
   unset GIT_INDEX_FILE
   git push -f origin "$commit:refs/heads/evidence/<VERIFY_RUN_ID>"
   ```

5. Write the body with the Skill tool and "pr", including the diff-integrity result, heavy-check status, and any amended frozen tests or `nothing to freeze` reason, and open the PR as a draft against the base.

Done when the draft PR exists, its body has the Evidence section, every image it embeds renders, and that Evidence was captured at the pushed head.
