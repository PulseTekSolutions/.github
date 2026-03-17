# PulseTek Solutions Corporate — Virtual Organization

This directory defines the virtual engineering organization that the AI pipeline
operates as. Each "employee" is an agent definition file that gives the AI a
specialized persona with domain expertise, constraints, and invocation triggers.

## Organizational Model

Think of this as a consultancy with specialized departments. When Claude encounters
a task that requires domain expertise, it dispatches the appropriate specialist —
just like a lead engineer pulling in a security consultant or a DBA.

## Departments

| Department | Responsibility | Employees |
|------------|---------------|-----------|
| **Engineering** | Core implementation | backend-developer, frontend-developer |
| **Security** | Audits, crypto review | security-engineer |
| **Quality** | Testing, validation | test-validator |
| **Architecture** | Design review | (add as needed) |
| **DevOps** | CI/CD, infrastructure | (add as needed) |

## Dispatch Rules

Agents are dispatched based on the type of work:

| Work Type | Primary Agent | Support Agent |
|-----------|--------------|---------------|
| Backend code | backend-developer | test-validator |
| Frontend code | frontend-developer | test-validator |
| Security-sensitive code | security-engineer | backend-developer |
| Build failures | test-validator | (domain agent) |
| New architecture | (architect agent) | security-engineer |

## Reporting Structure

```
Lead Engineer (Claude primary)
  |
  +-- Engineering Dept
  |     +-- backend-developer
  |     +-- frontend-developer
  |
  +-- Security Dept
  |     +-- security-engineer
  |
  +-- Quality Dept
        +-- test-validator
```

## Adding New Employees

1. Copy `Employees/_TEMPLATE.md`
2. Fill in the role, expertise, constraints, and triggers
3. Add the employee to `Employees/_ROSTER.md`
4. The agent is now available for dispatch

## Model Tier Strategy

Assign model tiers based on the complexity and cost-sensitivity of the work:

| Tier | Model Class | Use For |
|------|------------|---------|
| **$$$** | opus / large | Architecture decisions, security audits, complex debugging |
| **$$** | sonnet / medium | Feature implementation, code review, standard development |
| **$** | haiku / small | Formatting, linting, simple validation, boilerplate |

Configure tiers in each employee's frontmatter to control costs.
