---
description: brainstorm
---
```mermaid
flowchart TD
    start_1([Start])
    capture_idea[Parse the human's idea into...]
    domain_analysis[Sub-Agent: domain-analysis]
    scope_router{Switch:<br/>Conditional Branch}
    employee_consult_single[Sub-Agent: employee-consult-single]
    employee_consult_multi[Sub-Agent: employee-consult-multi]
    employee_consult_arch[Sub-Agent: employee-consult-arch]
    codex_impact[[Codex: Codex Impact Analysis]]
    plan_synthesis[Sub-Agent: plan-synthesis]
    gemini_review[Sub-Agent: gemini-review]
    present_plan[Present to the human:]
    approval_gate{Switch:<br/>Conditional Branch}
    plan_to_milestone[[Skill: plan-to-milestone]]
    end_milestone([End])
    end_rejected([End])

    start_1 --> capture_idea
    capture_idea --> domain_analysis
    domain_analysis --> scope_router
    scope_router -->|Single Component| employee_consult_single
    scope_router -->|Multi Component| employee_consult_multi
    scope_router -->|Architectural| employee_consult_arch
    scope_router -->|default| employee_consult_single
    employee_consult_single --> codex_impact
    employee_consult_multi --> codex_impact
    employee_consult_arch --> codex_impact
    codex_impact --> plan_synthesis
    plan_synthesis --> gemini_review
    gemini_review --> present_plan
    present_plan --> approval_gate
    approval_gate -->|Approve| plan_to_milestone
    approval_gate -->|Request Changes| plan_synthesis
    approval_gate -->|Reject| end_rejected
    approval_gate -->|default| end_rejected
    plan_to_milestone --> end_milestone
```

## Workflow Execution Guide

Follow the Mermaid flowchart above to execute the workflow. Each node type has specific execution methods as described below.

### Execution Methods by Node Type

- **Rectangle nodes (Sub-Agent: ...)**: Execute Sub-Agents
- **Diamond nodes (AskUserQuestion:...)**: Use the AskUserQuestion tool to prompt the user and branch based on their response
- **Diamond nodes (Branch/Switch:...)**: Automatically branch based on the results of previous processing (see details section)
- **Rectangle nodes (Prompt nodes)**: Execute the prompts described in the details section below

## Sub-Agent Node Details

#### domain_analysis(Sub-Agent: domain-analysis)

**Description**: Analyze which components are affected and classify scope

**Model**: sonnet

**Prompt**:

```
Analyze the structured idea brief:
1. Use Glob/Grep to find affected source files and modules
2. Check docs/SYSTEM_BEHAVIOR.md for how affected features work
3. Classify scope: SINGLE_COMPONENT / MULTI_COMPONENT / ARCHITECTURAL
4. Identify relevant employee agents for consultation
5. Report: scope, affected files, recommended employees
```

#### employee_consult_single(Sub-Agent: employee-consult-single)

**Description**: Consult relevant employees for single-component changes

**Model**: opus

**Prompt**:

```
Single-component change. Spawn 1-2 relevant employee agent(s).
For each employee, evaluate:
1. Technical feasibility — Can this be done with current architecture?
2. Effort estimate (story points: 1/2/3/5/8/13)
3. Risk assessment — What could break? What tests are needed?
4. Dependencies — What must exist before this can be built?
5. Recommended approach

Read employee definitions at PTS-PIPELINE/Corporate/Employees/{name}.md.
Synthesize into a consolidated feasibility report.
```

#### employee_consult_multi(Sub-Agent: employee-consult-multi)

**Description**: Consult employees across multiple components

**Model**: opus

**Prompt**:

```
Multi-component change. Spawn employee agents for ALL affected components in parallel.
For each component's employees, evaluate:
1. Technical feasibility within their component
2. Cross-component integration points (API boundaries, shared libraries, IPC)
3. Risk of cross-component contamination
4. Required changes to shared/ libraries
5. Testing strategy for cross-component interactions

Check docs/architecture/INTEGRATION_MAP.md for existing cross-component flows.
Synthesize all feedback into a consolidated multi-component feasibility report.
```

#### employee_consult_arch(Sub-Agent: employee-consult-arch)

**Description**: Full employee consultation for architectural changes

**Model**: opus

**Prompt**:

