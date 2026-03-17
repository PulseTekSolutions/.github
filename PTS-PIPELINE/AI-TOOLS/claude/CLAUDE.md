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

When a user describes a problem to fix that isn't part of a tracked task, Claude MUST
automatically invoke `/debug` to start a tracked session. Detection signals:
- User describes something broken, failing, or erroring
- User asks to fix, debug, or troubleshoot something

### Troubleshooting Discipline

1. **Read docs before writing code** — check troubleshooting docs, system behavior docs, and CHANGELOGs first
2. **2-attempt escalation rule** — after 2 failed attempts, STOP and spawn the relevant domain agent(s)
3. **Verify after every fix** — run build validation to confirm no regressions
4. **Log everything** — attempts, agent consultations, and verification results

## Git Workflow

- Main branch: `main` (protected, production releases)
- Development branch: `develop` (integration, CI runs here)
- Feature branches: `feat/{component}/{name}`
- Fix branches: `fix/{component}/{name}`
- Always create PRs — never push directly to main or develop

## Developer Cycle

```
/brainstorm  -->  /implement  -->  /debug (if needed)
  (plan)          (build)          (fix)
```

Three slash-command workflows cover the full development lifecycle:

1. **`/brainstorm`** — Ideation and planning. Captures an idea, consults domain experts,
   runs impact analysis, synthesizes a plan, gets external review, and creates a milestone
   with linked issues. Uses 6 sub-agents (domain-analysis, employee-consult-single/multi/arch,
   plan-synthesis, gemini-review) plus Codex for impact analysis.

2. **`/implement`** — Full build pipeline. Picks a batch of non-conflicting tasks, creates
   feature branches, implements in parallel with worktree isolation, verifies builds, creates
   a rollup PR, runs CI, auto-merges, and invokes external review. Uses 13 sub-agents across
   ceremony gates, parallel implementation, CI monitoring, and review coordination.

3. **`/debug`** — Troubleshooting with escalation. Reads docs first, tries Codex isolation,
   makes 2 fix attempts, then escalates to domain-specific agents if still broken. Feeds
   lessons back into the knowledge base and runs a post-mortem review. Uses 13 sub-agents
   across documentation lookup, fix attempts, 7 domain escalation paths, and knowledge feedback.

## Agent System

The pipeline includes **57 specialized agents** organized into 10 departments:

| Department | Count | Purpose |
|------------|-------|---------|
| Implementation | 5 | Zone-routed code implementation |
| Security & Compliance | 5 | Audits, crypto, legal, red-team |
| Infrastructure | 4 | CI/CD, cloud, network, emulator |
| Research | 1 | Domain-specific calibration |
| Zone Consultants | 3 | Per-zone architecture expertise |
| Workflow Operations | 14 | Build, CI, merge, rollup, docs |
| AI Communication | 7 | External reviewer coordination |
| Troubleshooting | 6 | Fix attempts, doc lookup, isolation |
| Escalation | 7 | Domain experts for 2-attempt rule |
| Planning | 5 | Brainstorm consultation and synthesis |

See `PTS-PIPELINE/Corporate/Employees/_ROSTER.md` for the full agent list with model tiers.

### Agent Tool Tiers

Agents are restricted to only the tools they need:

| Category | Tools | Purpose |
|----------|-------|---------|
| **Read-only** | Read, Glob, Grep, Bash | Analysts, reviewers, consultants |
| **Write** | Read, Write, Glob, Grep, Bash | Synthesis, workflow automation |
| **Edit** | Read, Write, Edit, Glob, Grep, Bash | Implementation, fixes |

Add `tools:` to each agent's YAML frontmatter to enforce restrictions.

### Agent Cost Tiers

| Tier | Model Class | Use For |
|------|------------|---------|
| **$$$** | opus / large | Architecture decisions, security audits, complex debugging |
| **$$** | sonnet / medium | Feature implementation, code review, standard development |
| **$** | haiku / small | Formatting, linting, simple validation, polling |

## Workflow Permissions (`allowed-tools`)

Each workflow command specifies which tools it can use:

| Workflow | allowed-tools | Rationale |
|----------|--------------|-----------|
| `/brainstorm` | Read, Glob, Grep, Bash, Write, Agent, Skill, WebSearch, WebFetch | No Edit — brainstorm never modifies existing code |
| `/implement` | Read, Write, Edit, Glob, Grep, Bash, Agent, Skill, WebSearch, WebFetch | Most permissive — writes code, creates PRs |
| `/debug` | Read, Glob, Grep, Bash, Edit, Write, Agent, Skill | No WebSearch — focused investigation |

## Safety Hooks

Three PreToolUse hooks guard against common AI mistakes:

1. **Hallucination Guard** (`hooks/hallucination-guard.sh`)
   - Blocks Linux-only commands on Windows (systemctl, apt, etc.)
   - Warns on fabricated crate/package names
   - Warns on non-existent absolute paths

2. **Destructive Operation Guard** (`hooks/destructive-op-guard.sh`)
   - Blocks `git reset --hard`, `git push --force`, `git clean -f`
   - Blocks `rm -rf` on project directories
   - Blocks force-delete of protected branches

3. **Zone Boundary Guard** (`hooks/zone-boundary-guard.sh`)
   - Prevents cross-zone code contamination during edits
   - Enforces that agents only modify files in their assigned zone

## Documentation Requirements

After every implementation task:
1. Update the relevant CHANGELOG
2. Update module docs if public APIs changed
3. Update user-facing docs if behavior changed

## Key References

- `docs/` — Project documentation
- `PTS-PIPELINE/transit/` — Inter-AI communication
- `PTS-PIPELINE/Corporate/Employees/` — Agent definitions (57 agents)
- `PTS-PIPELINE/Corporate/Employees/_ROSTER.md` — Master agent roster
