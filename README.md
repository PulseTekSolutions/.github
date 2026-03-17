# PTS-PIPELINE — Portable AI Development Workflow

A structured, multi-AI development pipeline that orchestrates Claude, Gemini, and Codex
into a cohesive engineering workflow. Drop this into any repository to get a
production-grade AI-assisted development cycle.

## What Is PTS-PIPELINE?

PTS-PIPELINE (PulseTek Solutions Pipeline) is a methodology and directory structure
that turns three AI coding tools into specialized roles within a virtual engineering
organization:

```
   BRAINSTORM                 IMPLEMENT                  DEBUG
  +-----------+             +-----------+             +-----------+
  |  Gemini   |   plan.md   |  Claude   |   code      |  Claude   |
  |  (Planner)|------------>|  (Builder)|------------>|  (Fixer)  |
  |           |             |           |             |           |
  +-----------+             +-----------+             +-----------+
       ^                         |                         |
       |     review request      |     build failure       |
       +-------------------------+-------------------------+
                            Gemini reviews
                          (quality gate loop)
```

## What's Included

| Category | Count | Location |
|----------|-------|----------|
| Workflow commands | 3 | `PTS-PIPELINE/AI-TOOLS/claude/commands/` |
| Agent definitions | 57 | `PTS-PIPELINE/Corporate/Employees/` |
| Safety hooks | 3 | `hooks/` |
| Setup scripts | 2 | `scripts/` |
| Project instructions | 1 | `PTS-PIPELINE/AI-TOOLS/claude/CLAUDE.md` |

### The 3 Workflow Commands

| Workflow | File | Purpose |
|----------|------|---------|
| **`/brainstorm`** | `brainstorm.md` | Ideation: idea capture, domain consultation, impact analysis, plan synthesis, external review, milestone creation |
| **`/implement`** | `implement.md` | Full build pipeline: batch task selection, parallel implementation in worktrees, CI monitoring, rollup PRs, auto-merge, external review |
| **`/debug`** | `debug.md` | Troubleshooting: doc lookup, Codex isolation, 2-attempt fix rule, domain agent escalation, knowledge feedback, post-mortem |

### The 57 Agents (10 Departments)

| Department | Count | Key Agents |
|------------|-------|------------|
| Implementation | 5 | backend-developer, frontend-developer, mobile-expert, parallel-impl |
| Security & Compliance | 5 | security-engineer, crypto-auditor, firewall-engineer, legal-counsel, red-team-operator |
| Infrastructure | 4 | infra-ops, cloud-troubleshooter, network-engineer, emulator-expert |
| Research | 1 | domain-researcher |
| Zone Consultants | 3 | zone-a-consultant, zone-b-consultant, zone-c-consultant |
| Workflow Operations | 14 | fix-build-1, fix-ci, check-ci-1, create-rollup-pr, auto-merge, test-validator, doc-keeper |
| AI Communication | 7 | invoke-gemini, gemini-review, gemini-postmortem, wait-gemini, list-pending-1 |
| Troubleshooting | 6 | attempt-1, attempt-2, apply-known-fix, read-docs, codex-isolation, knowledge-feedback |
| Escalation | 7 | agent-zone-a, agent-zone-b, agent-zone-c-be, agent-zone-c-fe, agent-cross-zone, agent-crypto, agent-infra |
| Planning | 5 | domain-analysis, plan-synthesis, employee-consult-single/multi/arch |

### The 3 Safety Hooks

| Hook | Purpose |
|------|---------|
| **hallucination-guard.sh** | Blocks fabricated commands, packages, and paths |
| **destructive-op-guard.sh** | Blocks force-push, hard-reset, and destructive file operations |
| **zone-boundary-guard.sh** | Prevents cross-zone code contamination during edits |

### The 3 AI Tools

| Tool | Strength | Pipeline Role |
|------|----------|---------------|
| **Gemini** | Long-context reasoning, project management | Plans features, reviews code, manages backlog |
| **Claude** | Code generation, multi-file editing, tool use | Implements features, fixes bugs, runs builds |
| **Codex** | Sandboxed execution, parallel tasks | Validates changes, runs test suites, parallel fixes |

## Directory Structure