```
Architectural change — full consultation roster.
Spawn in parallel:
1. All affected component employees (zone-a-consultant, zone-b-consultant, zone-c-consultant as relevant)
2. security-engineer — Security implications
3. crypto-auditor — If crypto is involved
4. infra-ops — CI/CD and deployment implications
5. legal-counsel — If compliance/evidence is involved

Each employee evaluates from their domain: feasibility, risks, dependencies, recommended constraints.
Synthesize into a comprehensive architectural assessment.
```

#### plan_synthesis(Sub-Agent: plan-synthesis)

**Description**: Synthesize all input into implementation plan

**Model**: opus

**Prompt**:

```
Synthesize inputs (idea brief, domain analysis, employee consultation, Codex impact) into:
1. Implementation Plan with tasks (GitHub Issues to create)
2. Architecture Decisions with rationale
3. Risk Mitigation strategy
4. Test Strategy
5. Documentation Impact
Save plan for presentation.
```

#### gemini_review(Sub-Agent: gemini-review)

**Description**: Invoke Gemini CLI for PM/architecture assessment

**Model**: opus

**Prompt**:

```
Write full plan to PTS-PIPELINE/transit/brainstorm-context.md.
Invoke Gemini CLI: gemini -p 'Review this implementation plan for scope, architecture, security, priority, risk. Respond: APPROVE / SUGGEST_CHANGES / REJECT with feedback.'
Read Gemini's assessment. If unavailable, note PM review pending.
```

## Skill Nodes

#### plan_to_milestone(plan-to-milestone)

- **Prompt**: skill "plan-to-milestone" "Convert the approved plan into a GitHub Milestone with linked Issues and post an All-Hands Review request for Gemini."

## Codex Agent Nodes

Execute these nodes using the OpenAI Codex CLI. Use the Bash tool to run the `codex exec` command with the specified parameters.

#### codex_impact(Codex Impact Analysis)

**Execution Command**:

```bash
codex exec -m gpt-5.2-codex -c 'reasoning_effort="medium"' -s read-only 'Analyze the codebase for the impact of the proposed change. Given the idea brief and affected files list, report: 1) All files that import or depend on affected modules, 2) Test files covering affected code, 3) Test coverage gaps, 4) Potential conflicts with recent changes, 5) Estimated number of files to modify. Output as structured markdown to PTS-PIPELINE/transit/codex-analysis.md.'
```

**Model**: gpt-5.2-codex

**Reasoning Effort**: medium

**Sandbox Mode**: read-only

**Prompt**:

```
Analyze the codebase for the impact of the proposed change. Given the idea brief and affected files list, report: 1) All files that import or depend on affected modules, 2) Test files covering affected code, 3) Test coverage gaps, 4) Potential conflicts with recent changes, 5) Estimated number of files to modify. Output as structured markdown to PTS-PIPELINE/transit/codex-analysis.md.
```

### Prompt Node Details

#### capture_idea(Parse the human's idea into...)

```
Parse the human's idea into a structured implementation brief:
1. Title — one-line summary
2. Problem Statement — what problem does this solve?
3. Proposed Solution — what should be built?
4. Affected Components — Component A / Component B / Component C / Shared / Infrastructure
5. Success Criteria — how do we know it's done?
6. Risk Factors — what could go wrong?
7. Ceremony Tier — Routine / Standard / Architectural
```

#### present_plan(Present to the human:)

```
Present to the human:
1. Full implementation plan
2. Gemini's assessment and feedback
3. Codex impact analysis summary
4. Employee concerns/risks

Ask: Approve / Request Changes / Reject
```

### Switch Node Details

#### scope_router(Multiple Branch (2-N))

**Evaluation Target**: Scope classification from domain analysis

**Branch conditions:**
- **Single Component**: Changes confined to one component
- **Multi Component**: Changes span 2+ components
- **Architectural**: New library, service, protocol, security model
- **default**: Unknown scope

**Execution method**: Evaluate the results of the previous processing and automatically select the appropriate branch based on the conditions above.

#### approval_gate(Multiple Branch (2-N))

**Evaluation Target**: Human's decision on the implementation plan

**Branch conditions:**
- **Approve**: Human approves — create milestone
- **Request Changes**: Human wants modifications — loop back
- **Reject**: Human rejects — end session
- **default**: Unknown

**Execution method**: Evaluate the results of the previous processing and automatically select the appropriate branch based on the conditions above.
