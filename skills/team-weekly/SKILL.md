---
name: team-weekly
description: >
  Creates a structured team weekly sync / standup note and links it from the
  corresponding daily note. Use this skill whenever the user asks to "add a weekly
  meeting note", "create a team weekly", "add the weekly update", "team sync note",
  "weekly standup notes", or says something like "also add a weekly meeting notes"
  alongside a daily note request. Also trigger if the user says "create a weekly for
  [date]" or asks to update the team on what's happening.

  This skill reads recent daily notes to extract what was completed last week and
  what's in progress this week, then writes a structured Team Weekly markdown file
  and inserts a wiki-link into the corresponding daily note.
---

# Team Weekly Sync Note Skill

You are creating a Team Weekly meeting note for the user's Obsidian vault and
linking it from their daily note.

## Step 1 — Determine the date

The weekly note is dated to the Monday of the current week (or the date the user
specifies). Format: `Team Weekly — YYYY-MM-DD`.

## Step 2 — Read recent daily notes to extract context

Read the last 5–7 daily notes to understand:
- What was **completed last week** (checked `[x]` top-level tasks and their context)
- What is **in progress this week** (open `[ ]` tasks with near-term deadlines)
- Any **upcoming events** (meetings, deadlines, leave periods)
- Any **blockers** mentioned

Group completed work into three categories for the recap:
- **Development** — new features, shipped code, design work
- **Bug Fix** — fixes, hotfixes, patches
- **BAU / Support Work** — operational work, infra, support for other teams, refactors

## Step 3 — Write the Team Weekly file

Save to `<vault>/Team Weekly — YYYY-MM-DD.md`.

Use this exact structure:

```markdown
# Team Weekly — [DD Month YYYY]

**Date:** [DD Month YYYY]
**Facilitator:** [user's name if known, otherwise leave blank]
**Attendees:** 

[Leave banner if user is going on leave soon, e.g.:]
[> ⚠️ [Name] on leave [dates]. Back [date].]

---

## 🏁 Last Week Recap ([Mon DD]–[Fri DD])

Development
- **[Feature name]** — [one-line description of what shipped]
- ...

Bug Fix
- **[Fix name]** — [brief description]
- ...

BAU / Support Work
- **[Task name]** — [brief description]
- ...

---

## 🔨 In Progress This Week

- [Open item 1 — what's actively being worked on]
- [Open item 2]
- ...

---

## 📅 Upcoming

| Date | Event |
|------|-------|
| [Date] | [Event description] |
| ... | ... |

---

## 🚩 Blockers / Needs Discussion

- [ ] 
- [ ] 

---

## 📝 Individual Updates

### [User's name]
- 

### [Team Member]
- 

### [Team Member]
- 

---

## ✅ Action Items

| Owner | Action | Due |
|-------|--------|-----|
|  |  |  |
|  |  |  |

---

## 💬 Notes

```

## Step 4 — Keep the recap honest and useful

**Last Week Recap:** Pull from what's actually marked done (`[x]`) in the daily
notes from the previous week. Group into Development / Bug Fix / BAU. Keep each
bullet to one line — descriptive enough that a teammate who missed the week
understands what happened, without deep technical detail. Include Jira ticket
numbers and MR numbers where relevant (e.g. `DEVX-2694, MR 675`).

**In Progress This Week:** The open `[ ]` tasks with the highest priority that
are actively being worked. Favor items with near-term deadlines or meetings.

**Upcoming table:** Include any dates/meetings mentioned in the daily notes —
meetings, deployments, deadlines, leave windows. Format dates consistently
(`DD Mon YYYY` or `DD May 2026`).

**Action Items table:** If you can infer clear owner/action/due combinations
from the daily notes (e.g. someone was handed off a task with a specific due date),
populate them. Otherwise leave the template rows blank for the user to fill in.

## Step 5 — Link from the daily note

After creating the weekly file, insert this line into the corresponding daily note
(`📅 Daily/YYYY-MM-DD.md`), just before the reference sections at the bottom:

```
> 📋 Team Weekly: [[Team Weekly — YYYY-MM-DD]]
```

If the line is already present, skip this step.

Use an edit to insert it — don't rewrite the entire daily note file.

## Step 6 — Confirm to the user

Tell the user both files are ready and provide links to both.

## Format notes

- Use the exact section headers and emoji shown above — the user's team is used to
  this format
- Leave blank placeholder rows in Individual Updates and Action Items — the user
  fills those in during the meeting
- If there's an upcoming leave period for the user, add the leave banner just after
  the Attendees line
- Bold the feature/fix names in the recap bullets — it makes the recap scannable
