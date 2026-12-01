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
     `git worktree add -b <branch> ../<repo>.worktrees/<branch> origin/<default>`.
     For an existing PR, fetch its branch, then
     `git worktree add ../<repo>.worktrees/<branch> <pr-branch>`.
   - `cd` into the worktree, install dependencies, and copy the `.env*` files
     from the main checkout.

   Keep the worktree after the task, and put its path in the report.
1. **Finish the change.** Complete the goal from the user's request with the
   smallest change that works. Fix the case that happened, not every case
   that could. Every tool call re-reads the whole thread, so use fewer
   calls. Make independent tool calls in the same response. Batch related reads in one
   command, use `rg -n` and `sed -n` line ranges, and do not `cat` a file over
   300 lines.
2. **Prove it.** Get proof for every change you made. See "Proof".
3. **Get feedback.** Use the `sol-loop` skill when one of these is true:
   - The diff touches security, permissions, auth, data loss, or
     state/concurrency.
   - The diff is larger than 500 changed lines (`git diff --shortstat`).

   Otherwise, run one read-only review pass with a single subagent, fix real
   findings, and continue. The review bots in step 5 (Greptile, Macroscope,
   CodeRabbit, Codex, or similar) are the second pass. Skip the subagent pass
   when the diff is under 50 lines, has no UI, security, or data change, and
   the repo has a review bot.
4. **File the PR** with the `file-pr` skill. Rebase onto the latest default
   branch first. Write the description as described in "PR body".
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

## Coordinating several issues

When the user asks you to coordinate several issues, you are the master
thread. Do not do the issue work yourself. A worker thread owns each issue
from step 0 to step 7 and babysits its own PR.

- Read each issue only enough to find dependencies and stacking. Send each
  worker one brief with the issue, base branch, and constraints.
- Start dependent workers when their parent is ready. Start independent
  workers in parallel.
- Do not read code, edit files, run tests, push, or reply on PRs.
- After you send the briefs, end your turn. A worker report or a
  `watch_pull_request` wake-up resumes you. If this harness has no wake-up for
  worker reports, wait once per worker. Do not poll in a loop.
- Check a worker with its final report and the PR state. Do not re-read the
  diff.
- Do not ask workers for extra independent review. Workers follow step 3.
- Record each result in your checkpoint, then drop the details.

## Proof

Proof is evidence you observed yourself in this session: command output, a
reproduction, a screenshot. Use the most direct proof the change allows:

- Reproduce the original failure, apply the fix, then watch the same
  reproduction pass.
- Run the checks that the repo's CI runs (typecheck, lint, tests).
- Add one focused test that fails without the fix, when the behavior has none
  and the repo has a test setup.
- For UI and runtime behavior, run the app and look at the change. Green mocked
  tests do not prove that the user experience works. For a visual UI bug, take
  a "before" screenshot before you edit code. Attach screenshots to the PR
  when they help and you have a way to upload them.
- For a change to performance, bundle size, or queries, measure before and
  after with the same command. Put the numbers in a table in the PR body.

Keep proof cheap. Proof must still cover the whole diff.

- Run the narrowest test first: the changed file's test, then the affected
  suites. Run the full suite once, after the last code change.
- Run checks with `scripts/proof-run` from this skill's directory (use its
  absolute path). It runs typecheck, lint, and test in one call, prints one
  line per step, and keeps full logs in a temp folder. Name the steps for a
  narrow run: `proof-run test="bunx vitest run path/to.test.ts"`.
- Send other long output to a file. Read its tail or grep it.
- Do not re-run a suite that has not changed since its last result.
- Note a failure that already exists on the base branch once. Then ignore it.
- Take one screenshot set of the final UI state, plus the "before" set for a
  visual bug. Do not re-shoot after each small fix.

When you cannot find a way to prove a change, you do not have full confidence.
Ask the user.

## PR body

Use the `pr` template, with these additions:

- Put `Closes #<issue>` on the first line when the PR fixes an issue, or
  `Refs #<issue>` when it fixes part of one. Without an issue, omit the line.
- Start Evidence with a change table. Write one row per behavior change, not
  per code change. For a non-UI change, put the module or function in the
  first column.

  ```md
  | Page / route        | Before                      | After                     | Why                         |
  | ------------------- | --------------------------- | ------------------------- | --------------------------- |
  | `/settings/billing` | Save button stays disabled. | Save enables after edits. | #123: "can't save new card" |
  ```

- In Why, cite the source with a short quote: the issue, a review comment, or
  the user's request. For a row that only supports another row, write
  `Needed for <row>`. Every Why comes from a real source.
- Put screenshots and benchmark tables below the change table. If you cannot
  upload screenshots, list their paths in the report.

## Merge gate

Full confidence means all of these are true on the latest commit:

- Your proof covers every change in the diff.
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
