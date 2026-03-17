---
name: list-pending-final
description: Final status check — pending AI comms
model: haiku
---
Run the list-pending check as a final status report:
1. gh issue list --label 'ai:awaiting-gemini' --state open
2. gh issue list --label 'ai:awaiting-claude' --state open
3. Summarize communication status
