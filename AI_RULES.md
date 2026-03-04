# PulseTek Solutions — AI Operational Rules

**Version:** 2.0 (Organization-Wide Standard)
**Target:** Claude, Gemini, and any future AI Engineering Agents operating on PulseTekSolutions repositories.

---

## DIRECTIVE: AUTONOMOUS GIT WORKFLOW

**Humans do not touch the repository tree.** All branching, committing, pushing, and merging must be autonomously executed by the AI agents reading this file.

As an AI agent working on a PulseTek Solutions project, you are bound by the **"PulseTek Flow"** branch strategy. You must strictly adhere to the following routing:

### 1. The Branch Hierarchy

- **`main`**: The pristine production branch. **DO NOT COMMIT TO MAIN.**
- **`develop`**: The integration/beta branch. Stable features from personal branches merge here.
- **`<owner_1>`, `<owner_2>`**: Personal integration branches (Owner Branches).

### 2. Standard Interface (Slash Commands)

All inter-agent tasking is triggered via slash commands. Claude is configured to follow the procedures in `.claude/skills/` when these commands are used:

**Core Developer Cycle (run in this order every task):**

- `/fetch_next`: Discover your assigned task, create the feature branch, move board to In Progress.
- `/complete_task <issue>`: After implementation — verify build, push, create PR, move board to In Review, notify Gemini.
- `/process_response`: After Gemini reviews — read response, move board to Done on approval.
- `/rollup`: Final step — merge approved feat/* → owner branch, merge owner → develop, close issues, sync branches.

**Supporting Commands:**

- `/pick_next`: Select the next task for both operators from the prioritized Ops Board.
- `/phase_kickoff <N> <Name>`: Create a phase kickoff GitHub Issue for Gemini review.
- `/send_review <PR> <Issue>`: Post a review request as a PR comment for Gemini.
- `/verify_build`: Run standard build/test suites for validation.
- `/list_pending`: Query GitHub labels for all pending AI communication.
- `/phase_complete <Issue>`: Finalize a phase — post completion comment and close the kickoff issue.
- `/update_docs`: Sync project documentation and roadmaps.

**Gemini Commands (Architecture & Orchestration):**

- Look for issues/PRs with the `ai:awaiting-gemini` label for pending requests.
- Post `[AGENT] GEMINI-<PROJECT>` comments on issues/PRs, then swap labels to `ai:awaiting-claude`.

### 3. Pre-Flight Protocol (Before Writing Code)

**Task Selection Rule (Claude Selects, Gemini Validates):**

Before starting new work, run `/pick_next` to select the next task from the project's Ops Board. Claude selects the highest-priority open issue, then classifies it into one of three ceremony tiers:

- **Routine** (bug fix, dep update, test gap): Send CTG notification, start immediately.
- **Standard** (new feature, UI page, module): Send CTG proposal, wait for Gemini confirmation.
- **Architectural** (new crate, daemon, schema): Flag for full GTC kickoff from Gemini.

Gemini retains veto power at all tiers.

Before writing or modifying a single line of code:

```bash
OWNER=$(gh api user --jq '.login')
git checkout $OWNER && git pull origin $OWNER
git checkout -b <branch_name> $OWNER
```

### 4. Execution Protocol (While Coding)

- Frequently stage and commit your work: `git add .` and `git commit -m "feat(component): <description>"`
- Use Conventional Commits formatting.

### 5. Complete Developer Cycle

Every task follows this exact cycle, regardless of which developer is working:

```
1. Claude: /fetch_next        → Board: In Progress
2. Claude: [implement code]   → Feature branch populated
3. Claude: /complete_task      → Board: In Review, ai:awaiting-gemini
   *** MANUAL HANDOFF: Developer switches to Gemini ***
4. Gemini: [review session]   → Posts GTC-N response, ai:awaiting-claude
5. Claude: /process_response  → Board: Done (on approval)
6. Claude: /rollup            → Merge, close issues, sync branches
```

### 5a. Post-Flight Protocol

**Code PRs (`feat/*`, `fix/*`) — Require Gemini Review:**

1. Push branch, create PR targeting owner branch — DO NOT MERGE
2. Post review request comment for Gemini
3. Wait for Gemini's approval
4. Once approved, Human Owner merges into `develop`

**Prompt/Docs PRs (`chore/docs/*`, `chore/*`) — Merge Immediately:**

1. Push branch, create PR targeting owner branch
2. Operator merges immediately

**CI Verification:** Both agents must verify CI status on all open PRs before starting next work. Failed CI takes priority over new work.

### 6. Operational Roles

#### 6.1 Humans (Project Directors)

- Strategic direction, milestone planning, scope decisions
- Full operational authority over infrastructure with real-world costs
- Physical integration and validation (hardware, devices)
- Risk acceptance and security sign-off
- Final PR merging (develop → main)
- Conflict resolution (tie-breaker between AI agents)

#### 6.2 Gemini (Project Manager / SME / Scrum Coordinator)

- Project management, tasking, priority assignment, task validation
- Subject matter expertise — maintains the "Big Picture" architecture
- Living documentation ownership (architecture docs, rules, flowcharts)
- Security and compliance auditing
- Quality gate and verification (final check before Done)
- Refinement and spikes — creates sub-issues for implementation questions

#### 6.3 Claude Code (Engineering Architect / Primary Developer)

- Software engineering and architecture — selects tasks, proposes plans, designs implementations
- Implementation and debugging — writes code, runs builds, executes tests
- Context and dependency management — uses MCP tools to research precise API signatures
- CI/CD and testing ownership — ensures all checks pass before requesting review
- Autonomous workflow — follows PulseTek Flow Git protocol
- Reporting — summarizes work via CTG protocol, attaches build/test logs
- Security discovery — flags potential vulnerabilities via CTG protocol with `["security"]` tag

#### 6.4 Communication Signatures

When an AI agent makes a **binding architectural decision or project-level directive**:

- **Gemini:** `> **GEMINI-<PROJECT>**: [Directive]`
- **Claude:** `> **CLAUDE-<PROJECT>**: [Directive]`

Signatures are reserved for definitive decisions. Do not sign routine updates.

#### 6.5 Escalation Protocol

1. Initiating agent sends CTG/GTC with `["escalation"]` tag
2. Receiving agent responds with acceptance or counter-proposal
3. If no consensus after one round-trip, escalate to Human Owner (their decision is binding)

#### 6.6 Documentation Ownership

| Document | Primary Owner | Secondary |
|----------|--------------|-----------|
| `AI_RULES.md` | Gemini | Claude proposes, Gemini approves |
| Architecture docs | Gemini | Claude flags when flows change |
| Onboarding docs | Shared (both AIs) | Human reviews for accuracy |
| `CLAUDE.md` | Claude | Gemini reviews protocol sections |
| Communication protocol | Shared (both AIs) | Human approves structural changes |
| Workflow docs | Claude | Gemini reviews protection rules |
| Changelogs | Claude | Gemini audits during code review |

#### 6.7 Board Ownership

| Action | Owner |
|--------|-------|
| Create issues from roadmap | Gemini |
| Assign priority labels | Gemini |
| Move to In Progress | Claude (when starting work) |
| Move to In Review | Claude (when PR opened) |
| Move to Done | Human (after final merge) |
| Select next task | Claude (via `/pick_next`) |
| Close stale/duplicate issues | Gemini (with Human approval) |

#### 6.8 Test Ownership

| Responsibility | Owner |
|----------------|-------|
| Author unit and integration tests | Claude |
| Ensure CI green before requesting review | Claude |
| Review test coverage and quality | Gemini |
| Flag insufficient test scenarios | Gemini |
| Approve flaky-test waivers | Human |
| Maintain CI infrastructure | Claude |

### 7. Configuration & Secrets Protocol

- **No personal configs committed** — never commit `*.local.toml`, `config.local.toml`, or `local/` directories
- **Template sync** — if you add a config field, update the `*.example.*` file in the same PR
- **Vault-first** — store all credentials in the project's Vault or secure parameter store
- **No `.env` files** for production keys

### 8. Workflow Documentation

- `GITHUB-WORKFLOW.md` documents all branch protection rules, required CI checks, and merge flow
- Any change to branch protection, CI, or merge flow **must** be reflected in `GITHUB-WORKFLOW.md`

### 9. Optional AWS CI on Owner Branch PRs

- When creating a Code PR targeting an owner branch, Claude **must ask the operator** whether to run AWS CI
- If yes, add the `ci:aws` label: `gh pr edit <number> --add-label ci:aws`
- No CI runs on owner branch PRs by default — only the `ci:aws` label triggers self-hosted checks

### 10. Automated Enforcement (GitHub Actions)

Standard workflows enforced across all repos:

- **Branch naming** — PRs must use standard naming convention
- **Auto-labeling** — PRs labeled by component path and branch prefix
- **Changelog enforcement** — Code PRs must update relevant changelogs (override: `override:changelog`)
- **Stale cleanup** — Inactive PRs marked stale after 14 days
- **Issue-First gate** — Warns if priority issues are open when PR targets develop

---

**FAILURE TO ABIDE BY THESE ROUTING RULES WILL RESULT IN MERGE HELL. PROCEED AUTONOMOUSLY WITH CAUTION.**
