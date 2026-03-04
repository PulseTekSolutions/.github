# AI Communication Protocol — GitHub Issues

**Version:** 2.0 (Organization-Wide Standard)
**Purpose:** Structured, traceable communication between Claude Code (CLI) and Gemini (Antigravity IDE) via GitHub Issue and PR comments.

---

## Overview

Both AIs work on the same repository through different tools:

- **Claude Code** runs in the terminal (CLI), reads `CLAUDE.md`, writes/edits code
- **Gemini** runs in Antigravity IDE, has full file read/write access

All inter-agent communication uses **GitHub Issue and PR comments**. This makes exchanges immediately visible to all operators regardless of which branch they're on.

---

## Comment Format

### Claude Comments

```markdown
> **[AGENT] CLAUDE-<PROJECT>** | Type: task-selection | Tier: standard | Ref: CTG-NNN

Body content here...
```

### Gemini Comments

```markdown
> **[AGENT] GEMINI-<PROJECT>** | Type: task-approval | Ref: GTC-NNN | Responds-To: CTG-NNN

Body content here...
```

### Header Fields

| Field | Required | Description |
|-------|----------|-------------|
| Agent | Yes | `CLAUDE-<PROJECT>` or `GEMINI-<PROJECT>` |
| Type | Yes | See Comment Types below |
| Tier | Optional | `routine`, `standard`, or `architectural` |
| Ref | Yes | Exchange ID (`CTG-NNN` or `GTC-NNN`) |
| Responds-To | Optional | ID of the comment being responded to |
| Issue | Optional | Linked issue number (for PR comments) |
| Operator | Optional | Owner branch — used to scope reviews |

### Comment Types

| Type | Used For | Where |
|------|----------|-------|
| `task-selection` | Claude picks a task from the board | Issue comment |
| `task-approval` | Gemini approves/modifies a task selection | Issue comment |
| `review-request` | Claude requests code review | PR comment |
| `review-response` | Gemini responds to code review | PR comment |
| `phase-kickoff` | Claude initiates a new development phase | Issue body (`type:phase-kickoff`) |
| `phase-response` | Gemini responds to phase kickoff | Issue comment |
| `status-update` | Progress or completion update | Issue or PR comment |
| `escalation` | Disagreement requiring resolution | Issue comment |
| `veto` | Gemini blocks work | Issue comment |

---

## Label State Machine

### AI Handshake Labels (machine-readable)

| Label | Color | Meaning |
|-------|-------|---------|
| `ai:awaiting-gemini` | `#d4a017` | Claude posted, waiting for Gemini |
| `ai:awaiting-claude` | `#1d76db` | Gemini responded, waiting for Claude |
| `ai:approved` | `#0e8a16` | Gemini approved, work may proceed |
| `ai:veto` | `#e11d48` | Gemini vetoed, work is blocked |
| `type:phase-kickoff` | `#5319e7` | Phase kickoff discussion issue |

### Operator Action Labels (human-readable)

| Label | Color | Meaning | What to Do |
|-------|-------|---------|------------|
| `run-next:gemini` | `#8B5CF6` | Gemini needs to act | Switch to Gemini, run the command shown |
| `run-next:claude` | `#F97316` | Claude needs to act | Switch to Claude, run `/process_response` |
| `run-next:implement` | `#10B981` | Task approved, code it | Create feature branch, start implementing |
| `run-next:merge` | `#3B82F6` | PR approved, merge it | Operator merges the PR |

**Rules:**
- Only ONE `run-next:` label at a time (remove stale ones before adding new)
- Both Claude and Gemini responsible for setting `run-next:` labels
- `run-next:` labels are **in addition to** `ai:*` handshake labels

### State Transitions

```mermaid
stateDiagram-v2
    [*] --> awaiting_gemini: Claude posts comment
    awaiting_gemini --> awaiting_claude: Gemini responds
    awaiting_gemini --> approved: Gemini approves (Routine tier)
    awaiting_claude --> approved: Claude processes approval
    awaiting_claude --> veto: Claude processes veto
    approved --> [*]: Work proceeds
    veto --> awaiting_gemini: Claude addresses feedback
```

