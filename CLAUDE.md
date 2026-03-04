# PulseTek Solutions — Development Policy

**Scope:** Organization-wide. Inherited by all PulseTekSolutions repositories.
**Override:** Each repo's own `CLAUDE.md` adds project-specific architecture, build commands, and current state.

---

## AI-Powered Development Model

PulseTek Solutions uses a **dual-AI development workflow** across all projects:

- **Claude Code (CLI)** — Full Engineering Architect & Primary Developer
- **Gemini (Antigravity IDE)** — Project Manager, SME & Scrum Coordinator
- **Human Operators** — Project Directors & Final Decision Makers

All three roles are defined in `AI_RULES.md`. Every project follows the same developer cycle, communication protocol, and board management standards.

---

## Git Workflow (PulseTek Flow)

All projects use a **hierarchical branch strategy** with PR-first development. No local merges — always use Pull Requests.

### Branch Hierarchy

```
main              ← Production releases (locked down)
  └── develop     ← Integration branch (cross-approval required)
        ├── <owner_1>  ← Operator 1's working branch
        └── <owner_2>  ← Operator 2's working branch
```

### Owner Branch Detection

At the start of every session, detect the logged-in GitHub user:

```bash
OWNER=$(gh api user --jq '.login')
```

The result is your **owner branch** for the entire session. Always work from that branch or a feature branch derived from it — never work directly on `develop` or `main`.

### Pre-Flight (Before Writing Code)

```bash
git fetch origin
git checkout <owner_branch> && git pull origin <owner_branch>
git checkout -b <branch_name> <owner_branch>
```

### Branch Naming Convention

- Features: `feat/<owner>/<component>/<kebab-case>`
- Fixes: `fix/<owner>/<component>/<kebab-case>`
- Docs/Chores: `chore/docs/<kebab-case>` or `chore/<owner>/<component>/<kebab-case>`

### Two PR Types

**Code PRs** (`feat/*`, `fix/*`) — require Gemini review before merge:

1. Implement on feature branch, verify builds pass
2. `git push -u origin <branch_name>`
3. `gh pr create --base <owner_branch>` — DO NOT MERGE — hold for review
4. Ask the operator: "Do you want AWS CI on this PR?" — if yes, add `ci:aws` label
5. Post a review request comment for Gemini
6. Wait for Gemini's response (approval + next steps)
7. Once approved, the Human Owner merges into `<owner_branch>`, then creates a PR into `develop`

**Prompt/Docs PRs** (`chore/docs/*`) — merge immediately:

1. Create branch off `<owner_branch>`, commit changes
2. `git push -u origin <branch_name>`
3. `gh pr create --base <owner_branch>`
4. Operator merges immediately (these are messages, not code)

### Rules

1. **Always work from your owner branch.** Feature branches are created from and PR back into `<owner_branch>`. Never merge locally with `git merge`.
2. **Never commit directly to `main` or `develop`.** All code enters via PR.
3. **Code PRs are held** until Gemini reviews and approves. Do not ask the operator to merge before Gemini's approval.
4. **Prompt/Docs PRs merge immediately** — they are communication, not code changes.
5. **Verify CI on every PR before moving on.** Run `gh pr checks <number>`. Fix failures before starting new work.
6. **Update the project's Ops Board at every lifecycle stage.** Claude acts as Scrum Master.
7. If the operator explicitly says "merge it" or "push to main", execute their instruction — but default behavior is PR-first with Gemini review.

---

## Complete Developer Cycle

Every task follows this exact sequence — **identical for all developers and all projects**:

```
/fetch_next  →  [implement]  →  /complete_task  →  [switch to Gemini]  →  [Gemini reviews]  →  /process_response  →  /rollup
```

| Step | Who | Action | Board |
|------|-----|--------|-------|
| 1 | Claude | `/fetch_next` | In Progress |
| 2 | Claude | implement code | In Progress |
| 3 | Claude | `/complete_task <issue>` | In Review |
| — | *Developer* | switch to Antigravity IDE, ask Gemini to review | In Review |
| 4 | Gemini | review session | In Review |
| 5 | Claude | `/process_response` | Done |
| 6 | Claude | `/rollup` | Done + Issue Closed |

After `/rollup`: `develop` and owner branch are fully synced. Run `/fetch_next` to start the next task.

---

## GitHub Projects Board Management

Claude acts as **Scrum Master** — keeping the Ops Board updated at every lifecycle stage.

### Board Field Standard

Every project board uses these 3 custom fields:

