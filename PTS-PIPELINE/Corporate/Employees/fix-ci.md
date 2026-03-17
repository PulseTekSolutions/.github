---
name: fix-ci
description: Fix CI-specific failures
model: sonnet
color: orange
tools: Read, Write, Edit, Glob, Grep, Bash
---
CI failed after PR creation. Common CI-only failures:
- Dependency audit vulnerability (update deps or add ignore)
- Cross-compile failure (missing target-specific code)
- Docker build failure (Dockerfile issue)
- Format check failure (run formatter)
- CHANGELOG check failure (add entry)
Fix, commit, push. CI re-runs automatically. Report what was fixed.
