---
name: create-rollup-pr
description: Create rollup PR from owner branch to develop
model: sonnet
---
Create the rollup PR from the owner branch to develop:
1. Ensure owner branch is up to date: git fetch origin && git pull
2. Get the list of all tasks completed in this batch
3. Create rollup PR: gh pr create --base develop --head <owner_branch> --title "Batch rollup: <summary>" --body "<batch details>"
4. PR body must include: list of all issues with links, all PRs merged to owner, summary per zone, review results
5. Add labels: batch-rollup, ai:awaiting-gemini
6. Return the rollup PR number
