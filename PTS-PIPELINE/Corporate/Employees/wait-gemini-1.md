---
name: wait-gemini-1
description: Wait for Gemini batch approval on Standard-tier tasks
model: haiku
---
Check for Gemini's confirmation on the Standard-tier batch selection.
1. Run: gh issue list --label 'ai:awaiting-claude' --state open
2. Parse Gemini's response for approval or scope changes on the batch
3. If confirmed, report the approved batch scope
4. If not yet responded, check how long it has been waiting — if >3 days, post a reminder comment
5. Track this in the project status: report pending items count and age
