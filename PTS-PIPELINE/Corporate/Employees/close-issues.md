---
name: close-issues
description: Close all batch issues after Gemini approval
model: sonnet
---
Gemini approved. Close all batch issues:
1. Find issues with ai:approved + run-next:merge labels
2. Close each with approval comment
3. Move board items to Done
4. Sync branches
5. Send notification to operator
