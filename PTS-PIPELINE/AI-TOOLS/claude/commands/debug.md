---
description: debug
allowed-tools: Read, Glob, Grep, Bash, Edit, Write, Agent, Skill
---
```mermaid
flowchart TD
    start_1([Start])
    read_docs[Sub-Agent: read-docs]
    known_fix_check{If/Else:<br/>Conditional Branch}
    apply_known_fix[Sub-Agent: apply-known-fix]
    attempt_1[Sub-Agent: attempt-1]
    attempt_1_check{If/Else:<br/>Conditional Branch}
    attempt_2[Sub-Agent: attempt-2]
    attempt_2_check{If/Else:<br/>Conditional Branch}
    domain_router{Switch:<br/>Conditional Branch}
    agent_backend[Sub-Agent: backend-developer]
    agent_frontend[Sub-Agent: frontend-developer]
    agent_security[Sub-Agent: security-engineer]
    agent_general[Sub-Agent: general-fixer]
    verify_fix[[Verify build]]
    doc_rollup[Extract documentation entri...]
    end_fixed([End])

    start_1 --> read_docs
    read_docs --> known_fix_check
    known_fix_check -->|Found Solution| apply_known_fix
    known_fix_check -->|No Known Fix| attempt_1
    apply_known_fix --> verify_fix
    attempt_1 --> attempt_1_check
    attempt_1_check -->|Fixed| verify_fix
    attempt_1_check -->|Still Broken| attempt_2
    attempt_2 --> attempt_2_check
    attempt_2_check -->|Fixed| verify_fix
    attempt_2_check -->|Escalate| domain_router
    domain_router -->|Backend| agent_backend
    domain_router -->|Frontend| agent_frontend
    domain_router -->|Security| agent_security
    domain_router -->|default| agent_general
    agent_backend --> verify_fix
    agent_frontend --> verify_fix
    agent_security --> verify_fix
    agent_general --> verify_fix
    verify_fix --> doc_rollup
    doc_rollup --> end_fixed
```

## Workflow Execution Guide

Follow the Mermaid flowchart above to execute the workflow. Each node type has specific execution methods as described below.

### Execution Methods by Node Type

- **Rectangle nodes (Sub-Agent: ...)**: Execute Sub-Agents
- **Diamond nodes (If/Else:...)**: Automatically branch based on results
- **Diamond nodes (Switch:...)**: Route to domain-specific agent
- **Double-bracketed nodes ([[...]])**: Execute verification step

## Sub-Agent Node Details

#### read_docs(Sub-Agent: read-docs)

**Description**: Read existing docs before touching code

**Model**: sonnet

**Prompt**:

```
Before attempting any fix, check if the answer already exists:
1. Read troubleshooting docs for known issues and solutions
2. Read system behavior docs for how the affected component is supposed to work
3. Read the relevant module docs
4. Check the relevant CHANGELOG for recent changes that might have caused the issue
5. Report: Found existing solution (with reference) OR No existing documentation covers this issue
```

#### apply_known_fix(Sub-Agent: apply-known-fix)

**Description**: Apply documented fix from troubleshooting docs

**Model**: sonnet

**Prompt**:

```
Apply the known fix found in documentation:
1. Follow the documented solution step by step
2. Make the code changes
3. Run verification (build command or relevant test)
4. Report: Fix applied successfully OR Fix did not resolve the issue
```

#### attempt_1(Sub-Agent: attempt-1)

**Description**: First fix attempt — diagnose and fix

**Model**: opus

**Prompt**:

```
Attempt #1 to fix the reported issue:
1. Analyze the error/symptom described by the user
2. Form a hypothesis about the root cause
3. Make targeted code changes to fix it
4. Run build / tests
5. Log: hypothesis, changes made, result (pass/fail)
6. Report: FIXED or STILL_BROKEN with details
```

#### attempt_2(Sub-Agent: attempt-2)

**Description**: Second fix attempt — different approach

**Model**: opus

**Prompt**:

```
Attempt #2 — the first approach failed. Try a DIFFERENT approach:
1. Re-analyze the error with new information from attempt #1
2. Form a NEW hypothesis (do not repeat the same fix)
3. Make targeted code changes
4. Run verification
5. Log: new hypothesis, changes made, result
6. Report: FIXED or STILL_BROKEN — if still broken, domain agent escalation is required
```

#### agent_backend(Sub-Agent: backend-developer)

**Description**: Backend domain expert escalation

**Model**: opus

**Prompt**:

```
You are the backend domain expert. 2 fix attempts have failed.
1. Review the error and both failed attempts
2. Apply deep backend domain knowledge
3. Propose and implement the fix
4. Run build and tests
5. Report: FIXED with explanation, or NEEDS_OPERATOR with detailed analysis
```

#### agent_frontend(Sub-Agent: frontend-developer)

**Description**: Frontend domain expert escalation

**Model**: opus

**Prompt**:

```
You are the frontend domain expert. 2 fix attempts have failed.
1. Review the error and both failed attempts
2. Apply deep frontend/UI domain knowledge
3. Propose and implement the fix
4. Run build
5. Report: FIXED or NEEDS_OPERATOR
```

#### agent_security(Sub-Agent: security-engineer)

**Description**: Security domain expert escalation

**Model**: opus

**Prompt**:

```
You are the security domain expert. 2 fix attempts have failed.
1. Review the error and both failed attempts
2. Apply deep security/crypto knowledge
3. Propose and implement the fix
4. Run build
5. Report: FIXED or NEEDS_OPERATOR
```

#### agent_general(Sub-Agent: general-fixer)

**Description**: General-purpose escalation for cross-cutting issues

**Model**: opus

**Prompt**:

```
2 fix attempts have failed and the issue doesn't fit a single domain.
1. Review the error and both failed attempts
2. Analyze cross-component interactions
3. Propose and implement the fix
4. Run full verification
5. Report: FIXED or NEEDS_OPERATOR
```

### Prompt Node Details

#### doc_rollup(Extract documentation entri...)

```
Extract documentation entries from this troubleshooting session:

1. **Troubleshooting entry**: Add the problem, root cause, and solution to troubleshooting docs
2. **CHANGELOG entry**: Add a fix entry to the relevant CHANGELOG
3. **Session summary**: Report all attempts, which succeeded, and what was learned

Format for troubleshooting docs:
### [Component] Brief description of problem
- **Symptom**: What the user reported
- **Root cause**: What was actually wrong
- **Fix**: What resolved it (with file:line references)
- **Date**: Today's date
```

### If/Else Node Details

#### known_fix_check(Binary Branch)

**Evaluation Target**: Did the documentation search find an existing solution?

- **Found Solution**: Apply it directly
- **No Known Fix**: Proceed to diagnose and fix

#### attempt_1_check(Binary Branch)

**Evaluation Target**: Did attempt #1 resolve the issue?

- **Fixed**: Issue resolved on first attempt
- **Still Broken**: Issue persists — try once more

#### attempt_2_check(Binary Branch)

**Evaluation Target**: Did attempt #2 resolve the issue?

- **Fixed**: Issue resolved on second attempt
- **Escalate**: 2 attempts failed — MUST escalate to domain agent(s)

### Switch Node Details

#### domain_router(Multiple Branch (2-N))

**Evaluation Target**: Which component is affected?

- **Backend**: Backend/API/database issue
- **Frontend**: UI/component/state issue
- **Security**: Crypto/auth/compliance issue
- **default**: Cross-cutting or unknown domain
