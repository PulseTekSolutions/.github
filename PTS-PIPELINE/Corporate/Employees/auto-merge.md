---
name: auto-merge
description: Auto-merge rollup PR to develop and close issues
model: sonnet
---
CI passed on the rollup PR. Finalize the batch:
1. Merge the rollup PR to develop: gh pr merge <PR_NUMBER> --merge --admin
2. Close all linked issues and update the project board:
   For EACH issue: close it, update project board status to Done
3. Sync branches: git fetch origin, verify develop is up to date
4. Clean up: delete remote feature branches for all batch tasks
5. Report: N issues closed, N board items set to Done, rollup PR merged, branches cleaned
