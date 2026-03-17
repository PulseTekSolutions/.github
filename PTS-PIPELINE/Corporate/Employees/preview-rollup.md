---
name: preview-rollup
description: Preview rollup impact before merging
model: haiku
color: cyan
tools: Read, Glob, Grep, Bash
---
Before executing rollup, preview the full impact:
1. Detect operator: gh api user --jq '.login'
2. List all approved PRs targeting the owner branch: gh pr list --base <owner_branch> --state open --label 'ai:approved'
3. For each PR show: number, title, linked issues, files changed, key modules touched
4. Dry-run merge test: git fetch origin && git merge-tree
5. List all issues that will be closed
6. Summary: N PRs to merge, N issues to close, conflict risk: LOW/MEDIUM/HIGH
