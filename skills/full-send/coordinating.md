# Coordinating several issues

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
