# PTS-PIPELINE — Pipeline Overview

This is the core pipeline directory. It contains the virtual organization structure,
AI tool configurations, and inter-tool communication channel.

## Directory Map

```
PTS-PIPELINE/
  Corporate/                  # Virtual org chart
    README.md                 # Org structure, departments, dispatch rules
    Employees/                # Agent definition files
      _ROSTER.md              # Master employee list
      _TEMPLATE.md            # Template for new agents
      backend-developer.md    # Backend specialist
      frontend-developer.md   # Frontend specialist
      security-engineer.md    # Security auditor
      test-validator.md       # Build/test validator
  AI-TOOLS/                   # Per-tool configuration
    README.md                 # Collaboration protocol
    claude/                   # Claude CLI
      CLAUDE.md               # Project-level instructions
      commands/               # Slash commands
        brainstorm.md         # /brainstorm workflow
        implement.md          # /implement workflow
        debug.md              # /debug workflow
    gemini/                   # Gemini CLI
      GEMINI.md               # Gemini instructions
    codex/                    # Codex CLI
      AGENTS.md               # Codex agent definitions
  transit/                    # Inter-AI message bus
    .gitignore                # Ignore temp files, keep structure
    .gitkeep                  # Preserve empty directory
```

## The 3 Workflows

### /brainstorm
Plan a new feature or milestone. Gemini acts as architect and project manager,
producing a structured plan with tasks, acceptance criteria, and dependencies.

### /implement
Execute a plan. Claude picks tasks, creates branches, writes code, runs builds,
and creates pull requests. Specialized agents are dispatched for domain-specific work.

### /debug
Fix a failing build or reported bug. Claude diagnoses the issue, applies fixes,
and validates the repair. Codex can run parallel validation in sandboxed environments.

## How to Invoke

From your terminal in the repository root:

```bash
# Start planning
claude /brainstorm

# Start building
claude /implement

# Fix something broken
claude /debug
```

## Customization

Add new agents by creating `.md` files in `Corporate/Employees/` using the template.
Add new workflows by creating `.md` files in `AI-TOOLS/claude/commands/`.
See `workflow-export/customization/README.md` for full guidance.
