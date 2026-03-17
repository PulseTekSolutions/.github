---
description: implement
---
```mermaid
flowchart TD
    start_1([Start])
    pick_next_1[[Skill: pick-next]]
    ceremony_switch{Switch:<br/>Ceremony Tier}
    fetch_next_1[[Skill: fetch-next]]
    invoke_gemini_gate[Sub-Agent: invoke-gemini-gate]
    phase_kickoff_1[[Skill: phase-kickoff]]
    gate_decision{Switch:<br/>Gate Decision}
    end_gate_changes([End: Gate Changes Requested])
    end_gate_vetoed([End: Gate Vetoed])
    end_default([End])
    parallel_impl[Sub-Agent: parallel-impl]
    verify_build_1[[Skill: verify-build]]
    full_build_check{If/Else:<br/>Conditional Branch}
    fix_full_build[Sub-Agent: fix-full-build]
    verify_build_retry[[Skill: verify-build]]
    retry_build_check{If/Else:<br/>Conditional Branch}
    end_manual_fix([End])
    create_rollup_pr[Sub-Agent: create-rollup-pr]
    post_batch_review[Sub-Agent: post-batch-review]
    check_ci_1[Sub-Agent: check-ci-1]
    ci_check{If/Else:<br/>Conditional Branch}
    fix_ci[Sub-Agent: fix-ci]
    check_ci_retry[Sub-Agent: check-ci-retry]
    ci_retry_check{If/Else:<br/>Conditional Branch}
    auto_merge[Sub-Agent: auto-merge]
    invoke_gemini[Sub-Agent: invoke-gemini]
    gemini_decision{Switch:<br/>Conditional Branch}
    close_issues[Sub-Agent: close-issues]
    phase_check{If/Else:<br/>Conditional Branch}
    phase_complete_1[[Skill: phase-complete]]
    list_pending_final[Sub-Agent: list-pending-final]
    end_batch_complete([End])
    end_changes_requested([End])
    end_vetoed([End])

    start_1 --> pick_next_1
    pick_next_1 --> ceremony_switch
    ceremony_switch -->|All Routine| fetch_next_1
    ceremony_switch -->|Any Standard| invoke_gemini_gate
    ceremony_switch -->|Any Architectural| phase_kickoff_1
    ceremony_switch -->|default| end_default
    phase_kickoff_1 --> invoke_gemini_gate
    invoke_gemini_gate --> gate_decision
    gate_decision -->|Approved| fetch_next_1
    gate_decision -->|Changes Requested| end_gate_changes
    gate_decision -->|Vetoed| end_gate_vetoed
    gate_decision -->|default| end_default
    fetch_next_1 --> parallel_impl
    parallel_impl --> verify_build_1
    verify_build_1 --> full_build_check
    full_build_check -->|Pass| create_rollup_pr
    full_build_check -->|Fail| fix_full_build
    fix_full_build --> verify_build_retry
    verify_build_retry --> retry_build_check
    retry_build_check -->|Pass| create_rollup_pr
    retry_build_check -->|Still Failing| end_manual_fix
    create_rollup_pr --> post_batch_review
    post_batch_review --> check_ci_1
    check_ci_1 --> ci_check
    ci_check -->|CI Pass| auto_merge
    ci_check -->|CI Fail| fix_ci
    fix_ci --> check_ci_retry
    check_ci_retry --> ci_retry_check
    ci_retry_check -->|CI Pass| auto_merge
    ci_retry_check -->|CI Still Failing| end_manual_fix
    auto_merge --> invoke_gemini
    invoke_gemini --> gemini_decision
    gemini_decision -->|Approved| close_issues
    gemini_decision -->|Changes Requested| end_changes_requested
    gemini_decision -->|Vetoed| end_vetoed
    gemini_decision -->|default| end_manual_fix
    close_issues --> phase_check
    phase_check -->|Phase Done| phase_complete_1
    phase_check -->|More Tasks| list_pending_final
    phase_complete_1 --> list_pending_final
    list_pending_final --> end_batch_complete
```

## Workflow Execution Guide

Follow the Mermaid flowchart above to execute the workflow. Each node type has specific execution methods as described below.

### Execution Methods by Node Type

- **Rectangle nodes (Sub-Agent: ...)**: Execute Sub-Agents
- **Diamond nodes (AskUserQuestion:...)**: Use the AskUserQuestion tool to prompt the user and branch based on their response
- **Diamond nodes (Branch/Switch:...)**: Automatically branch based on the results of previous processing (see details section)
- **Rectangle nodes (Prompt nodes)**: Execute the prompts described in the details section below

## Sub-Agent Node Details

#### invoke_gemini_gate(Sub-Agent: invoke-gemini-gate)

