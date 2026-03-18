# {Project Name}

{One-line project description.}

## Output Format

Always include a **TL;DR** at the top of every response summarizing the key point
in 1-2 sentences.

## Architecture

| Component | Role | Stack | Location |
|-----------|------|-------|----------|
| **{Component A}** | {role} | {languages/frameworks} | `{path}/` |
| **{Component B}** | {role} | {languages/frameworks} | `{path}/` |
| **{Component C}** | {role} | {languages/frameworks} | `{path}/` |

Shared libraries: `shared/` — {description of shared code}.

## Build Commands

```bash
# Backend
{backend-build-command}

# Frontend
{frontend-build-command}

# Dev server
{dev-server-command}
```

## Conventions

- **Naming:** {language-specific naming conventions}
- **Error handling:** {error handling approach — e.g., thiserror for libraries, anyhow for apps}
- **Logging:** {logging framework and conventions}
- **Testing:** {test framework and patterns}

## Troubleshooting Sessions (Auto-Detected)

When a user describes a problem to fix that isn't part of a GitHub Issue task, Claude MUST automatically invoke `/debug` to start a tracked session. Detection signals:
- User describes something broken, failing, or erroring
- User asks to fix, debug, or troubleshoot something
- Work is NOT part of `/implement` pipeline

### Troubleshooting Discipline

1. **Read docs before writing code** — check `TROUBLESHOOTING.md`, `SYSTEM_BEHAVIOR.md`, module docs, and CHANGELOGs first. The answer may already exist.
2. **2-attempt escalation rule** — after 2 failed attempts, STOP and spawn the relevant domain agent(s):
   - Component A (backend) → `zone-a-consultant` / `backend-developer`
   - Component B (secondary) → `zone-b-consultant` / `domain-expert`
   - Component C backend → `zone-c-consultant` / `backend-developer`
   - Component C frontend → `zone-c-consultant` / `frontend-developer`
   - Security → `security-engineer` / `crypto-auditor` | Infra/CI → `infra-ops` / `fix-build`
   - Cross-component → spawn multiple in parallel
3. **Verify after every fix** — run `/verify-build` or `test-validator` to confirm no regressions
4. **Log everything** — attempts, agent consultations, and verification results all go in the session log

Claude logs attempts implicitly as it works. Before committing, `/debug --rollup` extracts CHANGELOG and TROUBLESHOOTING entries automatically.

## Git Workflow

Detect operator at session start: `gh api user --jq '.login'` → owner branch. Branch from owner branch, PR back to it. Never commit directly to `main` or `develop`. Full details in `PTS-PIPELINE/AI-TOOLS/claude/rules/git-workflow.md`.

Branch names: `feat/<operator>/<component>/<name>`, `fix/<operator>/<component>/<name>`, `chore/docs/<name>`

## Developer Cycle (Batch Mode)

```
/brainstorm → [Human approves plan] → /plan-to-milestone → /implement → [Complete]
```

Three workflows cover the full lifecycle:

- **`/brainstorm`** — Ideation: capture idea → employee consultation → Codex impact → Gemini review → human approval → create milestone
- **`/implement`** — Full pipeline: pick_next (batch) → fetch_next → parallel implementation → merge to owner → rollup PR → CI → auto-merge → Gemini CLI review → close issues → phase check
- **`/debug`** — Troubleshooting: docs check → Codex isolation → 2-attempt rule → domain escalation → verify → knowledge feedback → Gemini post-mortem

For **Standard/Architectural** plans, use `/brainstorm` or `/plan-to-milestone` to create a GitHub Milestone with linked Issues. For **Routine** tasks, skip straight to `/implement`.

**Batch mode**: `/implement` picks multiple non-conflicting tasks, implements them in parallel on separate feature branches, merges all to the owner branch, then creates ONE rollup PR to `develop` where full CI runs. Gemini reviews the batch rollup, not individual task PRs. Claude auto-merges to `develop` after CI passes.

**Worktree isolation**: All parallel implementation agents MUST use `isolation: "worktree"` when spawned via the Agent tool. This gives each agent its own isolated copy of the repo, preventing branch-switching conflicts when multiple agents work simultaneously. Without this, parallel agents corrupt each other's git state.

## Implementation Gate (MANDATORY — Hard Stop)

**Claude MUST NOT write, edit, or generate implementation code unless ONE of these conditions is true:**

1. An `/implement` pipeline is actively running (Issues exist, branch created by `/fetch-next`)
2. A `/debug` troubleshooting session is actively running
3. The operator EXPLICITLY says "skip the workflow", "just implement it", or "raw mode"
4. The task is prompt/docs-only (`chore/docs/*`) — no application code

