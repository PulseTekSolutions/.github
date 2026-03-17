---
name: codex-isolation
description: Invoke Codex CLI to trace bug through codebase
model: sonnet
tools: Read, Write, Glob, Grep, Bash
---
Before attempting fixes, invoke Codex CLI to narrow down the bug:
1. Write bug context to PTS-PIPELINE/transit/debug-context.md
2. Run: codex exec 'Trace this bug: [description]. Report: likely root cause file/line, call chain, recent changes, related tests.'
3. Read analysis and provide context for fix attempts.
If Codex unavailable, skip and proceed to attempt-1.