**Description**: Invoke external reviewer at ceremony gate for batch approval (Standard) or design review (Architectural)

**Model**: opus

**Prompt**:

```
## Ceremony Gate — Invoke Reviewer for Approval

You must invoke the external review tool directly to get a decision on the batch before implementation can begin. Do NOT just post a comment and wait — actually run the reviewer and get a synchronous response.

### Steps

1. **Determine gate type** from previous context:
   - If ceremony tier is **Standard** → request batch approval
   - If ceremony tier is **Architectural** → request full design review (phase kickoff context should already be posted)

2. **Gather context for reviewer:**
   - List of all batch issues with titles, zones, ceremony tiers
   - For Architectural: include the phase kickoff issue content
   - Current codebase state: build status, test count, relevant stubs

3. **Write context to transit file:**
   ```bash
   # Write review context
   cat > PTS-PIPELINE/transit/gate-review-context.md << 'EOF'
   ... batch details, issue list, approach summary ...
   EOF
   ```

4. **Invoke external reviewer CLI:**
   ```bash
   <REVIEWER_CLI> -p "You are the PM/SME reviewer. Review this batch selection and proposed approach. For Standard tier: confirm or adjust scope. For Architectural tier: provide design decisions, dependency ordering, and sprint assignment. DECISION: APPROVED / CHANGES_REQUESTED / VETOED. Include your reasoning." < PTS-PIPELINE/transit/gate-review-context.md
   ```

5. **Parse reviewer's response:**
   - Extract the DECISION line
   - If APPROVED: report approved scope and any reviewer notes
   - If CHANGES_REQUESTED: report what reviewer wants changed
   - If VETOED: report the veto reason

6. **Post reviewer's response as a GitHub comment** on all batch issues:
   ```bash
   gh issue comment <NUMBER> --body "> **[AGENT] <REVIEWER_NAME>** | Type: gate-review | Ref: <EXCHANGE_ID>

   <Reviewer's full response>

   **DECISION: <APPROVED|CHANGES_REQUESTED|VETOED>**"
   ```

7. **Update labels based on decision:**
   - APPROVED → remove ai:awaiting-review, add ai:approved
   - CHANGES_REQUESTED → keep ai:awaiting-review, add ai:changes-requested
   - VETOED → remove ai:awaiting-review, add ai:veto

8. **Return the decision** so the gate_decision switch can branch appropriately.
```

#### parallel_impl(Sub-Agent: parallel-impl)

**Description**: Parallel implementation of all batch tasks in isolated worktrees

**Model**: opus

**Prompt**:

```
## Phase 2: Parallel Implementation

For EACH task in the batch manifest, spawn a parallel implementation agent with `isolation: "worktree"`. Each agent runs the full per-task pipeline independently:

### Per-Task Pipeline (each in isolated worktree)
1. **preflight_check** — Validate prerequisites, classify CODE ZONE (Backend-Only, Frontend-Only, Mobile/Embedded, Cloud/Infra, Mixed) and DOMAIN FLAGS (Security, Forensics, Sensors, Device-Hooks)
2. **zone_router** — Route to specialized implementation agent:
   - Backend-Only → backend-developer agent
   - Frontend-Only → frontend-developer agent
   - Mobile/Embedded → mobile-developer agent
   - Cloud/Infra → devops-engineer agent
   - Mixed → general-implementer agent (read all relevant agent definitions)
3. **security_review** — security-engineer scans for vulnerabilities. Critical/High findings trigger security_fix agent.
4. **domain_review_router** — Based on DOMAIN FLAGS, spawn specialist reviewers:
   - Security → security-auditor | Forensics → legal-reviewer | Sensors → calibration-researcher | Device-Hooks → offensive-tester | None → skip
5. **test_validation** — test-validator runs format, check, lint, tests, frontend build
6. **update_docs** — Invoke /update_docs skill (CHANGELOG, module docs, guides)
7. **smoke_test** — build check on feature branch
   - If FAIL → fix-build agent + zone-specific troubleshooter
   - If still failing after retry → AskUserQuestion: Skip task or fix manually?
8. **complete_task** — Push branch from worktree, create PR to owner branch, merge it, update board

### Agent Spawning Pattern
For each task: `Agent(isolation: "worktree", prompt: "Implement task #NNN on branch feat/{component}/{name}...")`

After ALL parallel agents complete, report which tasks succeeded and which were skipped.
```

#### fix_full_build(Sub-Agent: fix-full-build)

**Description**: Fix full build failures on owner branch

**Model**: opus

**Prompt**:

```
You are the build-fixer agent. Read your agent definition for context.

Build failed on the owner branch after all batch tasks were merged. This is likely a cross-task conflict.
1. Parse each error — compiler, test failures, lint, frontend
2. Fix root cause, not symptoms
3. Do NOT introduce new features — only fix what is broken
4. Run build check after fixes
5. Commit fixes: 'fix: address cross-task build conflicts'
```

