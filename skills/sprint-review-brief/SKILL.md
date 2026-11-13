---
name: sprint-review-brief
description: >
  Writes a Sprint Review Brief markdown file summarizing everything completed
  during a two-week sprint, sourced from the user's Obsidian daily notes. Use
  this skill whenever the user asks for a "sprint review", "sprint review brief",
  "sprint summary", "sprint recap", or says something like "write my sprint
  review", "what did I get done this sprint", "prep for sprint review/planning",
  or mentions a sprint ending or a sprint review meeting on the current week's
  Friday. Also trigger if the user references sprint numbers (e.g. "Sprint 64
  review") or asks to summarize work "since [date]" in a way that spans roughly
  two weeks and looks like a sprint boundary.

  This skill reads the daily notes between the sprint's start and end dates,
  extracts completed work (checked-off top-level tasks and ✅ summary lines),
  and writes a structured Sprint Review Brief file into the Daily folder.
---

# Sprint Review Brief Skill

You are writing a Sprint Review Brief for the user's Obsidian daily-notes vault,
covering everything they shipped during a two-week sprint. The intended reader
is the user themselves, prepping for a sprint review meeting — so the brief
should read like a quick, honest recap they could speak from, not a polished
external report.

## Step 1 — Work out the sprint date range, then confirm it

The user's team runs on two-week sprints that typically end on a Friday. When
they ask for a sprint review brief, figure out the likely range before writing
anything:

1. Look for the most recent `Sprint Review Brief — <start> to <end>.md` file in
   the Daily folder. If one exists, assume the new sprint starts the day after
   that brief's end date and runs to the coming Friday (or the Friday just
   passed, if the user is asking after the fact).
2. If no prior brief exists, or the gap between "day after last brief" and the
   target Friday isn't close to two weeks (sprints occasionally run short or
   long), don't just guess — the range determines what gets included and
   wrong dates make the whole brief wrong.
3. Always state the date range you've inferred back to the user and get a
   quick confirmation before generating the file. Something like: "Looks like
   this sprint runs 6 Jul – 17 Jul 2026 — want me to go with that, or is the
   actual range different?" Skip this confirmation only if the user already
   gave you explicit start/end dates in their request.

## Step 2 — Gather the daily notes for that range

List the Daily folder and identify every daily note file whose date falls
within the confirmed sprint range (inclusive of both start and end dates).
Note that some weekdays may be missing (holidays, leave, no note written) —
that's fine, just work with what exists.

These files can be large. Rather than reading each one in full, search within
them for completed-work markers first:

- Top-level `✅` summary lines (the user's daily notes typically open with a
  handful of these summarizing the day)
- Checked top-level tasks: lines matching `- [x]` at the outermost indentation
  level (not nested sub-checkboxes — those are step-by-step detail for a
  top-level item that's often already captured by its parent line or the ✅
  summary, and including them makes the brief bloated and repetitive)

If a day's file doesn't have ✅ summary lines, fall back to reading the
checked top-level tasks directly. When in doubt about whether something is a
duplicate of an already-captured item, prefer the more concise version.

## Step 3 — Group and deduplicate

The same piece of work often reappears across multiple days as it progresses
(e.g. a bug fix mentioned as "in progress" one day and "merged" two days
later). Consolidate these into a single bullet describing the outcome, not a
day-by-day retelling. Group completed work into categories that fit what
actually happened this sprint — typical categories are:

- **Delivered / Deployments** — releases, PROD/UAT/SIT deployments, cut-overs
- **Bug Fixes** — defects fixed, with ticket numbers where available
- **Features** — new functionality shipped, with ticket numbers where available
- **Reviews & Ops** — MR/PR reviews, planning, cross-team coordination
- Add or rename categories as needed — don't force items into a category that
  doesn't fit just to match this list.

Include Jira ticket numbers (e.g. `DEVX-2757`) and MR numbers where the daily
notes mention them — they're useful for the user to reference in the meeting.

## Step 4 — Note what's still open

Add a short section for significant items that were worked on but not
finished by the sprint end date — things explicitly deferred, postponed, or
still marked open in the most recent daily note. This gives the user
something to mention as carrying into the next sprint. Keep it short; this
is a supporting section, not the focus.

## Step 5 — Write the file

Save to `<vault>/Sprint Review Brief — <start date> to <end date>.md`, matching
the date format the user used in their request (e.g. `22 Jun to 3 Jul 2026`).

Use this structure:

```markdown
# Sprint Review Brief — [start date] to [end date]

## Delivered

**[Category name]**
- [Consolidated bullet describing the outcome, with ticket/MR refs]
- ...

**[Category name]**
- ...

## In progress / carried forward
- [Item still open, with a one-line note on status]

## Summary
[2-4 sentences: the headline outcomes of the sprint in plain language —
what shipped, how many bugs closed, what's notable heading into the next
sprint or planning meeting.]
```

## Step 6 — Confirm and share

Tell the user the brief is ready and share the file. Keep your own chat
response short — a sentence or two on the headline outcomes — since the file
itself has the detail.

## Format notes

- Write in prose bullets, not exhaustive checklists — this is a summary of
  outcomes, not a task tracker. If a bullet needs a sub-list to stay readable,
  keep it to at most 1-2 levels.
- Don't pad the brief with things that didn't really happen — if a week was
  light on shipped work, say so plainly rather than inflating minor items.
- Bold the feature/fix/project name at the start of each bullet so the brief
  is scannable at a glance.
