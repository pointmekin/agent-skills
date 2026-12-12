---
name: sol-loop
description: Use when the user says "sol loop".
---

# sol-loop

This is a workflow for making your code changes more correct before (or
sometimes after) filing a pull request. tl;dr - use a separate Claude reviewer
with fresh context, on another subscription when one is available, to review
your code in a loop, so the author never grades its own work.

The reviewer model is the model named by a `sol-loop reviewer: <model>` line
in the user's `AGENTS.md` or `CLAUDE.md`. Without that line, the reviewer
model is Claude Opus 5.5 at medium effort, with Claude Sonnet 5.5 as the
fallback. In this skill, "Sol" means the reviewer. Pick it automatically as
"Pick the reviewer" describes. Never ask the user to approve the reviewer or
a fallback.

Make the most minimal possible changes to appease the Sol reviewers. Be careful
of scope creep and don't be scared to push back.

## Budget

- Default: 2 rounds total. Round 1 is full. Later rounds check only
  changed code and open findings.
- Extend to 3 only for security, permissions, auth, data loss, or
  state/concurrency, while a blocker or should stays open with evidence.
  More rounds only when the user asks.
- Stop early if a round returns only nits. Declined nits and comment,
  doc, or format-only fixes need no new round.
- One reviewer only. Sol must not start subagents or reviewers.
- Keep a ledger: id, severity, outcome, usage if returned. Never guess it.

## 1. Scope

Run `git status --short`. Do not stash, discard, or include unrelated
changes. Limit review to the change paths if they separate cleanly.
Otherwise stop and ask.

Find the base after `git fetch origin`:

- PR: `gh pr view <n> --json baseRefName,headRefOid`. Check out the branch
  only if clean. Confirm `HEAD` is the PR head, or ahead only by this
  change. Base: `git merge-base HEAD origin/<baseRefName>`.
- Local: `git merge-base HEAD origin/<default-branch>`. No remote: a base
  the user names, or `HEAD` for uncommitted changes only.

The change is base to working tree in those paths, with untracked files.
Use one diff command all rounds. State intent and out-of-scope in 1-2
sentences. Run covering checks. Do not send code this change breaks. Note
missing or pre-failing checks in the brief.

## 2. Start Sol

### Pick the reviewer

Each provider instance is a separate subscription with its own usage. The
capability list does not show remaining usage, so a failed start is the
signal to move on.

1. In T3, call `orchestrator_capabilities`. Skip instances that are disabled
   or have `canRunChildTask: false`.
2. Keep only instances that run the reviewer model. Order them:
   - Another instance of your own driver kind first (for example `Claude 2`
     when `inheritedProviderInstanceId` is `claudeAgent`), because it does
     not share your usage.
   - `inheritedProviderInstanceId` last.
3. Try each instance with Opus 5.5 at medium effort, then with Sonnet 5.5.
   Use the user's model instead if `AGENTS.md` names one. Do not hardcode an
   ID. Never fall back to any other model.
4. If `delegate_task` fails, or the child fails on auth, login, quota, usage
   limit, or rate limit, cancel it and try the next pair. Do not ask.
5. If no pair runs, report the blocker.

Keep the same reviewer for all rounds unless it fails. Record the instance,
model, and effort. Record each skipped pair with its reason.

### Run it

Use `delegate_task` every round (`role: "review"`, `mode: "async"`,
`target.providerInstanceId` set). Save `taskId`. New `clientRequestId` per
round. `childThreadId` is storage, not the next target. Do not use
`t3_thread_send`, `create_threads`, or `t3_thread_launch` for review.

If T3 tools are not listed, try one direct capability call. Outside T3, use
a native subagent pinned to the reviewer model (in Claude Code: `model: opus`,
`effort: medium`; fallback `model: sonnet`) and keep its ID.

Do not edit scoped files while review runs. Wait for the notice. Do not
poll or start a second reviewer. Timeout, error, or no reply is not
approval. On failure, cancel, verify stop, restart with the ledger. On a
usage or auth failure, restart on the next reviewer.

Round 1 brief (T3 children get no history):

```
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Repo: <abs path> Base: <sha> Intent: <intent> Out of scope: <scope> Checks: <results>
See: git diff <base> [-- <paths>]; git status --short (read untracked).
Read surrounding code. Find bugs, broken callers, mismatch with intent.
Skip style unless it hides a bug. Hold to the smallest change. Flag code,
tests, or guards the intent does not need. Other paths, rare cases, small
perf, extra compat: nits. Report at most 5 findings, most severe first, and
only what the stated intent needs.
blocker = intended case wrong. should = real bug callers will hit, in intent. nit = rest.
Reply:
VERDICT: APPROVE or CHANGES
S1 [blocker|should|nit] <file>:<line> <claim>. Fix: <suggestion> (stable ids)
```

## 3. Answer findings

Check each finding and severity yourself. Another path, rare case, or
small cost is a nit, whatever label it came with.

- Agree: smallest fix. Prefer delete or narrow over new lock, cache,
  helper, or option. Fix the case that happened. Add one focused test
  that fails without the fix, if intent needs it.
- Disagree: say why, with evidence (file:line, test, output).
- Out of scope or nit: decline in one line. List as follow-up.

Update the ledger. Re-run only the checks that cover the files you changed
(the changed test, or `proof-run` scoped), and `git diff --shortstat <base>`.
Do not run full suites or take screenshots between rounds. If review grew
the diff, cut first. Do not agree just to end the loop.

## 4. Next round

Start one only if budget remains and a blocker or should is open, behavior code
changed, or approval does not cover the current behavior diff. Use a fresh
`delegate_task` in T3, or follow up the saved native ID. Send the round 1 brief,
the ledger (`fixed:` / `disagree:` / `declined:` + evidence), the same base
diff, and the change since last round. Tell Sol: open ids and changed code only.
Mark each old id `resolved` or `still open: <reason>`.

## 5. Stop and ship

Agreed: APPROVE on the current behavior diff, no blocker or should open,
no concern of your own. Stuck: an item stays disputed after two replies,
or budget ends. Show both sides in 2-3 lines each. The user decides.
Budget end is not approval.

Do not push during the loop. Push after agreement only if the user asked
to push, ship, or update the PR. The PR description stays free of review
attribution.

Report: rounds, reviewer instance and model, skipped pairs, what Sol changed, diff size before/after, fixed and
declined findings with reasons, usage if exposed (else say not), pushed or not.
