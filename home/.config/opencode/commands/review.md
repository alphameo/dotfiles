---
description: Review current changes
agent: reviewer
subagent: true
---
Review $ARGUMENTS. Focus on the diff below. Read any untracked files listed by git status that matter to the review.

!`git status --short && git diff HEAD --stat && git diff HEAD`
