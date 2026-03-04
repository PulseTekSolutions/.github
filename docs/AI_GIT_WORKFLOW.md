# PulseTek Flow: Hierarchical Multi-Developer Git Workflow

**Scope:** Organization-wide standard for all PulseTekSolutions repositories.

---

## Overview

PulseTek Solutions uses a **Hierarchical Git Flow** to coordinate multiple developers and their AI agents. This ensures high-quality code through multi-layered reviews and prevents collisions in the shared `develop` branch.

## 1. The Branch Hierarchy

```mermaid
graph TD
    main["main (Production)"]
    develop["develop (Beta/Integration)"]
    o1["owner_1 (Owner Integration)"]
    o2["owner_2 (Owner Integration)"]
    f1["feat/o1/* (Work)"]
    f2["feat/o2/* (Work)"]

    f1 -- "Issue Comments + PR Review" --> o1
    f2 -- "Issue Comments + PR Review" --> o2
    o1 -- "Cross-Review" --> develop
    o2 -- "Cross-Review" --> develop
    develop -- "Final Seal" --> main
```

### Stability Layers

- **`main`**: The immutable production branch. Protected: requires PR + cross-approval.
- **`develop`**: The integration branch (Beta). All stable work lands here.

### Personal Integration Layer

- **`<owner_1>`, `<owner_2>`**: Long-lived personal staging branches. Direct pushes allowed by the respective owner.
- **Isolation**: Work in one personal branch never affects the other until merged into `develop`.

### Work Layer

- **`feat/<owner>/*`, `fix/<owner>/*`**: Ephemeral feature/fix branches. Always branch off and target the developer's personal integration branch.

## 2. The Development Lifecycle

### Step 1: Feature Work (AI Implementation)

1. Claude runs `/pick_next` — posts task-selection comment on the GitHub Issue
2. Gemini reviews and posts approval comment on the Issue
3. Claude creates a work branch off the owner branch
4. Claude implements, tests, and pushes to origin
5. Claude creates a PR targeting the owner branch and posts a review request
6. Gemini reviews the code and posts approval/feedback
7. Once approved, the PR is merged into the owner branch

### Step 2: Milestone Review (Human Integration)

1. Once a feature set is stable in the owner branch, it's ready for `develop`
2. A PR is created from the owner branch to `develop`
3. **Cross-Review**: The other developer reviews the PR for global coherence
4. Merge into `develop`

### Step 3: Production Release

1. When `develop` is verified, a PR is created from `develop` → `main`
2. Requires cross-approval from all active developers

## 3. GitHub Branch Protection (Standard)

| Branch | Approvals Required | Who Approves | Direct Push |
|--------|-------------------|-------------|-------------|
| `main` | 1-2 | Cross-approval | No |
| `develop` | 1 | Other developer | No (admin bypass in emergencies) |
| `<owner>` | 0 | Owner + their AI | Yes (by owner) |

## 4. The Review Chain

```
AI Architect (Gemini)  ──approves──→  Owner Branch
Owner Branch ──merges──→  develop (after Cross-Review)
develop ──merges──→  main (after Team Review)
```

## 5. Task Lifecycle — Skill Orchestration

```mermaid
flowchart TD
    subgraph Pick["1. Task Selection"]
        PN["/pick_next"]
        PN -->|"Caller's pick"| IP1["Board: In Progress"]
        PN -->|"Partner's pick"| TD1["Board: To Do"]
    end

    subgraph Fetch["2. Task Discovery"]
        FN["/fetch_next"]
        FN --> CHK{"Approved or Routine?"}
        CHK -->|"Yes"| IP2["Board: In Progress"]
        CHK -->|"No"| WAIT["Wait for Gemini"]
        IP2 --> FB["Create feature branch"]
    end

    subgraph Implement["3. Implementation"]
        FB --> CODE["Implement on branch"]
        IP1 --> CODE
        CODE --> COMMIT["Commit & push"]
    end

    subgraph Complete["4. Completion"]
        COMMIT --> CT["/complete_task"]
        CT --> VB["/verify_build"]
        VB -->|"PASS"| PR["Create PR"]
        VB -->|"FAIL"| CODE
        PR --> IR["Board: In Review"]
        IR --> LBL["ai:awaiting-gemini"]
    end

    subgraph Review["5. Gemini Review"]
        LBL --> GEM["Gemini reviews"]
        GEM --> GLBL["ai:awaiting-claude"]
    end

    subgraph Process["6. Process Response"]
        GLBL --> PROC["/process_response"]
        PROC --> DEC{"Decision?"}
        DEC -->|"Approved"| APP["ai:approved"]
        DEC -->|"Changes"| CODE
        DEC -->|"Vetoed"| VETO["ai:veto"]
    end

    subgraph Merge["7. Merge & Close"]
        APP --> MRG["Merge PR"]
        MRG --> DONE["Board: Done"]
        DONE --> DEV["PR → develop"]
        DEV --> PROD["PR → main"]
    end
```

### Cross-Agent Prompting

| After this skill... | Run this next... | In which agent? |
|---------------------|-----------------|----------------|
| `/pick_next` | `/fetch_next` | Claude (partner) |
| `/fetch_next` | Implement, then `/complete_task` | Claude (same) |
| `/complete_task` | `/process_review` | **Gemini** |
| Gemini responds | `/process_response` | Claude |
| `/process_response` (approved) | Operator merges PR | Human |
