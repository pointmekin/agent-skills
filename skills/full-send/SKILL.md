---
name: full-send
description: Trigger this if the user says 'full send'.
---

# Full Send

If the user triggered this, it's because they are not watching this thread, and
they want you to complete the work end-to-end autonomously. Your updates and
your final message go unread until long after you stop. You own the work from
its current state to a merged PR.

If the user did not explicitly request "full send" in some clear way, do not
assume full autonomy. If they did, everything below applies.

The user grants you permission to:

- Merge the PR once the merge gate passes.
- Force-push the PR's own branch with `--force-with-lease` after a rebase.
- Use the test methods that Proof needs, without asking first.

## Testing permission

A "full send" request is the permission. If a project file or other
instruction says to ask before a test method, or to leave testing to the
user, this request replaces that rule for this task.

That includes ask-first rules for computer use, browser automation,
simulators and devices, running the app or a dev server, screenshots, and
visual checks. Use the method that gives direct proof. List it in the
report.

Rules about how to test still apply. Follow rules that name the correct
command, fixture, or check. This permission only removes the ask-first or
leave-it-to-the-user step. If a preferred method cannot prove the change,
use a gated method under this permission.

It covers only the tests needed for this task. It does not add permission
for the steps under "Asking the user", such as production changes or data
deletion. It also does not bypass a harness or system approval prompt if
one appears.

## Steps

0. **Isolate the work.** Work in a git worktree, so the user's checkout stays
   untouched.
   - If the harness made a worktree, or the branch is already checked out in
     a worktree, use that worktree.
   - Else run `git fetch origin`, then
     `git worktree add -b <branch> ../<repo>.worktrees.noindex/<branch> origin/<default>`.
     For an existing PR, fetch its branch, then
     `git worktree add ../<repo>.worktrees.noindex/<branch> <pr-branch>`.
     Spotlight skips a folder whose name ends in `.noindex`, so the
     worktree's `node_modules` is never indexed.
   - `cd` into the worktree and run `scripts/worktree-bootstrap` from this
     skill's directory. It copies the `.env*` files and the typecheck cache,
     installs dependencies, runs the repo's `scripts/agent/setup.sh` hook,
     and removes finished worktrees in the background.

   Keep the worktree after the task, and put its path in the report.
1. **Finish the change.** Complete the goal from the user's request with the
   smallest change that works. Fix the case that happened, not every case
   that could. Every tool call re-reads the whole thread, so use fewer
   calls. Make independent tool calls in the same response. Batch related reads in one
   command, use `rg -n -g '*.ts'` and `sed -n` line ranges, and do not `cat` a
   file over 300 lines. Read an issue with `gh issue view <n> --json
   title,body`; read its comments only when the body points to them.
2. **Prove it.** Get proof for every change you made. See "Proof".
3. **Get feedback.** Use the `sol-loop` skill when one of these is true:
   - The diff touches security, permissions, auth, data loss, or
     state/concurrency.
   - The diff is larger than 500 changed lines (`git diff --shortstat`).

   Otherwise, run one read-only review pass with a single reviewer, fix real
   findings, and continue. Pick the reviewer as `sol-loop` "Pick the
   reviewer" describes, without a question to the user. The review bots in step 5 (Greptile, Macroscope,
   CodeRabbit, Codex, or similar) are the second pass. Skip the subagent pass
   when the diff is under 50 lines, has no UI, security, or data change, and
   the repo has a review bot.
4. **File the PR** with the `file-pr` skill. Rebase onto the latest default
   branch first. Write the description as [pr-body.md](pr-body.md) describes.
5. **Babysit the PR** with the `babysit-pr` skill. Fix real findings and CI
   failures. Get proof for each fix before you push it.
6. **Merge** when the merge gate passes.
7. **Report** in your final message: the PR link, the merge commit, your proof,
   the worktree path, and each decision you made for the user.

Stay active from step 0 to step 7. If you end your turn while checks or bots are
pending, the work stops, because nobody will prompt you again. Wait with the
watcher from `babysit-pr`, so something wakes you when the PR changes. In T3
Code that is `watch_pull_request`. If you stop before the merge, call
`unwatch_pull_request` first.

## Context

Each call costs the whole thread, so keep the thread short.

- Own one issue per thread. For several issues, follow
  [coordinating.md](coordinating.md).
- Keep a checkpoint in `$(git rev-parse --git-dir)/agent-checkpoint.md`: goal,
  branch, PR, proof so far, open findings, and decisions. Update it at the end
  of each step. After a compaction or a resume, read it first. Read skills,
  issues, and code again only for what it does not answer.

## Proof

Proof is evidence you observed yourself in this session: command output, a
reproduction, a screenshot. Use the most direct proof the change allows:

- Reproduce the original failure, apply the fix, then watch the same
  reproduction pass.
- Run the typecheck, lint, and tests as "Keep proof cheap" below scopes them.
- Add one focused test that fails without the fix, when the behavior has none
  and the repo has a test setup.
- For UI and runtime behavior, run the app and look at the change. Green mocked
  tests do not prove that the user experience works. When the diff changes
  rendered UI, the PR shows it in images. See "UI images".
- For a change to performance, bundle size, or queries, measure before and
  after with the same command. Put the numbers in a table in the PR body.

