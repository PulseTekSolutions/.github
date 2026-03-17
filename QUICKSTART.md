# PTS-PIPELINE — 5-Minute Quick Start

Get up and running in under 5 minutes.

## Prerequisites

You need Node.js 18+ and GitHub CLI already installed.

## Steps

### 1. Install the AI CLIs (2 min)

```bash
npm install -g @anthropic-ai/claude-code
npm install -g @openai/codex
# Gemini CLI: follow Google's install docs for your platform
```

### 2. Copy PTS-PIPELINE into your repo (10 sec)

```bash
cd your-repo
cp -r /path/to/workflow-export/PTS-PIPELINE ./PTS-PIPELINE
```

### 3. Run the setup script (10 sec)

**Windows:**
```cmd
workflow-export\scripts\setup-pipeline.cmd
```

**Mac/Linux:**
```bash
chmod +x workflow-export/scripts/setup-pipeline.sh
./workflow-export/scripts/setup-pipeline.sh
```

### 4. Authenticate (1 min)

```bash
claude auth login
gh auth login
codex auth login
```

### 5. Open VS Code and start brainstorming (30 sec)

```bash
code .
```

In the integrated terminal:

```bash
claude /brainstorm
```

Type your feature request when prompted. Gemini will create a structured plan,
and Claude will be ready to implement it.

## What Just Happened?

- The setup script linked `.claude/agents/` and `.claude/commands/` to the PTS-PIPELINE
- Claude CLI now discovers your agent definitions and slash commands automatically
- The `transit/` directory is ready for inter-AI communication files
- You have access to `/brainstorm`, `/implement`, and `/debug` workflows

## Next Steps

- Read [README.md](README.md) for the full pipeline overview
- Read [INSTALL.md](INSTALL.md) for detailed setup instructions
- Read [customization/README.md](customization/README.md) to tailor the pipeline to your project
