# AI Tools — Collaboration Protocol

This directory contains configuration and instructions for each AI tool in the
PTS-PIPELINE. The three tools work together through a transit file protocol.

## The Three Tools

| Tool | Role | Invocation | Config Location |
|------|------|-----------|-----------------|
| **Claude** | Engineer & Builder | `claude` CLI | `claude/CLAUDE.md` + `claude/commands/` |
| **Gemini** | Architect & Reviewer | `gemini` CLI or GitHub comments | `gemini/GEMINI.md` |
| **Codex** | Validator & Parallel Worker | `codex` CLI | `codex/AGENTS.md` |

## Transit File Protocol

AI tools communicate through markdown files in the `transit/` directory. This is
a filesystem-based message bus — no network services required.

### File Naming Convention

```
transit/{type}-{topic}-{timestamp}.md
```

Types:
- `plan-` — Feature plan from Gemini to Claude
- `status-` — Progress update from Claude
- `review-` — Code review request or response
- `validate-` — Validation request for Codex
- `result-` — Validation result from Codex

### Example Flow

```
1. User: "I need a caching layer"
2. Gemini writes: transit/plan-caching-layer-20260316.md
3. Claude reads the plan, implements code
4. Claude writes: transit/status-caching-layer-progress.md
5. Claude writes: transit/review-caching-layer-pr42.md
6. Gemini reads review request, posts comments on PR
7. Claude writes: transit/validate-caching-layer-tests.md
8. Codex reads validation request, runs tests in sandbox
9. Codex writes: transit/result-caching-layer-tests.md
```

### Transit File Format

Every transit file should have this header:

```markdown
---
type: {plan|status|review|validate|result}
from: {claude|gemini|codex}
to: {claude|gemini|codex|all}
topic: {short description}
timestamp: {ISO 8601}
---

# {Title}

{Content}
```

## Invocation Patterns

### Claude — Primary Implementation

```bash
# Interactive mode
claude

# Run a specific workflow
claude /brainstorm
claude /implement
claude /debug

# Non-interactive (pipe input)
echo "Fix the type error in auth.ts" | claude
```

### Gemini — Planning and Review

```bash
# Interactive planning
gemini

# Review a PR (via GitHub)
# Gemini monitors for review requests in transit/ or GitHub comments
```

### Codex — Sandboxed Validation

```bash
# Run validation
codex "Run the test suite and report failures"

# Parallel tasks
codex "Check backend builds" &
codex "Check frontend builds" &
wait
```

## Configuration Files

### claude/CLAUDE.md
Project-level instructions that Claude loads automatically. Contains build commands,
conventions, architecture overview, and rules.

### claude/commands/*.md
Slash commands that define workflows. Each file is a workflow that Claude can execute
when the user types `/{command-name}`.

### gemini/GEMINI.md
Instructions for Gemini when it acts as architect and reviewer. Contains review
criteria, planning templates, and quality standards.

### codex/AGENTS.md
Agent definitions for Codex, focused on validation and parallel execution tasks.