```
workflow-export/
  README.md               # This file
  QUICKSTART.md           # 5-minute setup guide
  INSTALL.md              # Full workstation setup
  hooks/                  # Safety hook scripts (3)
    hallucination-guard.sh
    destructive-op-guard.sh
    zone-boundary-guard.sh
  scripts/                # Setup automation
    setup-pipeline.cmd    # Windows setup (creates directory junctions)
    setup-pipeline.sh     # Unix setup (creates symlinks)
  PTS-PIPELINE/
    Corporate/            # Virtual org chart
      README.md           # Org structure and dispatch rules
      Employees/          # Agent definitions (57 + roster + template)
        _ROSTER.md        # Master list of all agents
        _TEMPLATE.md      # Template for new agents
        backend-developer.md
        ...
    AI-TOOLS/
      README.md           # How the 3 tools collaborate
      claude/
        CLAUDE.md         # Project instructions template
        commands/         # Slash commands (3 workflows)
          brainstorm.md
          implement.md
          debug.md
      gemini/
        GEMINI.md         # Gemini instructions
      codex/
        AGENTS.md         # Codex agent definitions
    transit/              # Inter-AI communication directory
      .gitignore
      .gitkeep
```

## How It Works

### 1. Brainstorm Phase (Gemini)

You describe what you want to build. The pipeline captures the idea, consults domain
experts (1-5 agents depending on scope), runs Codex impact analysis, synthesizes an
implementation plan, gets external review, and creates a GitHub Milestone with linked Issues.

```
You: "I need a user authentication system with OAuth2"
Pipeline -> domain-analysis -> employee-consult -> codex-impact -> plan-synthesis
         -> gemini-review -> human approval -> GitHub Milestone with Issues
```

### 2. Implement Phase (Claude)

Claude picks a batch of non-conflicting tasks, creates feature branches, implements
them in parallel using isolated worktrees, verifies builds, creates a rollup PR,
monitors CI, auto-merges after CI passes, and invokes external review.

```
/implement -> pick-next (batch) -> fetch-next (branches) -> parallel-impl (worktrees)
           -> verify-build -> create-rollup-pr -> check-ci -> auto-merge -> invoke-gemini
```

### 3. Debug Phase (Claude + Codex)

When builds fail or bugs surface, the pipeline reads docs first, uses Codex to isolate
the bug, makes 2 fix attempts, then escalates to domain-specific agents. After the fix,
it feeds lessons back into the knowledge base and runs a post-mortem.

```
/debug -> read-docs -> codex-isolation -> attempt-1 -> attempt-2
       -> domain-agent escalation -> verify-fix -> knowledge-feedback -> post-mortem
```

## Quick Start

1. Copy `workflow-export/` into your repository root
2. Run the setup script: `scripts/setup-pipeline.cmd` (Windows) or `scripts/setup-pipeline.sh` (Unix)
3. Open your terminal and run: `/brainstorm` to start planning

See [QUICKSTART.md](QUICKSTART.md) for the 5-minute guide.
See [INSTALL.md](INSTALL.md) for full workstation setup.

## Key Concepts

### Transit Files
AI tools communicate through markdown files in the `transit/` directory. This is the
"message bus" — Gemini writes plans, Claude reads them and writes status updates,
Codex writes validation results.

### Employee Agents
Each agent is a markdown file that defines a specialized AI persona with specific
skills, constraints, and invocation triggers. Think of them as job descriptions
that Claude uses to dispatch the right specialist.

### Directory Junctions / Symlinks
The setup script creates junctions (Windows) or symlinks (Unix) from your repo's
`.claude/` directory to the PTS-PIPELINE structure. This lets Claude CLI discover
agents and commands without copying files.

### Model Tiers
Agents are tagged with cost tiers ($, $$, $$$) corresponding to AI model sizes
(haiku/small, sonnet/medium, opus/large). Use expensive models for architecture
decisions, cheap models for formatting checks.

## Customization

See [customization/README.md](customization/README.md) for how to:
- Add project-specific agents
- Extend workflows with new slash commands
- Configure model tier preferences
- Add rules for your tech stack

## Requirements

- Claude CLI (claude.ai/cli)
- Gemini CLI (gemini.google.com/cli)
- Codex CLI (openai.com/codex)
- Node.js 18+
- GitHub CLI (gh)
- Git

## License

This pipeline methodology is open for use in any project. Customize freely.
