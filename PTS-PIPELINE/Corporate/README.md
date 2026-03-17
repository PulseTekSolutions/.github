# PulseTek Solutions Corporate — Virtual Organization

This directory defines the virtual engineering organization that the AI pipeline
operates as. Each "employee" is an agent definition file that gives the AI a
specialized persona with domain expertise, constraints, and invocation triggers.

## Organizational Model

Think of this as a consultancy with specialized departments. When Claude encounters
a task that requires domain expertise, it dispatches the appropriate specialist —
just like a lead engineer pulling in a security consultant or a DBA.

## Departments (57 Agents)

| Department | Count | Responsibility | Key Employees |
|------------|-------|---------------|---------------|
| **Implementation** | 5 | Zone-routed code implementation | backend-developer, frontend-developer, mobile-expert, implement-1, parallel-impl |
| **Security & Compliance** | 5 | Audits, crypto, legal review | security-engineer, crypto-auditor, firewall-engineer, legal-counsel, red-team-operator |
| **Infrastructure** | 4 | CI/CD, cloud, networking | infra-ops, cloud-troubleshooter, network-engineer, emulator-expert |
| **Research** | 1 | Domain calibration | domain-researcher |
| **Zone Consultants** | 3 | Per-zone architecture expertise | zone-a-consultant, zone-b-consultant, zone-c-consultant |
| **Workflow Operations** | 14 | Build, CI, merge, rollup, docs | fix-build-1, fix-ci, check-ci-1, create-rollup-pr, auto-merge, test-validator, doc-keeper |
| **AI Communication** | 7 | External reviewer coordination | invoke-gemini, gemini-review, gemini-postmortem, wait-gemini |
| **Troubleshooting** | 6 | Fix attempts, doc lookup | attempt-1, attempt-2, apply-known-fix, read-docs, codex-isolation, knowledge-feedback |
| **Escalation** | 7 | Domain experts (2-attempt rule) | agent-zone-a, agent-zone-b, agent-zone-c-be, agent-zone-c-fe, agent-cross-zone, agent-crypto, agent-infra |
| **Planning** | 5 | Brainstorm consultation | domain-analysis, plan-synthesis, employee-consult-single/multi/arch |

## Dispatch Rules

Agents are dispatched based on the type of work:

| Work Type | Primary Agent | Support Agent |
|-----------|--------------|---------------|
| Backend code | backend-developer | test-validator |
| Frontend code | frontend-developer | test-validator |
| Mobile/embedded code | mobile-expert | test-validator |
| Security-sensitive code | security-engineer | crypto-auditor |
| Build failures | fix-build-1 | test-validator |
| CI failures | fix-ci | check-ci-1 |
| Cross-zone issues | agent-cross-zone | (domain agents) |
| Documentation | doc-keeper | (domain agent) |

## Reporting Structure

```
Lead Engineer (Claude primary)
  |
  +-- Implementation Dept (5)
  |     +-- backend-developer, frontend-developer, mobile-expert
  |     +-- implement-1 (mixed-zone), parallel-impl (orchestrator)
  |
  +-- Security Dept (5)
  |     +-- security-engineer, crypto-auditor, firewall-engineer
  |     +-- legal-counsel, red-team-operator
  |
  +-- Infrastructure Dept (4)
  |     +-- infra-ops, cloud-troubleshooter
  |     +-- network-engineer, emulator-expert
  |
  +-- Zone Consultants (3)
  |     +-- zone-a, zone-b, zone-c consultants
  |
  +-- Workflow Ops (14) + AI Comms (7)
  |     +-- Build/CI/merge/rollup agents
  |     +-- Gemini coordination agents
  |
  +-- Troubleshooting (6) + Escalation (7)
  |     +-- Fix attempts, domain experts
  |
  +-- Planning (5)
        +-- Analysis, synthesis, consultation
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
| **$** | haiku / small | Formatting, linting, simple validation, polling |

Configure tiers in each employee's frontmatter to control costs.
