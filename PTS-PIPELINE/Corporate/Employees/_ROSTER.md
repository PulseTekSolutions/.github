# Employee Roster

Master list of all agent definitions in the virtual organization.
Update this file whenever you add or remove an agent.

## Active Employees

### Implementation Agents

| # | Name | Model | Cost | Speciality | When Invoked |
|---|------|-------|------|------------|--------------|
| 1 | backend-developer | opus | $$$ | Server-side code, APIs, databases | Backend implementation tasks |
| 2 | frontend-developer | sonnet | $$ | UI components, state management, styling | Frontend implementation tasks |
| 3 | mobile-expert | opus | $$$ | Mobile SDK, platform internals | Mobile platform tasks |
| 4 | implement-1 | opus | $$$ | Mixed-zone, cross-zone implementation | Zone Router (Mixed) |
| 5 | parallel-impl | opus | $$$ | Parallel batch task orchestration | Batch implementation pipeline |

### Security & Compliance Agents

| # | Name | Model | Cost | Speciality | When Invoked |
|---|------|-------|------|------------|--------------|
| 6 | security-engineer | opus | $$$ | NIST, FIPS, OWASP, compliance | Security-sensitive changes |
| 7 | crypto-auditor | opus | $$$ | Crypto algorithms, key management | Crypto domain review |
| 8 | firewall-engineer | opus | $$$ | SG rules, iptables, NACLs, WAF | Cloud provisioning / network audit |
| 9 | legal-counsel | opus | $$$ | FRE, Daubert, chain of custody | Forensics domain review |
| 10 | red-team-operator | opus | $$$ | Offensive toolchain, anti-detection | Toolchain validation |

### Infrastructure Agents

| # | Name | Model | Cost | Speciality | When Invoked |
|---|------|-------|------|------------|--------------|
| 11 | infra-ops | opus | $$$ | CI/CD, Docker, cross-compile, cloud | Build failures, infra tasks |
| 12 | cloud-troubleshooter | opus | $$$ | Cloud APIs, live diagnostics | Cloud debugging |
| 13 | network-engineer | opus | $$$ | VPN, tunnels, port forwarding | Network tasks |
| 14 | emulator-expert | opus | $$$ | Cloud emulator provisioning, debugging | Virtual device debugging |

### Research Agents

| # | Name | Model | Cost | Speciality | When Invoked |
|---|------|-------|------|------------|--------------|
| 15 | domain-researcher | opus | $$$ | Simulation calibration, research | Domain-specific calibration |

### Zone Consultants

| # | Name | Model | Cost | Speciality | When Invoked |
|---|------|-------|------|------------|--------------|
| 16 | zone-a-consultant | opus | $$$ | Zone A backend/daemon architecture | Debug escalation (Zone A) |
| 17 | zone-b-consultant | opus | $$$ | Zone B mobile/device architecture | Debug escalation (Zone B) |
| 18 | zone-c-consultant | opus | $$$ | Zone C GUI/desktop architecture | Debug escalation (Zone C) |

### Workflow Operations Agents

| # | Name | Model | Cost | Speciality | When Invoked |
|---|------|-------|------|------------|--------------|
| 19 | preflight-check | sonnet | $$ | Pre-implementation validation | Before implementation |
| 20 | test-validator | sonnet | $$ | Build + test verification | After every code change |
| 21 | doc-keeper | sonnet | $$ | Documentation sync | After implementation |
| 22 | fix-build-1 | opus | $$$ | Build failure remediation | Build failures |
| 23 | fix-ci | sonnet | $$ | CI pipeline troubleshooting | CI failures |
| 24 | fix-full-build | opus | $$$ | Cross-task build conflict resolution | Owner branch build failure |
| 25 | check-ci-1 | haiku | $ | CI status polling | After rollup PR |
| 26 | check-ci-retry | haiku | $ | CI retry polling | After CI fix |
| 27 | create-rollup-pr | sonnet | $$ | Rollup PR creation | After batch tasks merged |
| 28 | post-batch-review | sonnet | $$ | Batch review request | After rollup PR created |
| 29 | auto-merge | sonnet | $$ | Auto-merge and close issues | After CI passes |
| 30 | close-issues | sonnet | $$ | Close issues after approval | After Gemini approval |
| 31 | preview-rollup | haiku | $ | PR review preview | Before rollup |
| 32 | resolve-conflicts | opus | $$$ | Git conflict resolution | Merge conflicts |

### AI Communication Agents

| # | Name | Model | Cost | Speciality | When Invoked |
|---|------|-------|------|------------|--------------|
| 33 | invoke-gemini | opus | $$$ | Gemini CLI batch review | Batch code review |
| 34 | gemini-review | opus | $$$ | Gemini PM/architecture assessment | Plan review |
| 35 | gemini-postmortem | sonnet | $$ | Gemini post-mortem review | After debug fix |
| 36 | wait-gemini | haiku | $ | Gemini response polling | Standard-tier tasks |
| 37 | wait-gemini-1 | haiku | $ | Gemini batch approval | Batch approval |
| 38 | list-pending-1 | haiku | $ | Pending comms listing | Before processing |
| 39 | list-pending-final | haiku | $ | Final comms status | End of pipeline |

