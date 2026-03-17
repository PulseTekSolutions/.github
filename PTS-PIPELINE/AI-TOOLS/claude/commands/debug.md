---
description: debug
---
```mermaid
flowchart TD
    start_1([Start])
    read_docs[Sub-Agent: read-docs]
    known_fix_check{If/Else:<br/>Conditional Branch}
    apply_known_fix[Sub-Agent: apply-known-fix]
    codex_isolation[Sub-Agent: codex-isolation]
    attempt_1[Sub-Agent: attempt-1]
    attempt_1_check{If/Else:<br/>Conditional Branch}
    attempt_2[Sub-Agent: attempt-2]
    attempt_2_check{If/Else:<br/>Conditional Branch}
    domain_router{Switch:<br/>Conditional Branch}
    agent_zone_a[Sub-Agent: agent-zone-a]
    agent_zone_b[Sub-Agent: agent-zone-b]
    agent_zone_c_be[Sub-Agent: agent-zone-c-be]
    agent_zone_c_fe[Sub-Agent: agent-zone-c-fe]
    agent_crypto[Sub-Agent: agent-crypto]
    agent_infra[Sub-Agent: agent-infra]
    agent_cross_zone[Sub-Agent: agent-cross-zone]
    verify_fix[[Skill: verify-build]]
    doc_rollup[Extract documentation entri...]
    knowledge_feedback[Sub-Agent: knowledge-feedback]
    gemini_postmortem[Sub-Agent: gemini-postmortem]
    end_fixed([End])

    start_1 --> read_docs
    read_docs --> known_fix_check
    known_fix_check -->|Found Solution| apply_known_fix
    known_fix_check -->|No Known Fix| codex_isolation
    codex_isolation --> attempt_1
    apply_known_fix --> verify_fix
    attempt_1 --> attempt_1_check
    attempt_1_check -->|Fixed| verify_fix
    attempt_1_check -->|Still Broken| attempt_2
    attempt_2 --> attempt_2_check
    attempt_2_check -->|Fixed| verify_fix
    attempt_2_check -->|Escalate| domain_router
    domain_router -->|Backend Daemon| agent_zone_a
    domain_router -->|Mobile/Embedded| agent_zone_b
    domain_router -->|GUI Backend| agent_zone_c_be
    domain_router -->|GUI Frontend| agent_zone_c_fe
    domain_router -->|Security| agent_crypto
    domain_router -->|Infra-CI| agent_infra
    domain_router -->|default| agent_cross_zone
    agent_zone_a --> verify_fix
    agent_zone_b --> verify_fix
    agent_zone_c_be --> verify_fix
    agent_zone_c_fe --> verify_fix
    agent_crypto --> verify_fix
    agent_infra --> verify_fix
    agent_cross_zone --> verify_fix
    verify_fix --> doc_rollup
    doc_rollup --> knowledge_feedback
    knowledge_feedback --> gemini_postmortem
    gemini_postmortem --> end_fixed
```

## Workflow Execution Guide

Follow the Mermaid flowchart above to execute the workflow. Each node type has specific execution methods as described below.

### Execution Methods by Node Type

- **Rectangle nodes (Sub-Agent: ...)**: Execute Sub-Agents
- **Diamond nodes (AskUserQuestion:...)**: Use the AskUserQuestion tool to prompt the user and branch based on their response
- **Diamond nodes (Branch/Switch:...)**: Automatically branch based on the results of previous processing (see details section)
- **Rectangle nodes (Prompt nodes)**: Execute the prompts described in the details section below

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
4. Report: Fix applied successfully OR Fix did not resolve the issue (fall through to manual diagnosis)
```

#### codex_isolation(Sub-Agent: codex-isolation)

**Description**: Invoke Codex CLI to trace bug through codebase

**Model**: sonnet

**Prompt**:

```
Before attempting fixes, invoke Codex CLI to narrow down the bug:
1. Write bug context to PTS-PIPELINE/transit/debug-context.md
2. Run: codex exec 'Trace this bug: [description]. Report: likely root cause file/line, call chain, recent changes, related tests.'
3. Read analysis and provide context for fix attempts.
If Codex unavailable, skip and proceed to attempt-1.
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

#### agent_zone_a(Sub-Agent: agent-zone-a)

**Description**: Backend daemon domain expert consultation

**Model**: opus

**Prompt**:

```
You are the backend daemon domain expert. Read your agent definitions.

2 fix attempts have failed. Analyze the issue with deep backend domain knowledge:
1. Review the error and both failed attempts
2. Check daemon module patterns, service handlers, event processing
3. Propose and implement the fix
4. Run build and tests
5. Report: FIXED with explanation, or NEEDS_OPERATOR with detailed analysis
```

#### agent_zone_b(Sub-Agent: agent-zone-b)

**Description**: Mobile/embedded domain expert consultation

**Model**: opus

**Prompt**:

```
You are the mobile/embedded domain expert. Read your agent definitions.

2 fix attempts have failed. Analyze with deep mobile/embedded knowledge:
1. Review the error and both failed attempts
2. Check mobile service patterns, device hooks, module configurations
3. Propose and implement the fix
4. Report: FIXED or NEEDS_OPERATOR
```

#### agent_zone_c_be(Sub-Agent: agent-zone-c-be)

**Description**: Desktop GUI backend domain expert consultation

**Model**: opus

**Prompt**:

```
You are the desktop GUI backend expert. Read your agent definitions.

2 fix attempts have failed. Analyze with GUI backend knowledge:
1. Review the error and both failed attempts
2. Check command patterns, state management, IPC
3. Propose and implement the fix
4. Run build
5. Report: FIXED or NEEDS_OPERATOR
```

