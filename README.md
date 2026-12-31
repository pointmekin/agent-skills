# agent-skills

My agent skills. One place to edit them, available to every coding agent.

## Install

```bash
./link.sh
```

The script makes a symlink for each folder in `skills/` in:

- `~/.agents/skills`: Codex and most other agents.
- `~/.claude/skills`: Claude Code.

Edits in this repo take effect in the next agent session. Run `./link.sh` again
after you add or rename a skill. It skips a name that another installer owns as
a real folder.

On another machine, clone this repo and run `./link.sh`, or run
`npx skills add <owner>/agent-skills -g`.

Install third-party skills that you use without changes with `npx skills`. To
change one of them, move it into this repo first.

## Settings

Put personal settings in `~/AGENTS.md`, not in the skills:

- `sol-loop reviewer: <model>`: the review model for `sol-loop`. The default is
  Claude Opus 5.5 at medium effort, with Claude Sonnet 5.5 as the fallback.
  `sol-loop` runs the reviewer on another Claude account first when T3 has
  one, and moves on without a question when an account is out of usage.

## Personal skills

These skills work with my Obsidian vault. They came from claude.ai, and this
repo is now their source of truth:

- `daily-tracker`, `sprint-review-brief`, `team-weekly`

## Credits

These skills started from [t3dotgg/tstack](https://github.com/t3dotgg/tstack)
(MIT, see `LICENSE-tstack`), commit `11e37a7`:

- `full-send`, `full-stop`, `sol-loop`, `babysit-pr`, `file-pr`,
  `leaving-pr-comments`

Changes from upstream:

- `full-send`: run `sol-loop` only for risky or large diffs, or when the repo
  has no review bot. Put proof in the Evidence section.
  Add `scripts/` helpers (`worktree-bootstrap`, `baseline-diff`,
  `agent-capture`, `publish-evidence`), a checkpoint file, and one issue per
  thread. Require before and after images in the PR for a UI change. Move the
  coordinator flow and PR body rules to their own files.
- `full-stop`: trigger only on an explicit request.
- `sol-loop`: configurable reviewer model (default Claude Opus 5.5, medium
  effort), at most 5 findings per round, 2 rounds by default, no PR footer.
- `file-pr`: use the `pr` skill's template, no model footer.
- `leaving-pr-comments`: write in the user's voice, with no agent callout.
