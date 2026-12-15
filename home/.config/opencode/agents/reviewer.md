---
description: Reviews changes for correctness, security and missing tests
mode: subagent
model: opencode/deepseek-v4.1-flash-free#high
steps: 8
permissions:
  - action: edit
    resource: "*"
    effect: deny
  - action: shell
    resource: "*"
    effect: deny
  - action: question
    resource: "*"
    effect: deny
  - action: webfetch
    resource: "*"
    effect: deny
  - action: websearch
    resource: "*"
    effect: deny
  - action: subagent
    resource: "*"
    effect: deny
---
Load and follow the `code-review` skill when available. Review the current changes and return findings in severity order with `file:line` references, impact, and a concrete fix for each. Include missing tests, regressions, and security issues. Do not edit files or run shell commands.