#### agent_zone_c_fe(Sub-Agent: agent-zone-c-fe)

**Description**: Desktop GUI frontend domain expert consultation

**Model**: opus

**Prompt**:

```
You are the desktop GUI frontend expert. Read your agent definitions.

2 fix attempts have failed. Analyze with frontend/UI knowledge:
1. Review the error and both failed attempts
2. Check UI components, state stores, IPC wrappers, component library patterns
3. Propose and implement the fix
4. Run frontend build
5. Report: FIXED or NEEDS_OPERATOR
```

#### agent_crypto(Sub-Agent: agent-crypto)

**Description**: Security/crypto domain expert consultation

**Model**: opus

**Prompt**:

```
You are the security domain expert. Read your agent definitions.

2 fix attempts have failed. Analyze with deep security/crypto knowledge:
1. Review the error and both failed attempts
2. Check crypto library patterns, nonce handling, key management
3. Propose and implement the fix
4. Run build
5. Report: FIXED or NEEDS_OPERATOR
```

#### agent_infra(Sub-Agent: agent-infra)

**Description**: Infrastructure/CI domain expert consultation

**Model**: opus

**Prompt**:

```
You are the infrastructure/CI domain expert. Read your agent definitions.

2 fix attempts have failed. Analyze CI/infrastructure issue:
1. Review the error and both failed attempts
2. Check CI pipeline, Docker, cross-compile, deployment patterns
3. Propose and implement the fix
4. Report: FIXED or NEEDS_OPERATOR
```

#### agent_cross_zone(Sub-Agent: agent-cross-zone)

**Description**: Cross-zone or general domain expert consultation

**Model**: opus

**Prompt**:

```
2 fix attempts have failed and the issue spans multiple components or doesn't fit a single domain.
1. Read agent definitions for all affected components
2. Review the error and both failed attempts
3. Analyze cross-component interactions (API boundaries, shared libraries, IPC)
4. Propose and implement the fix
5. Run full verification
6. Report: FIXED or NEEDS_OPERATOR
```

#### knowledge_feedback(Sub-Agent: knowledge-feedback)

**Description**: Feed debugging lessons back into agents, skills, and rules

**Model**: opus

**Prompt**:

```
Analyze the entire debugging session — original issue, all attempts, root cause, final fix — then update the AI knowledge base:
1. Identify lessons learned (root cause pattern, why initial attempts failed)
2. Update relevant agent definitions in PTS-PIPELINE/Corporate/Employees/ with 'Known Pitfalls' entries
3. Update skills if a check was missed or instructions were wrong
4. Update rules if a convention violation wasn't documented
5. Save API gotchas or platform quirks to project memory
Guard rails: surgical additions only, 1-3 bullet points per file max, only from THIS session's actual root cause.
```

#### gemini_postmortem(Sub-Agent: gemini-postmortem)

**Description**: Invoke external reviewer CLI for post-mortem review of the fix

**Model**: sonnet

**Prompt**:

```
After fix is verified and knowledge base updated, invoke external reviewer for post-mortem:
1. Write fix summary to PTS-PIPELINE/transit/debug-context.md
2. Run: <REVIEWER_CLI> -p 'Post-mortem review: [fix summary]. Assess architectural implications, other components to check, follow-up tasks needed.'
3. Report reviewer's assessment. If unavailable, skip.
```

## Skill Nodes

#### verify_fix(verify-build)

- **Prompt**: skill "verify-build" "Verify the troubleshooting fix didn't introduce regressions. Run full workspace check."

### Prompt Node Details

#### doc_rollup(Extract documentation entri...)

```
Extract documentation entries from this troubleshooting session:

1. **Troubleshooting entry**: Add the problem, root cause, and solution to troubleshooting docs so future sessions find it immediately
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

#### known_fix_check(Binary Branch (True/False))

**Evaluation Target**: Did the documentation search find an existing solution?

**Branch conditions:**
- **Found Solution**: Existing documentation describes the fix — apply it directly
- **No Known Fix**: No existing solution found — proceed to diagnose and fix

**Execution method**: Evaluate the results of the previous processing and automatically select the appropriate branch based on the conditions above.

#### attempt_1_check(Binary Branch (True/False))

**Evaluation Target**: Did attempt #1 resolve the issue?

**Branch conditions:**
- **Fixed**: Issue resolved on first attempt
- **Still Broken**: Issue persists — try once more before escalating

**Execution method**: Evaluate the results of the previous processing and automatically select the appropriate branch based on the conditions above.

#### attempt_2_check(Binary Branch (True/False))

**Evaluation Target**: Did attempt #2 resolve the issue?

**Branch conditions:**
- **Fixed**: Issue resolved on second attempt
- **Escalate**: 2 attempts failed — MUST escalate to domain agent(s)

**Execution method**: Evaluate the results of the previous processing and automatically select the appropriate branch based on the conditions above.

### Switch Node Details

#### domain_router(Multiple Branch (2-N))

**Evaluation Target**: Which component is affected? Route to the right domain agent(s).

**Branch conditions:**
- **Backend Daemon**: Issue in backend daemon code — spawn backend-daemon expert agents
- **Mobile/Embedded**: Issue in mobile/embedded code — spawn mobile domain expert agents
- **GUI Backend**: Issue in desktop GUI backend code — spawn GUI backend expert agents
- **GUI Frontend**: Issue in desktop GUI frontend code — spawn GUI frontend expert agents
- **Security**: Issue in crypto/security code — spawn security expert agents
- **Infra-CI**: Issue in CI/CD or infrastructure — spawn infra/devops expert agents
- **default**: Other or cross-component — spawn multiple relevant agents in parallel

**Execution method**: Evaluate the results of the previous processing and automatically select the appropriate branch based on the conditions above.