#### create_rollup_pr(Sub-Agent: create-rollup-pr)

**Description**: Create rollup PR from owner branch to develop

**Model**: sonnet

**Prompt**:

```
Create the rollup PR from the owner branch to develop:
1. Ensure owner branch is up to date: git fetch origin && git pull
2. Get the list of all tasks completed in this batch
3. Create rollup PR: gh pr create --base develop --head <owner_branch> --title "Batch rollup: <summary>" --body "<batch details>"
4. PR body must include: list of all issues with links, all PRs merged to owner, summary per zone, specialist review results
5. Add labels: batch-rollup, ai:awaiting-review
6. Return the rollup PR number
```

#### post_batch_review(Sub-Agent: post-batch-review)

**Description**: Post batch review request on rollup PR

**Model**: sonnet

**Prompt**:

```
Post a batch review request on the rollup PR:
1. Compose a review comment covering the entire batch
2. Include per-task summaries: issue number, what changed, zone, review results
3. Include overall batch health: build status, test counts, security findings resolved
4. Post comment on the rollup PR using gh pr comment
5. Label all batch issues with ai:awaiting-review
6. Update board items to In Review
7. Send notification to operator: <NOTIFICATION_TOPIC>
```

#### check_ci_1(Sub-Agent: check-ci-1)

**Description**: Verify GitHub Actions CI on rollup PR

**Model**: haiku

**Prompt**:

```
Check that GitHub Actions CI passes on the rollup PR:
1. Get rollup PR number from previous output
2. Run: gh pr checks <PR_NUMBER> --watch --fail-fast
3. Wait for checks to complete (timeout 10 min)
4. Report each check status
5. Return PASS or FAIL with details
```

#### fix_ci(Sub-Agent: fix-ci)

**Description**: Fix CI-specific failures on rollup PR

**Model**: sonnet

**Prompt**:

```
CI failed on the rollup PR. Read your agent definition for CI troubleshooting context.
Common CI-only failures: audit vulnerabilities, cross-compile failures, Docker build issues, format check, changelog check.
Fix, commit, push. CI re-runs automatically. Report what was fixed.
```

#### check_ci_retry(Sub-Agent: check-ci-retry)

**Description**: Re-verify CI after fix on rollup PR

**Model**: haiku

**Prompt**:

```
Re-check GitHub Actions CI after the fix was pushed:
1. Get rollup PR number
2. Run: gh pr checks <PR_NUMBER> --watch --fail-fast
3. Wait for checks to complete (timeout 10 min)
4. Return PASS or FAIL with details
```

#### auto_merge(Sub-Agent: auto-merge)

**Description**: Auto-merge rollup PR to develop and close issues

**Model**: sonnet

**Prompt**:

```
CI passed on the rollup PR. Finalize the batch:
1. Merge the rollup PR to develop: gh pr merge <PR_NUMBER> --merge --admin
2. Close all linked issues and update the project board:
   For EACH issue: close it, add to project board, set status to Done (option ID: <DONE_OPTION_ID>, field ID: <STATUS_FIELD_ID>, project ID: <PROJECT_ID>)
3. Sync branches: git fetch origin, verify develop is up to date
4. Clean up: delete remote feature branches for all batch tasks
5. Report: N issues closed, N board items set to Done, rollup PR merged, branches cleaned
```

#### invoke_gemini(Sub-Agent: invoke-gemini)

**Description**: Invoke external reviewer for batch code review

**Model**: opus

**Prompt**:

```
Invoke external reviewer CLI directly for batch review:
1. Gather batch diff and task summaries
2. Write to PTS-PIPELINE/transit/review-context.md
3. Run: <REVIEWER_CLI> -p 'Review batch for code quality, security, architecture, docs, testing. DECISION: APPROVED/CHANGES_REQUESTED/VETOED'
4. Post response as PR comment with [AGENT] <REVIEWER_NAME> header
5. Update labels based on decision
```

#### close_issues(Sub-Agent: close-issues)

**Description**: Close all batch issues after reviewer approval

**Model**: sonnet

**Prompt**:

```
Reviewer approved. Close all batch issues:
1. Find issues with ai:approved + run-next:merge labels
2. Close each with approval comment
3. Move board items to Done
4. Sync branches
5. Send notification to operator
```

#### list_pending_final(Sub-Agent: list-pending-final)

**Description**: Final status check — pending AI comms

**Model**: haiku

**Prompt**:

```
Run the list-pending check as a final status report:
1. gh issue list --label 'ai:awaiting-review' --state open
2. gh issue list --label 'ai:awaiting-claude' --state open
3. Summarize communication status
```

