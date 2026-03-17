---
description: brainstorm
allowed-tools: Read, Glob, Grep, Bash, Write, Agent, Skill, WebSearch, WebFetch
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
    plan_synthesis[Sub-Agent: plan-synthesis]
    present_plan[Present to the human:]
    approval_gate{Switch:<br/>Conditional Branch}
    create_tasks[Create GitHub Issues or...]
    end_approved([End])
    end_rejected([End])

    start_1 --> capture_idea
    capture_idea --> domain_analysis
    domain_analysis --> scope_router
    scope_router -->|Single Component| employee_consult_single
    scope_router -->|Multi Component| employee_consult_multi
    scope_router -->|Architectural| employee_consult_arch
    scope_router -->|default| employee_consult_single
    employee_consult_single --> plan_synthesis
    employee_consult_multi --> plan_synthesis
    employee_consult_arch --> plan_synthesis
    plan_synthesis --> present_plan
    present_plan --> approval_gate
    approval_gate -->|Approve| create_tasks
    approval_gate -->|Request Changes| plan_synthesis
    approval_gate -->|Reject| end_rejected
    approval_gate -->|default| end_rejected
    create_tasks --> end_approved
```

## Workflow Execution Guide

Follow the Mermaid flowchart above to execute the workflow. Each node type has specific execution methods as described below.

### Execution Methods by Node Type

- **Rectangle nodes (Sub-Agent: ...)**: Execute Sub-Agents
- **Diamond nodes (Switch:...)**: Automatically branch based on the results of previous processing
- **Rectangle nodes (Prompt nodes)**: Execute the prompts described in the details section below

## Sub-Agent Node Details

#### domain_analysis(Sub-Agent: domain-analysis)

**Description**: Analyze which components are affected and classify scope

**Model**: sonnet

**Prompt**:

```
Analyze the structured idea brief:
1. Use Glob/Grep to find affected source files and modules
2. Check system documentation for how affected features work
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
2. Cross-component integration points (API boundaries, shared libraries)
3. Risk of cross-component contamination
4. Required changes to shared code
5. Testing strategy for cross-component interactions

Synthesize all feedback into a consolidated multi-component feasibility report.
```

#### employee_consult_arch(Sub-Agent: employee-consult-arch)

**Description**: Full employee consultation for architectural changes

**Model**: opus

**Prompt**:

```
Architectural change — full consultation roster.
Spawn in parallel:
1. All affected component employees
2. security-engineer — Security implications
3. devops-engineer — CI/CD and deployment implications

Each employee evaluates from their domain: feasibility, risks, dependencies, recommended constraints.
Synthesize into a comprehensive architectural assessment.
```

#### plan_synthesis(Sub-Agent: plan-synthesis)

**Description**: Synthesize all input into implementation plan

**Model**: opus

**Prompt**:

```
Synthesize inputs (idea brief, domain analysis, employee consultation) into:
1. Implementation Plan with tasks (GitHub Issues to create)
2. Architecture Decisions with rationale
3. Risk Mitigation strategy
4. Test Strategy
5. Documentation Impact
Save plan for presentation.
```

### Prompt Node Details

#### capture_idea(Parse the human's idea into...)

```
Parse the human's idea into a structured implementation brief:
1. Title — one-line summary
2. Problem Statement — what problem does this solve?
3. Proposed Solution — what should be built?
4. Affected Components — which parts of the codebase?
5. Success Criteria — how do we know it's done?
6. Risk Factors — what could go wrong?
7. Ceremony Tier — Routine / Standard / Architectural
```

#### present_plan(Present to the human:)

```
Present to the human:
1. Full implementation plan
2. Employee concerns/risks
3. Estimated effort

Ask: Approve / Request Changes / Reject
```

#### create_tasks(Create GitHub Issues or...)

```
Create tasks from the approved plan:
1. Create GitHub Issues for each task (or your project tracker equivalent)
2. Link issues to a milestone if applicable
3. Assign priority labels
4. Report created task numbers
```

### Switch Node Details

#### scope_router(Multiple Branch (2-N))

**Evaluation Target**: Scope classification from domain analysis

**Branch conditions:**
- **Single Component**: Changes confined to one component
- **Multi Component**: Changes span 2+ components
- **Architectural**: New module, service, API, security model
- **default**: Unknown scope

#### approval_gate(Multiple Branch (2-N))

**Evaluation Target**: Human's decision on the implementation plan

**Branch conditions:**
- **Approve**: Human approves — create tasks
- **Request Changes**: Human wants modifications — loop back
- **Reject**: Human rejects — end session
- **default**: Unknown
