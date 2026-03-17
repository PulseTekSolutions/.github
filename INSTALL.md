# PTS-PIPELINE — Workstation Setup

Complete setup guide for getting the PTS-PIPELINE running on your development machine.

## Prerequisites

| Tool | Version | Purpose | Install |
|------|---------|---------|---------|
| **Node.js** | 18+ | Runtime for CLI tools | [nodejs.org](https://nodejs.org) |
| **Git** | 2.30+ | Version control | [git-scm.com](https://git-scm.com) |
| **GitHub CLI** | 2.0+ | PR/issue management | `winget install GitHub.cli` |
| **Claude CLI** | Latest | Primary implementation tool | `npm install -g @anthropic-ai/claude-code` |
| **Gemini CLI** | Latest | Planning and review tool | `npm install -g @anthropic-ai/gemini-cli` or see Google docs |
| **Codex CLI** | Latest | Sandboxed validation tool | `npm install -g @openai/codex` |
| **CC Workflow Studio** | Latest | MCP workflow orchestration | VS Code extension marketplace |

### Optional

| Tool | Purpose |
|------|---------|
| **Docker Desktop** | Container builds, cross-compilation |
| **VS Code** | Recommended editor with terminal integration |

## Step 1: Install Core Tools

### Windows (PowerShell — Run as Administrator)

```powershell
.\workflow-export\scripts\install-tools.ps1
```

### Linux / macOS (Bash)

```bash
chmod +x workflow-export/scripts/install-tools.sh
./workflow-export/scripts/install-tools.sh
```

The install script checks for Node.js first, then installs the three AI CLIs
and GitHub CLI.

## Step 2: Authenticate Each Tool

After installation, authenticate each CLI:

```bash
# Claude CLI
claude auth login

# Gemini CLI
gemini auth login

# GitHub CLI
gh auth login

# Codex CLI
codex auth login
```

## Step 3: Clone Your Repository

```bash
git clone https://github.com/{org}/{repo}.git
cd {repo}
```

## Step 4: Copy PTS-PIPELINE Into Your Repo

If you haven't already, copy the `workflow-export/` contents into your repo:

```bash
cp -r workflow-export/PTS-PIPELINE ./PTS-PIPELINE
```

## Step 5: Run the Setup Script

The setup script creates directory junctions (Windows) or symlinks (Unix) that
connect your `.claude/` directory to the PTS-PIPELINE structure.

### Windows

```cmd
workflow-export\scripts\setup-pipeline.cmd
```

### Linux / macOS

```bash
chmod +x workflow-export/scripts/setup-pipeline.sh
./workflow-export/scripts/setup-pipeline.sh
```

This script is **idempotent** — safe to run multiple times. It removes existing
junctions/symlinks before recreating them.

## Step 6: Verify Installation

```bash
chmod +x workflow-export/scripts/verify-setup.sh
./workflow-export/scripts/verify-setup.sh
```

Expected output:

```
[OK] Node.js found: v22.x.x
[OK] Claude CLI found
[OK] Gemini CLI found
[OK] Codex CLI found
[OK] GitHub CLI found
[OK] .claude/agents -> PTS-PIPELINE/Corporate/Employees
[OK] .claude/commands -> PTS-PIPELINE/AI-TOOLS/claude/commands
[OK] transit/ directory exists
[OK] All checks passed
```

## Step 7: Detect Operator Identity

The pipeline uses your GitHub username to determine your working branch:

```bash
gh api user --jq '.login'
```

This identity is used for branch naming (`feat/{operator}/...`) and task assignment.

## Step 8: Start Working

You're ready. Open your terminal in the repo root and try:

```bash
# Plan a new feature
claude /brainstorm

# Implement from a plan
claude /implement

# Debug a failing build
claude /debug
```

## Troubleshooting

| Problem | Solution |
|---------|----------|
| `claude: command not found` | Run `npm install -g @anthropic-ai/claude-code` and restart terminal |
| `gemini: command not found` | Check Gemini CLI install docs for your platform |
| Junction/symlink not working | Run setup script as Administrator (Windows) or check permissions (Unix) |
| `gh auth` fails | Run `gh auth login` and follow the browser flow |
| Node.js not found | Install from [nodejs.org](https://nodejs.org), restart terminal |

## Directory Structure After Setup

```
{repo}/
  .claude/
    agents/ -> PTS-PIPELINE/Corporate/Employees/   (junction/symlink)
    commands/ -> PTS-PIPELINE/AI-TOOLS/claude/commands/  (junction/symlink)
  PTS-PIPELINE/
    Corporate/
    AI-TOOLS/
    transit/
  CLAUDE.md -> PTS-PIPELINE/AI-TOOLS/claude/CLAUDE.md   (junction/symlink)
```
