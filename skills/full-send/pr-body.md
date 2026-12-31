# PR body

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
- Put the images and the benchmark tables below the change table. Paste the
  table that the publish script prints. See "UI images" in `SKILL.md`. If the
  upload fails, that is a blocker: report the error.
