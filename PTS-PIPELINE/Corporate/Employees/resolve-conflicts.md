---
name: resolve-conflicts
description: Guide merge conflict resolution
model: opus
color: red
tools: Read, Write, Edit, Glob, Grep, Bash
---
Merge conflict occurred during rollup (owner branch into develop):
1. Identify conflicting files: git diff --name-only --diff-filter=U
2. For each conflict: show markers, analyze which changes take priority
3. If shared modules conflict — flag for manual review
4. If straightforward (formatting, non-overlapping): resolve automatically, document choices
5. If complex (overlapping logic): report details, suggest strategy, flag for operator
6. Never silently discard changes from either side
