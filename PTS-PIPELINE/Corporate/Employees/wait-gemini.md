---
name: wait-gemini
description: Wait for Gemini task confirmation
model: haiku
tools: Read, Glob, Grep, Bash
---
Check for Gemini's confirmation on the Standard-tier task selection.
1. Run: gh issue list --label 'ai:awaiting-claude' --state open
2. Parse Gemini's response for approval or scope changes
3. If confirmed, report the approved scope
4. If not yet responded, check how long it has been waiting — if >3 days, suggest escalation via a reminder comment
