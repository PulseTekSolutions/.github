---
description: implement
allowed-tools: Read, Write, Edit, Glob, Grep, Bash, Agent, Skill, WebSearch, WebFetch
---
```mermaid
flowchart TD
    start_1([Start])
    pick_tasks[Select tasks from backlog]
    fetch_branches[Create feature branches]
    parallel_impl[Sub-Agent: parallel-impl]
    verify_build[[Verify full build]]
    build_check{If/Else:<br/>Conditional Branch}
    fix_build[Sub-Agent: fix-build]
    verify_retry[[Verify build retry]]
    retry_check{If/Else:<br/>Conditional Branch}
    end_manual([End: Manual Fix Needed])
    create_pr[Create pull request]
    check_ci[Sub-Agent: check-ci]
    ci_check{If/Else:<br/>Conditional Branch}
    fix_ci[Sub-Agent: fix-ci]
    ci_retry[Sub-Agent: check-ci-retry]
    ci_retry_check{If/Else:<br/>Conditional Branch}
    merge_pr[Merge PR after CI passes]
    update_docs[Update documentation]
    end_complete([End: Complete])

    start_1 --> pick_tasks
    pick_tasks --> fetch_branches
    fetch_branches --> parallel_impl
    parallel_impl --> verify_build
    verify_build --> build_check
    build_check -->|Pass| create_pr
    build_check -->|Fail| fix_build
    fix_build --> verify_retry
    verify_retry --> retry_check
    retry_check -->|Pass| create_pr
    retry_check -->|Still Failing| end_manual
    create_pr --> check_ci
    check_ci --> ci_check
    ci_check -->|CI Pass| merge_pr
    ci_check -->|CI Fail| fix_ci
    fix_ci --> ci_retry
    ci_retry --> ci_retry_check
    ci_retry_check -->|CI Pass| merge_pr
    ci_retry_check -->|CI Still Failing| end_manual
    merge_pr --> update_docs
    update_docs --> end_complete
```

## Workflow Execution Guide

Follow the Mermaid flowchart above to execute the workflow. Each node type has specific execution methods as described below.

### Execution Methods by Node Type

- **Rectangle nodes (Sub-Agent: ...)**: Execute Sub-Agents
- **Diamond nodes (If/Else:...)**: Automatically branch based on the results of previous processing
- **Double-bracketed nodes ([[...]])**: Execute skill or verification step
- **Rectangle nodes (Prompt nodes)**: Execute the prompts described in the details section below

## Sub-Agent Node Details

#### parallel_impl(Sub-Agent: parallel-impl)

**Description**: Parallel implementation of all tasks in isolated worktrees

**Model**: opus

**Prompt**:

```
For EACH task in the batch, spawn a parallel implementation agent with isolation: "worktree".
Each agent runs the full per-task pipeline independently:

1. Read relevant docs — Check existing code, API contracts, module docs
2. Route to specialized agent — backend-developer, frontend-developer, or mixed
3. Implement the feature following project conventions
4. Format and lint
5. Build and test
6. Commit and push
```

#### fix_build(Sub-Agent: fix-build)

**Description**: Diagnose and fix build failures

**Model**: opus

**Prompt**:

```
Build failed after tasks were merged. This is likely a cross-task conflict.
1. Parse each error — compiler, test failures, lint, frontend
2. Fix root cause, not symptoms
3. Do NOT introduce new features — only fix what is broken
4. Run build check after fixes
5. Commit fixes: 'fix: address cross-task build conflicts'
```

#### check_ci(Sub-Agent: check-ci)

**Description**: Verify CI passes on pull request

**Model**: haiku

**Prompt**:

```
Check that CI passes on the PR:
1. Get PR number from previous output
2. Run: gh pr checks <PR_NUMBER> --watch --fail-fast
3. Wait for checks to complete (timeout 10 min)
4. Report each check status
5. Return PASS or FAIL with details
```

#### fix_ci(Sub-Agent: fix-ci)

**Description**: Fix CI-specific failures

**Model**: sonnet

**Prompt**:

```
CI failed on the PR. Common CI-only failures:
- Formatting check, lint warnings, audit vulnerabilities
- Cross-compile failures, Docker build issues
Fix, commit, push. CI re-runs automatically. Report what was fixed.
```

### Prompt Node Details

#### pick_tasks(Select tasks from backlog)

```
Select tasks for implementation:
1. Check project board / issue tracker for assigned tasks
2. Select non-conflicting tasks that can be implemented in parallel
3. Classify each task by component and complexity
4. Report selected tasks with their branches
```

#### fetch_branches(Create feature branches)

```
For each selected task, create a feature branch:
1. git fetch origin
2. git checkout develop && git pull
3. git checkout -b feat/{component}/{task-name} develop
4. Update task status to In Progress
```

#### create_pr(Create pull request)

```
Create PR for the completed work:
1. Ensure branch is up to date
2. gh pr create --base develop --title "{summary}" --body "{details}"
3. Include: task list, changes summary, test results
4. Return the PR number
```

#### merge_pr(Merge PR after CI passes)

```
CI passed. Merge the PR:
1. gh pr merge <PR_NUMBER> --merge
2. Clean up remote feature branches
3. Sync local branches
```

#### update_docs(Update documentation)

```
After merge, update project documentation:
1. Update relevant CHANGELOG
2. Update module docs if public APIs changed
3. Update user-facing docs if behavior changed
```

### If/Else Node Details

#### build_check(Binary Branch)

**Evaluation Target**: Result of full build verification

- **Pass**: Build passes — proceed to create PR
- **Fail**: Build failure — attempt fix

#### retry_check(Binary Branch)

**Evaluation Target**: Did the build fix resolve the failure?

- **Pass**: Build now passes after fix
- **Still Failing**: Needs manual intervention

#### ci_check(Binary Branch)

**Evaluation Target**: CI results on PR

- **CI Pass**: All CI checks passed
- **CI Fail**: One or more CI checks failed

#### ci_retry_check(Binary Branch)

**Evaluation Target**: CI results after fix attempt

- **CI Pass**: All CI checks now pass
- **CI Still Failing**: Needs manual intervention
