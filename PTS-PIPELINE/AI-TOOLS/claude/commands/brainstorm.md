# /brainstorm — Feature Planning Workflow

Plan a new feature or milestone using Gemini as architect and project manager.

## Workflow Steps

### Step 1: Gather Requirements

Ask the user to describe what they want to build. Collect:
- **Goal**: What should the feature accomplish?
- **Scope**: Which components are affected?
- **Constraints**: Any technical or timeline limitations?
- **Acceptance criteria**: How do we know it's done?

### Step 2: Create a Structured Plan

Write a plan document to the transit directory:

```
PTS-PIPELINE/transit/plan-{feature-name}-{date}.md
```

Plan format:

```markdown
---
type: plan
from: claude
to: gemini
topic: {feature name}
timestamp: {ISO 8601}
---

# Feature Plan: {Feature Name}

## Goal
{What this feature accomplishes}

## Components Affected
- {component-1}: {what changes}
- {component-2}: {what changes}

## Tasks
1. [ ] {Task 1} — {component} — {estimated complexity: S/M/L}
2. [ ] {Task 2} — {component} — {estimated complexity}
3. [ ] {Task 3} — {component} — {estimated complexity}

## Acceptance Criteria
- [ ] {Criterion 1}
- [ ] {Criterion 2}

## Open Questions
- {Question for Gemini to address}

## Dependencies
- {External dependency or prerequisite}
```

### Step 3: Request Review

Notify the user that the plan is ready for Gemini review. If Gemini CLI is
available, invoke it directly. Otherwise, instruct the user to:

```bash
gemini "Review the feature plan in PTS-PIPELINE/transit/plan-{feature-name}.md"
```

### Step 4: Process Feedback

After Gemini reviews, read the response and:
- Incorporate approved changes
- Address open questions
- Update the plan document
- Mark the plan as approved when ready

### Step 5: Hand Off to Implementation

Once the plan is approved:

```
The plan is approved. Run /implement to start building.
```

## Tips

- Break large features into multiple tasks (max 5 per batch)
- Each task should be independently testable
- Flag security-sensitive tasks for security-engineer review
- Include CHANGELOG requirements in the task list
