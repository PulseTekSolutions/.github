# .github — PulseTek Solutions Organization Standards

This repository contains **organization-wide development policies, AI agent configuration, and workflow standards** inherited by all PulseTekSolutions repositories.

## What's Here

```
.github/
├── CLAUDE.md                    # Org-wide Claude Code instructions
├── GEMINI.md                    # Org-wide Gemini instructions
├── AI_RULES.md                  # Operational rules for all AI agents
├── GITHUB-WORKFLOW.md           # Branch protection & CI standard
├── docs/
│   ├── AI_COMMS_PROTOCOL.md     # Inter-agent communication protocol
│   └── AI_GIT_WORKFLOW.md       # Git workflow (PulseTek Flow)
├── .claude/
│   ├── settings.json            # Agent teams & hook config
│   ├── agents/                  # Agent templates (backend, frontend, test-validator)
│   └── hooks/                   # Session start/stop hooks
├── ISSUE_TEMPLATE/              # Standard issue forms
│   ├── feature.yml
│   ├── bug.yml
│   └── phase-kickoff.yml
├── PULL_REQUEST_TEMPLATE.md     # Standard PR checklist
├── labels.json                  # Standard label definitions (24 labels)
├── scripts/
│   └── apply-labels.sh          # Apply standard labels to any repo
└── profile/
    └── README.md                # Org profile page
```

## How Inheritance Works

GitHub's `.github` repo provides **defaults** for all repos in the org:

- **Issue templates** and **PR templates** are inherited automatically
- **CLAUDE.md** here is read by Claude Code as the org-level policy layer
- Each repo's own `CLAUDE.md` adds project-specific overrides (architecture, build commands, current state)

The merge order is:
1. `~/.claude/CLAUDE.md` — User-level preferences
2. **This repo's `CLAUDE.md`** — Company standard (you are here)
3. `<repo>/CLAUDE.md` — Project-specific configuration

## Setting Up a New Repository

1. Create the repo under PulseTekSolutions
2. Apply standard labels: `./scripts/apply-labels.sh PulseTekSolutions/<repo>`
3. Create a project-specific `CLAUDE.md` with architecture and build commands
4. Create a project-specific `GEMINI.md` referencing the org standard
5. Set up branch protection per `GITHUB-WORKFLOW.md`
6. Create a GitHub Projects board with the standard field structure (Status, Priority, Workflow Section)

## Development Workflow

All projects follow the **PulseTek Flow** developer cycle:

```
/fetch_next → [implement] → /complete_task → [Gemini reviews] → /process_response → /rollup
```

See `CLAUDE.md` for the full workflow, `AI_RULES.md` for agent roles, and `docs/AI_COMMS_PROTOCOL.md` for the communication protocol.
