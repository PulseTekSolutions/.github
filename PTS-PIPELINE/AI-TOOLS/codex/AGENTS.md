# Codex — Validator & Parallel Worker

Codex agents run in sandboxed environments for validation, testing, and parallel
execution tasks. They are dispatched by Claude when isolated execution is needed.

## Agent Roles

### Build Validator
Runs the full build pipeline in a clean environment to verify reproducibility.

```
Task: Run the complete build and report pass/fail for each step.

Steps:
1. cargo check --workspace (or equivalent backend build)
2. cargo clippy --workspace -- -D warnings (or equivalent lint)
3. npm run build (or equivalent frontend build)
4. npx tsc --noEmit (or equivalent type check)

Output: Pass/fail status for each step with error details for failures.
```

### Test Runner
Executes the test suite and reports results.

```
Task: Run all tests and report results.

Steps:
1. cargo test --workspace (or equivalent)
2. npm test (or equivalent)

Output: Test count (passed/failed/skipped) with failure details.
```

### Parallel Fixer
When multiple independent fixes are needed, Codex can work on them simultaneously.

```
Task: Fix {specific issue} in {specific file}.

Constraints:
- Only modify the specified file(s)
- Run the relevant build command after fixing
- Report the fix and build result

Output: Fixed code + build verification.
```

## Invocation Patterns

### From Claude CLI

```bash
# Single validation task
codex "Run cargo check --workspace and report any errors"

# Parallel validation
codex "Check if the backend builds" &
codex "Check if the frontend builds" &
wait
```

### From Transit Files

Claude can write a validation request to transit:

```markdown
---
type: validate
from: claude
to: codex
topic: PR #42 build check
timestamp: 2026-03-16T10:00:00Z
---

# Validation Request

## Task
Run the full build pipeline for PR #42.

## Commands
1. cargo check --workspace
2. cargo clippy --workspace -- -D warnings
3. cd frontend && npm run build

## Report To
PTS-PIPELINE/transit/result-pr42-build.md
```

## Sandboxing Benefits

Codex runs in an isolated environment, which means:
- No risk of corrupting the local working tree
- Clean build verification (no stale artifacts)
- Safe to run destructive commands (clean, reset)
- Parallel execution without branch conflicts

## Configuration

Codex agents inherit the project's build configuration. Ensure your project has:
- A working `package.json` or `Cargo.toml` at the root
- Build commands documented in CLAUDE.md
- Test commands that can run without external services (mock/stub dependencies)
