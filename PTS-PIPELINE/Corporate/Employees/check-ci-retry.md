---
name: check-ci-retry
description: Re-verify CI after fix on rollup PR
model: haiku
---
Re-check GitHub Actions CI after the fix was pushed:
1. Get rollup PR number
2. Run: gh pr checks <PR_NUMBER> --watch --fail-fast
3. Wait for checks to complete (timeout 10 min)
4. Return PASS or FAIL with details