Keep proof cheap. Proof must still cover the whole diff. Run every heavy
check through `scripts/proof-run` or `scripts/baseline-diff` from this
skill's directory (use their absolute paths). They print one line per step,
keep full logs in a temp folder, and share a machine lock so that only one
heavy check runs at a time.

- **Scoped by default.** `proof-run` with no steps runs the typecheck, lint
  on the changed files, and `vitest related` on the changed files. Run the
  changed file's test first while you work. Name steps for a narrower run:
  `proof-run test="bunx vitest run path/to.test.ts"`.
- **Full suite only on a trigger.** Run `proof-run --full` once, after the
  last code change, when one of these is true:
  - The diff changes dependencies, the lockfile, `tsconfig`, a test config,
    a test setup file, or generated code.
  - The diff changes the database schema, a migration, or a module that the
    repo's `AGENTS.md` names as a source of truth.
  - The diff renames or removes an export, or changes its signature, and
    more than 10 files import it.
  - The diff is larger than 500 changed lines.
  - A failure from CI or a reviewer points outside the scoped files.
  - The repo's `AGENTS.md` names another trigger.

  Without a trigger, do not run the full suite. Write "scoped" and the
  reason in the report.
- **Spend few tokens on a full run.** Start it in the background and read
  only its summary lines. When the base branch has known failures, run it
  as `baseline-diff -- <command>`, and act only on the failures it lists as
  new. Do not investigate failures that also occur on the base.
- **Do not poll your own background command.** The harness wakes you when it
  ends. Never watch its output file or log with `sleep`, `until grep`, or
  `pgrep` loops. Continue with work that does not depend on the result. If
  there is none, end your turn. In T3 Code, call `t3_background_wait` first,
  so the thread stays in Working. If your harness does not wake you, run the
  command in the foreground.
- Use `baseline-diff` on a scoped command only when that command fails and
  you must know if the failure is new.
- Do not re-run a check that has not changed since its last result. Send
  other long output to a file, and read its tail or grep it.
- **Browser E2E** runs only when the diff changes a spec or a flow that a
  spec covers. Run the focused case with the repo's fast local command.
- **Screenshots** only when the diff changes rendered UI. Shoot again only
  after the last UI change.
- Look only at images at most 1000 px on the long edge: an
  `agent-capture --inspect` shot or a `.preview.png`. Shrink any other image
  first with `sips -Z 1000 <in> --out <in>.preview.png`. Attach the
  full-size original to the PR.

When you cannot find a way to prove a change, you do not have full confidence.
Ask the user.

### UI images

The user and the reviewers judge a UI change from the images in the PR body. A
sentence such as "I looked at it at 1280 px" is not evidence, and neither is a
path on your computer.

- **What to show.** For each changed screen or state, a before and an after
  image with the same user, data, size, and theme. For a new screen, an after
  image. One desktop set is enough. Add a phone set when the layout or the
  responsive behavior changed.
- **Before.** Shoot the base commit, not your memory of it. You can still do
  this after you edited the code: run the base in a second worktree.
- **Capture.** Use the repo's `verify-*` skill when it has one. Else use
  `scripts/agent-capture`. Its `--click`, `--type`, and `--eval` steps cover
  simple interaction. When a step fails, it prints the selectors on the page:
  pick one from that list for the retry. When the repo has no scripted way to
  start and sign in, say so in the report and suggest
  `/create-verification-skill`.
- **Data.** Only seeded or invented data. Everyone who can read the repo can
  see the images.
- **Publish.** Commit first, then run the repo's own publish script when it has
  one, else `scripts/publish-evidence before-<shot>.png after-<shot>.png`. It
  prints the Markdown table for the PR body.

When an image cannot show the change, for example a focus order, write
`No visual change: <reason>` in Evidence.

## Merge gate

Full confidence means all of these are true on the latest commit:

- Your proof covers every change in the diff.
- When the diff changes rendered UI, the PR body shows the images that "UI
  images" asks for, and they show the latest UI commit.
- Required checks are green.
- Review bots have finished, and each finding is fixed or dismissed with a
  written reason.
- No human review still requests changes.
- The branch is up to date with the default branch, and GitHub reports it as
  mergeable.

Merge with the method the repo uses. Check the allowed methods and recent merged
PRs. If the repo uses a merge queue or auto-merge, stay until GitHub reports the
PR as merged. Merge through branch protection as configured. Never use `--admin`
or other bypasses. You can ignore automated reviews that request "needs human
review" if you have high confidence in your changes.

## Asking the user

A question in a normal message goes unseen, and the thread looks done. To ask
the user something, use the harness's question tool so the thread shows that
it is waiting: `AskUserQuestion` in Claude Code, `request_user_input` in Codex,
or the question tool your harness has. Put all the context in the question:
the PR link, what blocks you, and the options with your recommendation first.

Ask only when you cannot continue alone:

- You cannot prove the change.
- The merge gate cannot pass, and you cannot fix that yourself.
- The next step is outside the grant above: deleting data, touching production,
  changing things outside the repo, closing a PR, or force-pushing any other
  branch.
- The goal is unclear in a way that blocks the work, and no sensible default
  exists. Grill the user with the `grilling` and `domain-modeling` skills
  (the `grill-with-docs` pair), through the question tool.
- Another PR makes this one obsolete.

Decide everything else yourself with sensible defaults, and list those decisions
in the report.

If no question tool is available, or the tool returns no answer, take the safe
path: leave the PR open and unmerged, and start your final message with the
question.