| Field | Type | Standard Options |
|-------|------|-----------------|
| **Status** | Single Select | Backlog, To Do, In Progress (p1), In Progress (p2), In Review, Done |
| **Priority** | Single Select | HIGH, SECURITY, SAFETY, ROBUSTNESS, VERIFY |
| **Workflow Section** | Single Select | Project-specific (define in repo's CLAUDE.md) |

### Per-Task Lifecycle

| Event | Board Status |
|-------|-------------|
| Task assigned | To Do |
| `/fetch_next` run | In Progress (p1/p2) |
| `/complete_task` run | In Review |
| `/process_response` (approved) | Done |
| `/rollup` run | Done + Issue Closed |

### All 3 fields must be set on every board item.

Project-specific board IDs (Project ID, Field IDs, Option IDs) are cached in each repo's `memory/github-projects.md`.

---

## AI Communication Protocol

Claude and Gemini communicate via **GitHub Issue and PR comments**. See `docs/AI_COMMS_PROTOCOL.md` for the full protocol spec.

### Quick Reference

- **Check for Gemini responses:** `gh issue list --label "ai:awaiting-claude" --state open`
- **Post a comment for Gemini:** Use `gh issue comment` or `gh pr comment` with the `[AGENT] CLAUDE-<PROJECT>` blockquote header
- **Process a response:** Run `/process_response`
- **List all pending comms:** Run `/list_pending`
- **Exchange IDs:** CTG-NNN (Claude-to-Gemini), GTC-NNN (Gemini-to-Claude)
- **Labels:** `ai:awaiting-gemini`, `ai:awaiting-claude`, `ai:approved`, `ai:veto`

### Ceremony Tiers

| Tier | Criteria | Claude Action |
|------|----------|---------------|
| **Routine** | Bug fix, dep update, test gap, doc fix | Post comment, start immediately |
| **Standard** | New feature, UI page, module, API change | Post comment, wait for approval |
| **Architectural** | New crate, daemon, schema, cross-component protocol | Post comment, wait for full kickoff |

When uncertain between two tiers, default to the **higher** (more cautious) tier.

---

## Documentation Requirements (Company Policy)

After every implementation task, the implementing agent must:

1. **Update the relevant CHANGELOG.md** — Use Keep a Changelog format (Added, Changed, Fixed, etc.) in the project's docs structure.
2. **Update module docs when public APIs change** — If function signatures, exported types, or module interfaces change, update the corresponding module documentation. Read the actual source code — never guess signatures.
3. **Update onboarding/state docs** — After any work that changes project state, update "Current State" tables, dates, and phase information.
4. **Update infrastructure docs** — After any change to CI, deployment, or infrastructure configuration.

After every review, the reviewing agent (Gemini) must:

1. **Validate documentation was updated** as part of the code review
2. **Update architecture docs** on milestone boundaries
3. **Maintain living overview docs**

---

## Standard Labels

Every PulseTekSolutions repo uses this label set:

| Category | Labels |
|----------|--------|
| **AI State** | `ai:awaiting-gemini`, `ai:awaiting-claude`, `ai:approved`, `ai:veto` |
| **Operator Action** | `run-next:gemini`, `run-next:claude`, `run-next:implement`, `run-next:merge` |
| **Type** | `type:feature`, `type:fix`, `type:chore`, `type:phase-kickoff` |
| **Priority** | `priority:high`, `priority:security`, `priority:safety`, `priority:robustness`, `priority:verify` |
| **Owner** | `owner:p1`, `owner:p2` |
| **CI** | `ci:aws` |
| **Process** | `stale`, `pinned` |
| **Overrides** | `override:issue-gate`, `override:changelog` |

Component labels (`component:*`) are project-specific — define in each repo's label config.

---

## Conventions

- **No hardcoded secrets.** All keys go through a vault module or secure parameter store.
- **Conventional Commits** formatting for all commit messages.
- **CI verification** before requesting review — builds must pass locally.
- Run `gh api user --jq '.login'` to detect the current operator at session start.

---

## AI Skills (Slash Commands)

All projects share the same core developer cycle commands. Skill procedures are defined in `.claude/skills/`.

**Core cycle — use these every task, in order:**
- `/fetch_next` — Discover assigned task, create branch
- `/complete_task` — Post-implementation: PR, board update, notify Gemini
- `/process_response` — Read Gemini's response, update board
- `/rollup` — Merge approved work, close issues, sync branches

**Supporting commands:**
- `/pick_next` — Select tasks for operators from the Ops Board
- `/send_review` — Post a review request for Gemini
- `/list_pending` — List pending AI communication
- `/verify_build` — Run build/test validation
- `/phase_kickoff` — Start a new development phase
- `/phase_complete` — Finalize a development phase
- `/update_docs` — Synchronize documentation and roadmaps

---

## Project-Specific Overrides

Each repo's `CLAUDE.md` should define:

```markdown
## Architecture
(project-specific structure, crate/package layout)

## Build Commands
(project-specific build, test, lint commands)

## Project Board
- Project ID: PVT_...
- Board field IDs cached in memory/github-projects.md
- ntfy topic: (project-specific notification topic)

## Current State
(what's done, what's in progress, test counts, etc.)
```
