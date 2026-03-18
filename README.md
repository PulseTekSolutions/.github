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

### The 3-Workflow Cycle

| Workflow | Tool | Role | Trigger |
|----------|------|------|---------|
| **Brainstorm** | Gemini | Architect & Planner | New feature, milestone planning |
| **Implement** | Claude | Engineer & Builder | Approved plan ready for coding |
| **Debug** | Claude + Codex | Fixer & Validator | Build failure, bug report, test failure |

### The 3 AI Tools

| Tool | Strength | Pipeline Role |
|------|----------|---------------|
| **Gemini** | Long-context reasoning, project management | Plans features, reviews code, manages backlog |
| **Claude** | Code generation, multi-file editing, tool use | Implements features, fixes bugs, runs builds |
| **Codex** | Sandboxed execution, parallel tasks | Validates changes, runs test suites, parallel fixes |

## Directory Structure

```
PTS-PIPELINE/
  Corporate/              # Virtual org chart — agent definitions
    README.md             # Org structure and dispatch rules
    Employees/            # Individual agent files
      _ROSTER.md          # Master list of all agents
      _TEMPLATE.md        # Template for new agents
      backend-developer.md
      frontend-developer.md
      security-engineer.md
      test-validator.md
      ...
  AI-TOOLS/               # Tool-specific configuration
    README.md             # How the 3 tools collaborate
    claude/               # Claude CLI config
      CLAUDE.md           # Project instructions
      commands/           # Slash commands (workflows)
        brainstorm.md
        implement.md
        debug.md
    gemini/               # Gemini CLI config
      GEMINI.md           # Gemini instructions
    codex/                # Codex CLI config
      AGENTS.md           # Codex agent definitions
  transit/                # Inter-AI communication directory
    .gitignore
    .gitkeep
```

## How It Works

### 1. Brainstorm Phase (Gemini)

You describe what you want to build. Gemini creates a structured plan with milestones,
tasks, acceptance criteria, and architectural decisions. The plan is written to a
transit file that Claude can pick up.

```
You: "I need a user authentication system with OAuth2"
Gemini -> transit/plan-auth-system.md (structured plan with tasks)
```

### 2. Implement Phase (Claude)

Claude reads the plan, picks tasks in priority order, creates feature branches,
writes code, runs builds, and creates pull requests. Claude can dispatch specialized
agents (backend, frontend, security) for domain-specific work.

```
Claude reads transit/plan-auth-system.md
Claude -> feat/auth/oauth2-provider (branch with implementation)
Claude -> PR #42 (ready for review)
```

### 3. Debug Phase (Claude + Codex)

When builds fail or bugs surface, Claude diagnoses the issue. For parallel validation
or sandboxed testing, Codex agents run isolated checks. The fix cycle continues until
CI passes.

```
CI fails on PR #42
Claude -> diagnoses type error in auth middleware
Claude -> fix commit, CI re-runs
Codex -> validates fix in sandbox (parallel)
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
