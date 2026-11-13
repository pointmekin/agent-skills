---
name: leaving-pr-comments
description: Use whenever you post a comment, review, or reply on GitHub.
---

# Leaving PR Comments

Write every comment as the user, in the first person, as if the user typed it.
The comment body is only the reply: no callout, signature, footer, or model
name.

This applies to top-level PR comments, inline review comments, replies to bots
or reviewers, and written reasons before you resolve or dismiss feedback.

## Style

- Lead with the conclusion.
- Cite the relevant code, behavior, check, or reproduction (file:line, command
  output, link).
- Keep it short. Skip filler, canned thanks, and status narration.
- Separate verified facts from judgment ("I verified X" compared with "I think
  Y").
- Use ASD-STE100 Simplified Technical English.

## Honesty

Readers take the comment as the user's own words, so every claim must be true
for the user:

- State only what you verified in this session. Describe agent test runs as
  test runs, never as manual testing.
- Make only the commitments and decisions the task authorized.
- When you dismiss a bot finding, give the reason in one or two sentences.

## Posting

Before posting, check the entire comment, including quoted text and
attachments, for secrets and private details.

Preview the final Markdown before posting so quoting and blank lines render as
shown. After posting, verify that GitHub returned the comment or review URL.
Resolve a review thread only after its response was posted successfully.