**If the user provides a plan, brainstorm output, or says "implement this":**
→ Route to `/brainstorm` (or `/plan-to-milestone` if brainstorm is already done)
→ NEVER start writing code — a plan is an INPUT to the workflow, not a signal to code

**Violation of this gate is a critical workflow failure.** It bypasses Gemini review, milestone tracking, issue creation, ceremony assessment, and board updates.

## Skills

**All skills are automated** via the 3 workflows:

| Skill | Invoked By | Purpose |
|-------|-----------|---------|
| `/pick-next` | implement | Select task batch for operator (smart batching) |
| `/fetch-next` | implement | Create feature branches for all batch tasks |
| `/phase-kickoff` | implement | Architectural tier design kickoff |
| `/update-docs` | implement | Sync CHANGELOG, module docs |
| `/verify-build` | implement | Full build validation |
| `/complete-task` | implement | Create PR, merge to owner (batch) or post review (standalone) |
| `/list-pending` | implement | Check AI communication status |
| `/process-response` | implement | Read Gemini's batch review, update labels |
| `/rollup` | implement | Create rollup PR owner → develop, auto-merge after CI |
| `/phase-complete` | implement | Finalize development phase |
| `/plan-to-milestone` | brainstorm | Convert plan → GitHub Milestone + Issues |

**On-demand (not in automated pipeline):**
- `/debug` — Troubleshooting session tracking + doc rollup (auto-triggered)

## PTS-PIPELINE

All AI workflow infrastructure lives in `PTS-PIPELINE/`:

```
PTS-PIPELINE/
├── Corporate/Employees/     ← Agent definitions (shared by Claude, Gemini, Codex)
├── AI-TOOLS/claude/         ← commands, rules, skills, hooks
├── AI-TOOLS/gemini/         ← Gemini instructions and policies
├── AI-TOOLS/codex/          ← Codex instructions and config
└── transit/                 ← Ephemeral context handoff between tools (.gitignored)
```

Claude accesses these via directory junctions: `.claude/agents/` → `PTS-PIPELINE/Corporate/Employees/`, etc.

## Rules & Agents

- **Rules:** `PTS-PIPELINE/AI-TOOLS/claude/rules/` — scoped rule files (global, per-component, git-workflow, ai-comms, security, documentation, deployment, ci-compliance, etc.)
- **Agents:** `PTS-PIPELINE/Corporate/Employees/` — specialized agents, ALL automatically invoked by the 3 workflows
- **Hooks:** Component boundary guard (`PTS-PIPELINE/AI-TOOLS/claude/hooks/`) prevents cross-component contamination on Edit/Write

Agent categories: implementation (zone-routed), security (security-engineer, crypto-auditor), build/CI (fix-build, fix-ci, check-ci, test-validator), troubleshooting (cloud-troubleshooter), workflow (preflight-check, wait-gemini, list-pending, preview-rollup, resolve-conflicts), domain consultants (zone-a-consultant, zone-b-consultant, zone-c-consultant, doc-keeper, infra-ops)

## Documentation Requirements (Mandatory — blocks PR merge)

After EVERY implementation task, the `/update-docs` skill MUST run before `/complete-task`. Missing documentation updates will be flagged by Gemini during batch review.

1. Update `docs/{component}/development/CHANGELOG.md` (Keep a Changelog format)
2. Update module docs when public APIs change
3. Update `docs/ONBOARDING.md` if project state changes

### Guide Updates
- New/changed commands or UI pages → update User Guide + API Reference
- New/changed infrastructure, deployment, or provisioning → update Admin Guide
- New/changed system behavior or cross-component flows → update System Behavior + Integration Map
- New error handling or failure modes → update Troubleshooting
- New doc files created → update Index
- Guides grow incrementally — fill in the relevant section, don't leave TBD for implemented features

### Agent Reference Protocol
All agents must consult documentation before implementation and update it after. See `PTS-PIPELINE/AI-TOOLS/claude/rules/documentation.md` for the full protocol.

## Key References

- **[Project Board]** — Source of truth for tasking
- `docs/` — Documentation hub (single entry point for all docs)
- `docs/ONBOARDING.md` — Developer onboarding + current project state
- `docs/SYSTEM_BEHAVIOR.md` — How things are supposed to work (authoritative)
- `AI_RULES.md` — Full workflow spec + agent roles
- `docs/AI_COMMS_PROTOCOL.md` — AI communication protocol
