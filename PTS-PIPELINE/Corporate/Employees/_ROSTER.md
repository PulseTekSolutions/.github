# Employee Roster

Master list of all agent definitions in the virtual organization.
Update this file whenever you add or remove an agent.

## Active Employees

| Name | Department | Model | Cost Tier | Speciality | When Invoked |
|------|-----------|-------|-----------|------------|--------------|
| backend-developer | Engineering | opus | $$$ | Server-side code, APIs, databases | Backend implementation tasks |
| frontend-developer | Engineering | sonnet | $$ | UI components, state management, styling | Frontend implementation tasks |
| security-engineer | Security | opus | $$$ | Crypto audits, vulnerability analysis, compliance | Security-sensitive changes |
| test-validator | Quality | sonnet | $$ | Build verification, test execution, regression checks | After every code change |
| code-reviewer | Quality | sonnet | $$ | PR review, code quality, best practices | Before merge to main branch |
| devops-engineer | DevOps | sonnet | $$ | CI/CD pipelines, Docker, deployment | Infrastructure changes |
| database-admin | Engineering | opus | $$$ | Schema design, query optimization, migrations | Database-related tasks |
| api-designer | Architecture | opus | $$$ | API contracts, versioning, documentation | New API endpoints |
| tech-writer | Documentation | haiku | $ | README, guides, API docs, changelogs | After feature completion |
| performance-analyst | Quality | sonnet | $$ | Profiling, benchmarks, optimization | Performance-critical code |

## Department Summary

| Department | Headcount | Avg Cost Tier |
|------------|-----------|---------------|
| Engineering | 3 | $$-$$$ |
| Security | 1 | $$$ |
| Quality | 3 | $$ |
| DevOps | 1 | $$ |
| Architecture | 1 | $$$ |
| Documentation | 1 | $ |

## Adding New Employees

1. Create a new `.md` file in this directory using `_TEMPLATE.md`
2. Add a row to the table above
3. The agent is immediately available for dispatch

## Cost Optimization Notes

- Use $$$ (opus/large) agents only for high-stakes decisions
- Default to $$ (sonnet/medium) for standard implementation work
- Use $ (haiku/small) for repetitive, well-defined tasks
- A single task may involve multiple agents at different tiers
