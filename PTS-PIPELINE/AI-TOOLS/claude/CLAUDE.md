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

1. **Brainstorm** — Plan the feature with domain consultation and review
2. **Implement** — Build it with Claude using specialized agents in parallel
3. **Debug** — Fix issues with 2-attempt escalation rule

## Agent Dispatch

When a task requires domain expertise, dispatch the appropriate agent:

| Domain | Agent | Tools |
|--------|-------|-------|
| Backend code | backend-developer | Read, Write, Edit, Glob, Grep, Bash |
| Frontend code | frontend-developer | Read, Write, Edit, Glob, Grep, Bash |
| Security review | security-engineer | Read, Glob, Grep, Bash |
| Build validation | test-validator | Read, Glob, Grep, Bash |
| Documentation | tech-writer | Read, Write, Edit, Glob, Grep, Bash |
| Infrastructure | devops-engineer | Read, Write, Edit, Glob, Grep, Bash |

### Agent Tool Tiers

Agents are restricted to only the tools they need:

| Category | Tools | Purpose |
|----------|-------|---------|
| **Read-only** | Read, Glob, Grep, Bash | Analysts, reviewers, consultants |
| **Write** | Read, Write, Glob, Grep, Bash | Synthesis, workflow automation |
| **Edit** | Read, Write, Edit, Glob, Grep, Bash | Implementation, fixes |

Add `tools:` to each agent's YAML frontmatter to enforce restrictions.

## Workflow Permissions (`allowed-tools`)

Each workflow command specifies which tools it can use:

| Workflow | allowed-tools | Rationale |
|----------|--------------|-----------|
| `/brainstorm` | Read, Glob, Grep, Bash, Write, Agent, Skill, WebSearch, WebFetch | No Edit — brainstorm never modifies existing code |
| `/implement` | Read, Write, Edit, Glob, Grep, Bash, Agent, Skill, WebSearch, WebFetch | Most permissive — writes code, creates PRs |
| `/debug` | Read, Glob, Grep, Bash, Edit, Write, Agent, Skill | No WebSearch — focused investigation |

## Safety Hooks

Two PreToolUse hooks guard against common AI mistakes:

1. **Hallucination Guard** (`.claude/hooks/hallucination-guard.sh`)
   - Blocks Linux-only commands on Windows (systemctl, apt, etc.)
   - Warns on fabricated crate/package names
   - Warns on non-existent absolute paths

2. **Destructive Operation Guard** (`.claude/hooks/destructive-op-guard.sh`)
   - Blocks `git reset --hard`, `git push --force`, `git clean -f`
   - Blocks `rm -rf` on project directories
   - Blocks force-delete of protected branches

## Documentation Requirements

After every implementation task:
1. Update the relevant CHANGELOG
2. Update module docs if public APIs changed
3. Update user-facing docs if behavior changed

## Key References

- `docs/` — Project documentation
- `PTS-PIPELINE/transit/` — Inter-AI communication
- `PTS-PIPELINE/Corporate/Employees/` — Agent definitions
