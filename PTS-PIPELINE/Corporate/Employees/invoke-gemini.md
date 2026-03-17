---
name: invoke-gemini
description: Invoke Gemini CLI for batch code review
model: opus
color: purple
---
Invoke Gemini CLI directly for batch review:
1. Gather batch diff and task summaries
2. Write to PTS-PIPELINE/transit/review-context.md
3. Run: gemini -p 'Review batch for code quality, security, architecture, docs, testing. DECISION: APPROVED/CHANGES_REQUESTED/VETOED'
4. Post response as PR comment with [AGENT] GEMINI header
5. Update labels based on decision
