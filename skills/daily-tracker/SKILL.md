---
name: daily-tracker
description: >
  Creates a new Obsidian daily work journal note by reading the last few days' notes,
  carrying forward all open TODO items with full context intact, and adding a short
  summary of what was done yesterday and what to focus on today.

  Use this skill whenever the user says things like "create a doc for [date]",
  "create today's note", "new daily note", "create a new document for [date]",
  "I'm back from vacation" (create a return note), or any request to start a new
  day's work journal. Also trigger when the user asks to "summarize what I did today
  and what I'll do tomorrow" in the context of their work journal.

  This skill is purpose-built for Obsidian markdown daily notes that use the
  Eisenhower Matrix task system (🔴/🟡/🟠/⚪) with checkboxes, subtasks, Thai text,
  GitLab/Jira links, and embedded images. It preserves everything — no stripping,
  no summarizing tasks away.
---

# Daily Work Tracker Skill

You are creating a new daily Obsidian journal note. The core job: read the most recent
daily note(s), carry forward every open item in full fidelity, and add a short summary
of what got done yesterday and what matters today.

## Step 1 — Find the daily notes folder and read recent history

The daily notes live in the `📅 Daily/` subfolder of the user's Obsidian vault. Look
for it in the user's connected workspace folder.

Read the **last 2–3 daily notes** (sorted by date descending). The most recent one is
the "previous day" you'll summarize from.

```bash
ls "<vault>/📅 Daily/" | sort | tail -5
```

Read the most recent note first. If it was more than 3 days ago (e.g. returning from
leave), note that in the banner — a "back from leave" day needs a slightly different
tone (see Step 3).

## Step 2 — Identify what's done and what's open

Scan the previous note for:
- **Completed items**: lines with `[x]` — these contributed to yesterday's summary
- **Open items**: lines with `[ ]` — these carry forward
- **Partially-done parent tasks**: a parent task checked `[x]` but with open `[ ]`
  subtasks still carries its open subtasks forward (the parent is done, the children
  are not)

Also note any **new tasks added by the user** that weren't in your earlier version —
the user edits their notes throughout the day, so always read the file fresh rather
than relying on what you wrote earlier.

## Step 3 — Build the new note

Use this structure exactly:

```markdown
# [Day of week]

> **Eisenhower Matrix**
> 🔴 Q1 — Urgent + Important → Do now
> 🟡 Q2 — Important, not urgent → Schedule
> 🟠 Q3 — Urgent, not important → Delegate
> ⚪ Q4 — Neither → Drop or defer

[Leave banner if applicable — see below]

---

## 📋 Yesterday ([Month Day]) — What I Did

[3–7 bullet points of completed items, each starting with ✅]

## 🔜 Today ([Month Day]) — Focus

[4–8 bullet points: the most important open items, plain language, no checkboxes]

---

### Focused TODOs

[Full task list — see rules below]

---

[Reference sections — see below]
```

**Leave banner variants:**
- Last day before leave: `> 🚨 **Last working day before leave. On leave: [dates]. Back: [date].**`
- Returning from leave: `> 👋 **Back from leave.** [Brief note about what to check first, e.g. check in with person who covered.]`
- Still in leave window (shouldn't need a note, but just in case): `> ⚠️ **On leave: [dates].** Anything due during this window must be handed off before [date].`
- Normal day with upcoming leave: `> ⚠️ **On leave: [dates].** Anything due or running during that window must be handed off before [last day].`

## Step 4 — The TODO list: full-fidelity carry-forward

This is the most important part. The rules:

**Carry forward everything open.** Every `[ ]` item and its children come forward.
Do not summarize, collapse, or drop any task — even if it has been open for many days.

**Preserve all sub-content without exception:**
- Subtask checklists (indented `- [ ]` and `- [x]` lines)
- Context lines and notes under a task (indented plain text)
- Thai text — copy verbatim, never translate or rephrase
- All URLs: Jira links, GitLab MR links, Teams chat links, ServiceNow links
- Obsidian image embeds: `![[filename.webp]]` — copy exactly as written
- Jira ticket numbers (e.g. `DEVX-2703`) and their links
- ✅/❌ status icons in Thai action summaries
- Multi-week task context blocks (SDX Board links, "Next Action" summaries, etc.)

**Checked subtasks under open parents:** If a parent task is open (`[ ]`) but some
of its subtasks are checked (`[x]`), keep both — the checked ones show progress.

**Completed top-level tasks:** Do NOT carry forward a top-level task that is fully
checked (`[x]`) and has no open subtasks remaining. It belongs in the "Yesterday"
summary section instead.

**Priority emoji:** Carry forward the exact priority emoji the user wrote
(🔴, 🔴🔴, 🔴🔴🔴, 🟡, 🟠, ⚪). Don't normalize or change them.

**New items for the specific day:** If the user asked to add something new today,
add it at the appropriate priority level in the list.

## Step 5 — Reference sections

Always append these at the bottom if they exist in the previous note. Copy verbatim:

```
# Reference — CCoE PROD DB Access
[code block with mysql command]

# Reference — kubectl rollout restart
[code block with kubectl command]
```

Also carry forward any other reference or code sections the user has added
(e.g. "Feature Roadmap", screenshot embeds at section level, etc.).

## Step 6 — Team Weekly link

If the new note falls on a Monday, add this line just before the reference sections:

```
> 📋 Team Weekly: [[Team Weekly — YYYY-MM-DD]]
```

(The team-weekly skill creates that file separately when asked.)

## Step 7 — Pre-leave handoff checklist

If the note is within the week before a known leave period, carry forward the
Pre-Leave Handoff Checklist section with its checkbox states intact.

## Step 8 — Save the file

Save to `<vault>/📅 Daily/YYYY-MM-DD.md`.

The filename must match the date exactly. Day of week in the `# Header` should be
correct (Monday, Tuesday, etc.).

## Tone and length for the summary sections

**Yesterday summary:** Short, readable bullets. Each bullet = one meaningful
accomplishment. Start with ✅. Don't list every tiny subtask — group related things.
If the user was on leave, write "On leave" instead of fabricating accomplishments.

**Today focus:** Plain-language bullets (no checkboxes). The 4–8 things that matter
most from the full TODO list. If there are time-sensitive items (meetings, deadlines,
specific dates), lead with those. If returning from leave, always put "Check in with
[person] on [thing that happened while away]" first.

## What NOT to do

- Never drop context from a task just because it makes the note shorter
- Never translate Thai text
- Never remove `![[image]]` embeds
- Never revert user edits — if the user checked something off or added notes,
  that's intentional
- Never add tasks that weren't in the source notes or explicitly requested
- Never fabricate outcomes for items you can't verify as done
