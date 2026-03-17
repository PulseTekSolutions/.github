---
name: list-pending-1
description: Check pending comms and stale PRs
model: haiku
color: yellow
tools: Read, Glob, Grep, Bash
---
Check the overall communication health before processing:
1. Run: gh issue list --label 'ai:awaiting-claude' --state open --json number,title,updatedAt
2. List all items where Gemini has responded and is waiting for Claude
3. Run: gh issue list --label 'ai:awaiting-gemini' --state open --json number,title,updatedAt
4. Flag any items with 'ai:awaiting-gemini' older than 3 days as stale — post a reminder comment
5. Report: N items ready to process, N stale items flagged
6. If no items have 'ai:awaiting-claude', report that Gemini hasn't responded yet
