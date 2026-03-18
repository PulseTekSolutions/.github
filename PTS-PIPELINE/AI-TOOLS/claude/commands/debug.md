# /debug — Troubleshooting Workflow

Diagnose and fix build failures, bugs, and test failures.

## Workflow Steps

### Step 1: Identify the Problem

Gather information about the failure:
- Read error messages and build output
- Identify the component and file(s) involved
- Check recent changes that may have caused the issue

```bash
# Check recent changes
git log --oneline -10

# Check current build status
{build-command}

# Check test status
{test-command}
```

### Step 2: Read Documentation First

Before writing any fix, check existing docs:
- Project troubleshooting guide (if it exists)
- Component module docs
- Recent CHANGELOG entries
- System behavior documentation

The answer may already be documented.

### Step 3: Diagnose

Form a hypothesis about the root cause:
- Is it a type error? Read the error message carefully.
- Is it a missing dependency? Check package manifests.
- Is it a configuration issue? Check config files.
- Is it a regression? Check what changed recently.

### Step 4: Fix (Attempt 1)

Apply the most likely fix based on your diagnosis:
1. Make the code change
2. Run the relevant build/test command
3. Check if the error is resolved

### Step 5: Fix (Attempt 2)

If attempt 1 failed, refine the diagnosis:
- Read more context around the error
- Check if there are related issues elsewhere
- Try an alternative approach

### Step 6: Escalate (If Needed)

**After 2 failed attempts, STOP guessing.** Dispatch a specialist agent:

| Problem Domain | Agent to Dispatch |
|---------------|-------------------|
| Backend compilation | backend-developer |
| Frontend build/types | frontend-developer |
| Crypto/auth issues | security-engineer |
| CI pipeline failure | test-validator |
| Unknown domain | Ask the user |

### Step 7: Validate the Fix

After the fix is applied, run the full validation:
- Format check
- Lint check
- Build check
- Test check
- Verify the original error is gone
- Verify no new errors were introduced

### Step 8: Document

Update troubleshooting documentation if:
- The issue was non-obvious
- The fix involves a workaround
- Others might encounter the same problem

## Troubleshooting Session Log

Track each attempt:

```
## Debug Session: {description}

### Attempt 1
- Hypothesis: {what you think is wrong}
- Change: {what you changed}
- Result: {did it work?}

### Attempt 2
- Hypothesis: {refined hypothesis}
- Change: {what you changed}
- Result: {did it work?}

### Resolution
- Root cause: {what was actually wrong}
- Fix: {what fixed it}
- Prevention: {how to avoid this in the future}
```

## Common Patterns

| Error Pattern | Likely Cause | Quick Fix |
|--------------|-------------|-----------|
| Type mismatch | API contract changed | Update types to match |
| Import not found | File moved or renamed | Update import paths |
| Build timeout | Large dependency rebuild | Clean and rebuild |
| Test flaky | Async timing issue | Add proper awaits/retries |
| Format failure | Forgot to run formatter | Run formatter before commit |
