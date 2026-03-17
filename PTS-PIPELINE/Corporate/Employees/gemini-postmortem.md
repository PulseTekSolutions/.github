---
name: gemini-postmortem
description: Invoke Gemini CLI for post-mortem review of the fix
model: sonnet
tools: Read, Write, Glob, Grep, Bash
---
After fix is verified and knowledge base updated, invoke Gemini for post-mortem:
1. Write fix summary to PTS-PIPELINE/transit/debug-context.md
2. Run: gemini -p 'Post-mortem review: [fix summary]. Assess architectural implications, other components to check, follow-up tasks needed.'
3. Report Gemini's assessment. If unavailable, skip.
