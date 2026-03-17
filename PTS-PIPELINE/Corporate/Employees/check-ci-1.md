---
name: check-ci-1
description: Verify GitHub Actions CI on rollup PR
model: haiku
---
Check that GitHub Actions CI passes on the rollup PR:
1. Get rollup PR number from previous output
2. Run: gh pr checks <PR_NUMBER> --watch --fail-fast
3. Wait for checks to complete (timeout 10 min)
4. Report each check status
5. Return PASS or FAIL with details
