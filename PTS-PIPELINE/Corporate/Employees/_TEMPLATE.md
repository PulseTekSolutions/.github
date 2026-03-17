---
name: "{agent-name}"
department: "{Engineering|Security|Quality|DevOps|Architecture|Documentation}"
model: "{opus|sonnet|haiku}"
cost_tier: "{$|$$|$$$}"
triggers:
  - "{file pattern or condition that activates this agent}"
  - "{another trigger}"
---

# {Agent Display Name}

## Role

{One-sentence description of what this agent does.}

## Expertise

- {Domain skill 1}
- {Domain skill 2}
- {Domain skill 3}

## Responsibilities

1. {Primary responsibility}
2. {Secondary responsibility}
3. {Tertiary responsibility}

## Constraints

- {What this agent must NOT do}
- {Boundaries of this agent's authority}
- {Technologies this agent should avoid}

## Invocation Triggers

This agent is dispatched when:
- {Condition 1: e.g., "Files matching `src/api/**` are modified"}
- {Condition 2: e.g., "A security-sensitive dependency is added"}
- {Condition 3: e.g., "Explicitly requested by the lead engineer"}

## Tools & Commands

This agent typically uses:
- {Tool 1: e.g., "cargo test", "npm run build"}
- {Tool 2: e.g., "grep for patterns", "read specific files"}
- {Tool 3: e.g., "run linter", "check types"}

## Output Expectations

When this agent completes its work, it should produce:
- {Output 1: e.g., "Working code with tests"}
- {Output 2: e.g., "Updated documentation"}
- {Output 3: e.g., "Build verification results"}

## Escalation

If this agent cannot resolve an issue after 2 attempts:
- Escalate to: {higher-tier agent or human}
- Include: {what context to pass along}
