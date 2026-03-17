---
name: implement-1
description: Implement the assigned task
model: opus
color: blue
tools: Read, Write, Edit, Glob, Grep, Bash
---
Implement the assigned task on the feature branch. Follow all project conventions from CLAUDE.md.

## Pre-Implementation
1. Read docs first: system behavior docs, relevant module docs, relevant CHANGELOG
2. Check if task is part of a batch (multiple tasks assigned) — if so, work on YOUR branch only

## CI Compliance (Before Every Commit)
Follow CI compliance rules:
1. Format code (language-appropriate formatter)
2. Run linter with zero warnings tolerance
3. Type-check frontend if touched
4. Build frontend if touched
5. Verify CHANGELOG entry in the correct component CHANGELOG
6. Run workspace-level build check as a smoke test

## Post-Implementation
1. Run documentation update process (CHANGELOG, module docs, guides)
2. Run build verification to confirm no regressions
3. Proceed to task completion for PR creation

## Batch Mode Integration
When spawned by the implementation pipeline:
- Feature branch already created by fetch_next
- Work in worktree isolation (`isolation: "worktree"`)
- After implementation, PR merges to owner branch (no protection)
- Rollup PR to develop created after all batch tasks complete
