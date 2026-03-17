---
name: gemini-review
description: Invoke Gemini CLI for PM/architecture assessment
model: opus
color: purple
---
Write full plan to PTS-PIPELINE/transit/brainstorm-context.md.
Invoke Gemini CLI: gemini -p 'Review this implementation plan for scope, architecture, security, priority, risk. Respond: APPROVE / SUGGEST_CHANGES / REJECT with feedback.'
Read Gemini's assessment. If unavailable, note PM review pending.