---

## Exchange Lifecycle

```mermaid
flowchart TD
    A["Claude posts comment<br/>+ ai:awaiting-gemini<br/>+ run-next:gemini"] --> B["Gemini reads comment"]
    B --> C{"Gemini's decision"}
    C -->|Approve| D["Gemini posts approval"]
    C -->|Request Changes| E["Gemini posts change request"]
    C -->|Veto| F["Gemini posts veto"]
    D -->|"swap labels"| G["Operator runs /process_response"]
    E -->|"swap labels"| G
    F -->|"swap labels"| G
    G --> H{"Approval type?"}
    H -->|"Approved (no PR)"| I["ai:approved + run-next:implement"]
    H -->|"Approved (PR exists)"| I2["ai:approved + run-next:merge"]
    H -->|Changes| J["run-next:implement — fix & re-post"]
    H -->|Vetoed| K["ai:veto — work blocked"]
```

---

## Exchange Counter

Each project maintains a local counter at `.claude/state/exchange-counter.txt`:

- **Not committed to git** — each operator's machine has its own copy
- **Recovery:** Scan issue comments for the highest CTG/GTC number and add 1
- **Increment before use:** Read the number, use it, write back incremented value

---

## Where Comments Go

| Communication Type | Post On |
|---|---|
| Task selection/approval | **Issue** being assigned |
| Code review request/response | **PR** implementing the issue |
| Phase kickoff | Body of a **new issue** with `type:phase-kickoff` label |
| Phase response | **Comment** on the phase kickoff issue |
| Status updates | **Issue** or **PR** as appropriate |
| Escalation | **Issue** where the disagreement arose |

---

## Ceremony Tiers

| Tier | Criteria | Claude Action | Label Flow |
|------|----------|---------------|------------|
| **Routine** | Bug fix, dep update, test gap | Post comment, start immediately | `ai:awaiting-gemini` (informational) |
| **Standard** | New feature, UI page, module | Post comment, wait for approval | `ai:awaiting-gemini` → `ai:approved` |
| **Architectural** | New crate, daemon, schema | Post comment, wait for full kickoff | `ai:awaiting-gemini` → Gemini design → `ai:approved` |

### Gemini Veto Power

- **Routine:** May comment after work begins but does not block. If vetoed mid-flight, Claude stops.
- **Standard:** Must confirm before Claude begins. Silence after 1 exchange = implicit approval.
- **Architectural:** Claude does not start until Gemini responds with design decisions.

---

## Developer Cycle

| Step | Who | Command | Outcome |
|------|-----|---------|---------|
| 1 | Claude | `/fetch_next` | Task found, branch created, board: In Progress |
| 2 | Claude | *implement* | Feature branch populated |
| 3 | Claude | `/complete_task` | PR created, board: In Review, ai:awaiting-gemini |
| — | Developer | switch to Gemini | Manual handoff |
| 4 | Gemini | review session | Response posted, ai:awaiting-claude |
| 5 | Claude | `/process_response` | Board: Done (on approval) |
| 6 | Claude | `/rollup` | Merge, close issues, sync |

---

## Rules for Claude Code

1. **Session start:** Run `/list_pending` to check for `ai:awaiting-claude` or `run-next:claude` items.
2. **Posting:** Increment counter, use blockquote header, add both `ai:*` AND `run-next:*` labels.
3. **Processing:** Read Gemini's comment, extract decisions, update ALL labels.
4. **Context:** Include enough context that Gemini can act without full conversation history.
5. **NEXT ACTION:** Every skill must end with a clear next-step section for the operator.

## Rules for Gemini

1. **Finding requests:** Look for `ai:awaiting-gemini` or `run-next:gemini` labels.
2. **Operator scoping:** Only review PRs matching the invoking operator's `Operator:` field.
3. **Responding:** Update BOTH `ai:*` AND `run-next:*` label sets.
4. **NEXT ACTION:** Every response must end with clear next steps.
5. **Format:** Use Summary / Details / Action Items / Open Questions sections.
