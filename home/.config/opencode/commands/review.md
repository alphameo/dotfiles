---
description: Review current changes
agent: reviewer
subagent: true
---
Review $ARGUMENTS. Focus on the diff below. Read any untracked files listed by git status that matter to the review.

!`git status --short; if git rev-parse --verify -q HEAD >/dev/null; then git diff HEAD --stat; git diff HEAD; else git diff --stat; git diff --cached --stat; git diff; git diff --cached; fi`
