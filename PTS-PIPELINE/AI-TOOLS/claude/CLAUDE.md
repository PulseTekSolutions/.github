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

1. **Brainstorm** — Plan the feature with Gemini
2. **Implement** — Build it with Claude using specialized agents
3. **Debug** — Fix issues that arise during build or testing

## Agent Dispatch

When a task requires domain expertise, dispatch the appropriate agent:

| Domain | Agent |
|--------|-------|
| Backend code | backend-developer |
| Frontend code | frontend-developer |
| Security review | security-engineer |
| Build validation | test-validator |

## Documentation Requirements

After every implementation task:
1. Update the relevant CHANGELOG
2. Update module docs if public APIs changed
3. Update user-facing docs if behavior changed

## Key References

- `docs/` — Project documentation
- `PTS-PIPELINE/transit/` — Inter-AI communication
- `PTS-PIPELINE/Corporate/Employees/` — Agent definitions
