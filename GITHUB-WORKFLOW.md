# PulseTek Solutions — GitHub Workflow & Branch Protection Standard

**Scope:** Organization-wide template. Each repo should copy and customize this file with project-specific CI checks and branch names.
**Maintainer:** Any AI agent or developer modifying branch protection must update this document.

---

## Branch Hierarchy

```
main              ← Production releases (locked down)
  └── develop     ← Integration branch (cross-approval required)
        ├── <owner_1>  ← Operator 1's working branch
        └── <owner_2>  ← Operator 2's working branch
```

Each developer works exclusively in their own branch. Feature and fix branches are created off the developer's branch and PR back into it.

---

## Flow Diagram

```mermaid
flowchart TD
    subgraph Work["Work Layer"]
        F1["feat/o1/* or fix/o1/*"]
        F2["feat/o2/* or fix/o2/*"]
    end

    subgraph Owner["Owner Branches"]
        O1["owner_1"]
        O2["owner_2"]
    end

    subgraph Integration["Integration"]
        DEV["develop"]
    end

    subgraph Production["Production"]
        MAIN["main"]
    end

    F1 -->|"PR + optional CI + Gemini review"| O1
    F2 -->|"PR + optional CI + Gemini review"| O2
    O1 -->|"PR + CI + cross-approval"| DEV
    O2 -->|"PR + CI + cross-approval"| DEV
    DEV -->|"PR + cross-approval + all CI"| MAIN
```

---

## PR Lifecycle

```mermaid
flowchart LR
    A["Create feature branch"] --> B["Implement & push"]
    B --> C["Open PR into owner branch"]
    C --> OPT{"ci:aws label?"}
    OPT -->|Yes| AWSCI{"CI passes?"}
    AWSCI -->|No| B
    AWSCI -->|Yes| D{"Gemini approves?"}
    OPT -->|No| D
    D -->|No| B
    D -->|Yes| E["Merge into owner branch"]
    E --> F["Open PR into develop"]
    F --> G{"Cross-approval + CI?"}
    G -->|No| H["Fix issues"]
    H --> F
    G -->|Yes| I["Merge into develop"]
    I --> J["Open PR into main"]
    J --> K{"All checks pass?"}
    K -->|No| L["Fix issues"]
    L --> J
    K -->|Yes| M["Merge into main"]
```

---

## Branch Protection Rules (Template)

### `main` — Production

| Rule | Setting |
|------|---------|
| Required approving reviews | 1+ (cross-approval) |
| Enforce admins | Yes |
| Dismiss stale reviews | Yes |
| Require branch up-to-date | Yes |
| Force push | Blocked |
| Branch deletion | Blocked |

### `develop` — Integration

| Rule | Setting |
|------|---------|
| Required approving reviews | 1 (other developer) |
| Enforce admins | Yes |
| Dismiss stale reviews | Yes |
| Force push | Blocked |
| Branch deletion | Blocked |

### Owner Branches

| Rule | Setting |
|------|---------|
| Branch protection | None (owner + AI push directly) |
| CI on PRs | Yes (PRs targeting owner branches trigger CI) |
| Merge target | `develop` |

---

## Two PR Types

### Code PRs (`feat/*`, `fix/*`)

1. Branch off owner branch
2. Implement, commit, push
3. `gh pr create --base <owner_branch>` — held for Gemini review
4. Post review request comment
5. Wait for Gemini approval
6. Merge into owner branch → PR to develop → PR to main

### Prompt/Docs PRs (`chore/docs/*`, `chore/*`)

1. Branch off owner branch
2. Commit and push
3. `gh pr create --base <owner_branch>`
4. Merge immediately

---

## Standard Labels

| Category | Labels |
|----------|--------|
| **Component** (auto-applied) | `component:*` (project-specific) |
| **Type** (auto-applied) | `type:feature`, `type:fix`, `type:chore`, `type:phase-kickoff` |
| **AI Communication** | `ai:awaiting-gemini`, `ai:awaiting-claude`, `ai:approved`, `ai:veto` |
| **Operator Action** | `run-next:gemini`, `run-next:claude`, `run-next:implement`, `run-next:merge` |
| **Process** | `stale`, `pinned` |
| **Overrides** | `override:issue-gate`, `override:changelog` |
| **CI** | `ci:aws` |

---

## Standard Automation Workflows

| Workflow | Purpose |
|----------|---------|
| Branch Name Check | Validates branch naming convention |
| Auto-Label PRs | Applies component + type labels |
| Changelog Check | Ensures changelogs updated on code PRs |
| Stale Bot | Marks inactive PRs stale (14d), closes after 7 more |
| Issue-First Gate | Warns if priority issues open when PR targets develop |
