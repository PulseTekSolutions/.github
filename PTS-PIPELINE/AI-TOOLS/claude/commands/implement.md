# /implement — Feature Implementation Workflow

Execute an approved plan by implementing tasks, running builds, and creating PRs.

## Workflow Steps

### Step 1: Find the Plan

Look for approved plans in the transit directory:

```bash
ls PTS-PIPELINE/transit/plan-*.md
```

Read the most recent approved plan. If no plan exists, ask the user what to build
or suggest running `/brainstorm` first.

### Step 2: Select Tasks

From the plan, select tasks that can be implemented in parallel (non-conflicting
components). For each task:
- Identify the component and files affected
- Determine which agent to dispatch (backend, frontend, security)
- Estimate build/test commands needed

### Step 3: Create Feature Branches

For each task, create a feature branch:

```bash
git fetch origin
git checkout develop && git pull origin develop
git checkout -b feat/{component}/{task-name} develop
```

### Step 4: Implement

For each task:

1. **Read relevant docs** — Check existing code, API contracts, module docs
2. **Write code** — Implement the feature following project conventions
3. **Format** — Run the formatter (e.g., `cargo fmt`, `prettier`)
4. **Lint** — Run the linter (e.g., `cargo clippy`, `eslint`)
5. **Build** — Verify the build succeeds
6. **Test** — Run relevant tests

### Step 5: Validate

Dispatch the test-validator agent to run the full validation checklist:
- Format check
- Lint check
- Build check
- Test check
- CHANGELOG entry check

### Step 6: Create Pull Request

For each completed task:

```bash
git add {changed-files}
git commit -m "{type}({component}): {description}"
git push -u origin feat/{component}/{task-name}
gh pr create --base develop --title "{description}" --body "{summary}"
```

### Step 7: Update Status

Write a status update to transit:

```
PTS-PIPELINE/transit/status-{feature}-{date}.md
```

Include:
- Tasks completed
- PRs created
- Any issues encountered
- Next steps

### Step 8: Request Review

If Gemini is configured as reviewer, post a review request:

```
PTS-PIPELINE/transit/review-{feature}-{date}.md
```

## Commit Message Format

```
{type}({component}): {short description}

{Optional longer description}
```

Types: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`

## Parallel Implementation

When multiple tasks target different components, implement them in parallel:
- Use separate feature branches
- Dispatch separate agents for each component
- Merge independently after validation

## Error Handling

If a build or test fails:
1. Diagnose the error
2. Fix and re-validate
3. If stuck after 2 attempts, run `/debug`
