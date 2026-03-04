# PulseTek Solutions

Software development organization using **AI-powered dual-agent workflows** across all projects.

## Development Model

Every PulseTek Solutions project uses the same development lifecycle:

- **Claude Code** (CLI) — Full Engineering Architect & Primary Developer
- **Gemini** (Antigravity IDE) — Project Manager, SME & Scrum Coordinator
- **Human Operators** — Project Directors & Final Decision Makers

All projects follow **PulseTek Flow** — a hierarchical git strategy with PR-first development, AI code review, and automated board management.

## Projects

| Project | Description | Stack |
|---------|-------------|-------|
| [SENTINEL](https://github.com/PulseTekSolutions/SENTINEL) | Forensic investigation platform — 3-Pod Topology | Rust, Tauri v2, React, gRPC |
| [MediaVaultPro](https://github.com/PulseTekSolutions/MediaVaultPro) | Media management application | .NET |
| [MediaVaultProLicensing](https://github.com/PulseTekSolutions/MediaVaultProLicensing) | License management server | .NET 9, PostgreSQL, AWS ECS |

## Standards

This `.github` repository contains organization-wide development policies:

- `CLAUDE.md` — Claude agent instructions (inherited by all repos)
- `GEMINI.md` — Gemini agent instructions (inherited by all repos)
- `AI_RULES.md` — Operational rules for all AI agents
- `docs/AI_COMMS_PROTOCOL.md` — Inter-agent communication protocol
- `docs/AI_GIT_WORKFLOW.md` — Git workflow standard
- `GITHUB-WORKFLOW.md` — Branch protection and CI standard
- `.claude/` — Shared agent config, skills, and hooks
- `ISSUE_TEMPLATE/` — Standard issue templates
- `PULL_REQUEST_TEMPLATE.md` — Standard PR format
- `labels.json` — Standard label set for all repos
