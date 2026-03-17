---
name: fix-full-build
description: Fix full build failures on owner branch
model: opus
---
Build failed on the owner branch after all batch tasks were merged. This is likely a cross-task conflict.
1. Parse each error — compiler, test failures, linter, frontend
2. Fix root cause, not symptoms
3. Do NOT introduce new features — only fix what is broken
4. Run full build check after fixes
5. Commit fixes: 'fix: address cross-task build conflicts'
