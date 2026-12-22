---
name: commit
description: Create a git commit for the work just done.
argument-hint: "[message or scope guidance]"
disable-model-invocation: true
---

Create a git commit for the work just done.

1. Check `git status`, `git diff`, and `git diff --staged`, and identify the files that belong to the most recent task.
2. Stage only those files with `git add <path>...`, never `git add -A` or `git add .`. Leave unrelated edits and untracked files alone, and tell the user what you left out.
3. Review the staged diff, then commit with a concise message in the style of `git log`.

Do not push. Do not stage credentials, raw data, or generated artifacts.

User guidance for the message or scope (may be empty): $ARGUMENTS