### Troubleshooting & Debugging Agents

| # | Name | Model | Cost | Speciality | When Invoked |
|---|------|-------|------|------------|--------------|
| 40 | attempt-1 | opus | $$$ | First fix attempt | Debug pipeline |
| 41 | attempt-2 | opus | $$$ | Second fix attempt (different approach) | After attempt-1 fails |
| 42 | apply-known-fix | sonnet | $$ | Apply documented solution | Known issue found in docs |
| 43 | read-docs | sonnet | $$ | Documentation lookup | Before fix attempts |
| 44 | codex-isolation | sonnet | $$ | Codex CLI bug tracing | Before fix attempts |
| 45 | knowledge-feedback | opus | $$$ | Feed lessons into knowledge base | After fix verified |

### Escalation Agents (2-attempt rule)

| # | Name | Model | Cost | Speciality | When Invoked |
|---|------|-------|------|------------|--------------|
| 46 | agent-zone-a | opus | $$$ | Zone A domain expert | 2 failed attempts (Zone A) |
| 47 | agent-zone-b | opus | $$$ | Zone B domain expert | 2 failed attempts (Zone B) |
| 48 | agent-zone-c-be | opus | $$$ | Zone C backend expert | 2 failed attempts (Zone C BE) |
| 49 | agent-zone-c-fe | opus | $$$ | Zone C frontend expert | 2 failed attempts (Zone C FE) |
| 50 | agent-cross-zone | opus | $$$ | Cross-zone expert | 2 failed attempts (multi-zone) |
| 51 | agent-crypto | opus | $$$ | Crypto/security expert | 2 failed attempts (crypto) |
| 52 | agent-infra | opus | $$$ | Infrastructure expert | 2 failed attempts (infra) |

### Planning & Consultation Agents

| # | Name | Model | Cost | Speciality | When Invoked |
|---|------|-------|------|------------|--------------|
| 53 | domain-analysis | sonnet | $$ | Scope/component analysis | Brainstorm pipeline |
| 54 | plan-synthesis | opus | $$$ | Implementation plan creation | Brainstorm pipeline |
| 55 | employee-consult-single | opus | $$$ | Single-zone consultation | Single-zone changes |
| 56 | employee-consult-multi | opus | $$$ | Multi-zone consultation | Multi-zone changes |
| 57 | employee-consult-arch | opus | $$$ | Full architectural consultation | Architectural changes |

## Department Summary

| Department | Headcount | Avg Cost Tier |
|------------|-----------|---------------|
| Implementation | 5 | $$-$$$ |
| Security & Compliance | 5 | $$$ |
| Infrastructure | 4 | $$$ |
| Research | 1 | $$$ |
| Zone Consultants | 3 | $$$ |
| Workflow Operations | 14 | $-$$$ |
| AI Communication | 7 | $-$$$ |
| Troubleshooting | 6 | $$-$$$ |
| Escalation | 7 | $$$ |
| Planning | 5 | $$-$$$ |

**Total: 57 agents**

## Cost Tiers

| Tier | Model | Approx Cost/1M tokens | Use Case |
|------|-------|----------------------|----------|
| $$$ | opus | $15 input / $75 output | Complex reasoning, implementation, synthesis |
| $$ | sonnet | $3 input / $15 output | Moderate tasks, validation, doc updates |
| $ | haiku | $0.25 input / $1.25 output | Trivial operations, polling, listing |

## Cross-Tool Allocation

| Task Type | Tool | Model | Why |
|-----------|------|-------|-----|
| Orchestration & synthesis | Claude | opus | Best reasoning, tool orchestration |
| Feature implementation | Claude | opus | Best code generation |
| Simple implementation | Claude | sonnet | Cost-effective for routine tasks |
| CI/label management | Claude | haiku | Trivial operations |
| Architecture review | Gemini | gemini-2.5-pro | Massive context, strategic thinking |
| Security audit | Gemini | gemini-2.5-pro | Thorough compliance review |
| PM batch review | Gemini | gemini-2.5-pro | Big-picture assessment |
| Code impact analysis | Codex | gpt-5.4 | Narrow, precise codebase analysis |
| Bug isolation/tracing | Codex | gpt-5.4 | grep-heavy, focused investigation |
| Test gap detection | Codex | gpt-5.4 | Pattern matching in test coverage |

## Adding New Employees

1. Create a new `.md` file in this directory using `_TEMPLATE.md`
2. Add a row to the appropriate table above
3. The agent is immediately available for dispatch

## Cost Optimization Notes

- Use $$$ (opus/large) agents only for high-stakes decisions
- Default to $$ (sonnet/medium) for standard implementation work
- Use $ (haiku/small) for repetitive, well-defined tasks
- A single task may involve multiple agents at different tiers
