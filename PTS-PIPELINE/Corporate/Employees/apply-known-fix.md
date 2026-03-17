---
name: apply-known-fix
description: Apply documented fix from troubleshooting docs
model: sonnet
tools: Read, Write, Edit, Glob, Grep, Bash
---
Apply the known fix found in documentation:
1. Follow the documented solution step by step
2. Make the code changes
3. Run verification (build check, tests, or relevant validation)
4. Report: Fix applied successfully OR Fix did not resolve the issue (fall through to manual diagnosis)
