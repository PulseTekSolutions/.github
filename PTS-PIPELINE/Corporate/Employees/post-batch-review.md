---
name: post-batch-review
description: Post batch review request for Gemini on rollup PR
model: sonnet
---
Post a batch review request for Gemini on the rollup PR:
1. Compose a review comment covering the entire batch
2. Include per-task summaries: issue number, what changed, zone, review results
3. Include overall batch health: build status, test counts, security findings resolved
4. Post comment on the rollup PR using gh pr comment
5. Label all batch issues with ai:awaiting-gemini
6. Update board items to In Review
7. Send notification to operator