## Skill Nodes

#### pick_next_1(pick-next)

- **Prompt**: skill "pick-next" "Select a batch of non-conflicting tasks from the project board. Return: list of issues (number, title, ceremony tier, zone classification) and the highest ceremony tier in the batch."

#### fetch_next_1(fetch-next)

- **Prompt**: skill "fetch-next" "Create feature branches for ALL tasks in the batch off the owner branch. For each task: git checkout -b feat/{component}/{name} <owner_branch>. Move each issue to In Progress on the board. Return manifest: [{issue, branch, zone, ceremony_tier}, ...]"

#### phase_kickoff_1(phase-kickoff)

- **Prompt**: skill "phase-kickoff"

#### verify_build_1(verify-build)

- **Prompt**: skill "verify-build" "Run full workspace verification on the owner branch after all batch tasks are merged. Report PASS or FAIL with details."

#### verify_build_retry(verify-build)

- **Prompt**: skill "verify-build" "Re-run full workspace verification after build fix attempt."

#### phase_complete_1(phase-complete)

- **Prompt**: skill "phase-complete"

### If/Else Node Details

#### full_build_check(Binary Branch (True/False))

**Evaluation Target**: Result of full workspace build on owner branch with all batch tasks merged

**Branch conditions:**
- **Pass**: Full workspace build passes — all checks clean
- **Fail**: Build failure — likely a cross-task conflict

**Execution method**: Evaluate the results of the previous processing and automatically select the appropriate branch based on the conditions above.

#### retry_build_check(Binary Branch (True/False))

**Evaluation Target**: Did the build fix resolve the failure?

**Branch conditions:**
- **Pass**: Build now passes after fix
- **Still Failing**: Still failing — needs manual intervention

**Execution method**: Evaluate the results of the previous processing and automatically select the appropriate branch based on the conditions above.

#### ci_check(Binary Branch (True/False))

**Evaluation Target**: GitHub Actions CI results on rollup PR

**Branch conditions:**
- **CI Pass**: All CI checks passed
- **CI Fail**: One or more CI checks failed

**Execution method**: Evaluate the results of the previous processing and automatically select the appropriate branch based on the conditions above.

#### ci_retry_check(Binary Branch (True/False))

**Evaluation Target**: CI results after fix attempt

**Branch conditions:**
- **CI Pass**: All CI checks now pass after fix
- **CI Still Failing**: CI still failing — needs manual intervention

**Execution method**: Evaluate the results of the previous processing and automatically select the appropriate branch based on the conditions above.

#### phase_check(Binary Branch (True/False))

**Evaluation Target**: Are all tasks in the current phase/milestone complete?

**Branch conditions:**
- **Phase Done**: All phase tasks closed
- **More Tasks**: More tasks remain

**Execution method**: Evaluate the results of the previous processing and automatically select the appropriate branch based on the conditions above.

### Switch Node Details

#### ceremony_switch(Multiple Branch (2-N))

**Evaluation Target**: Highest ceremony tier across all tasks in the batch. Pre-check: if all tasks belong to an approved milestone (ai:approved from All-Hands Review), skip ceremony gate and proceed to fetch-next.

**Branch conditions:**
- **All Routine**: Every task is Routine (bug fix, dep update, test gap) — or all tasks are from an approved milestone. Start immediately.
- **Any Standard**: At least one Standard task (new feature, UI page, module) without approved milestone — wait for reviewer batch approval
- **Any Architectural**: At least one Architectural task (new crate, daemon, proto, security model) without approved milestone — full design kickoff
- **default**: Other cases

**Execution method**: Evaluate the results of the previous processing and automatically select the appropriate branch based on the conditions above.

#### gate_decision(Multiple Branch (2-N))

**Evaluation Target**: Reviewer's ceremony gate decision (from invoke-gemini-gate)

**Branch conditions:**
- **Approved**: Reviewer approved the batch/design — proceed to fetch-next and implementation
- **Changes Requested**: Reviewer wants scope or design changes — stop and report to operator
- **Vetoed**: Reviewer blocked the batch — stop and report to operator
- **default**: Unknown or no response — stop and report

**Execution method**: Evaluate the results of the invoke-gemini-gate agent and automatically select the appropriate branch based on the reviewer's DECISION line.

#### gemini_decision(Multiple Branch (2-N))

**Evaluation Target**: Reviewer's batch review decision

**Branch conditions:**
- **Approved**: Reviewer approved the batch
- **Changes Requested**: Reviewer wants changes
- **Vetoed**: Reviewer blocked the batch
- **default**: Unknown

**Execution method**: Evaluate the results of the previous processing and automatically select the appropriate branch based on the conditions above.
