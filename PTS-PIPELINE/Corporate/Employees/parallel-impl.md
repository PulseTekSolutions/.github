---
name: parallel-impl
description: Parallel implementation of all batch tasks in isolated worktrees
model: opus
color: blue
---
## Phase 2: Parallel Implementation

For EACH task in the batch manifest, spawn a parallel implementation agent with `isolation: "worktree"`. Each agent runs the full per-task pipeline independently:

### Per-Task Pipeline (each in isolated worktree)
1. **preflight_check** — Validate prerequisites, classify CODE ZONE (Backend-Only, Frontend-Only, Mobile, Cloud, Mixed) and DOMAIN FLAGS (Crypto, Security, etc.)
2. **zone_router** — Route to specialized implementation agent:
   - Backend-Only -> backend-developer agent
   - Frontend-Only -> frontend-developer agent
   - Mobile -> mobile-expert agent
   - Cloud -> cloud-troubleshooter agent
   - Mixed -> implement-1 agent (read all relevant agent definitions)
3. **security_review** — security-engineer scans for vulnerabilities. Critical/High findings trigger security fix.
4. **domain_review_router** — Based on DOMAIN FLAGS, spawn specialist reviewers:
   - Crypto -> crypto-auditor | Security -> security-engineer | Domain-specific -> domain-researcher | None -> skip
5. **test_validation** — test-validator runs format, build, lint, tests, frontend build
6. **update_docs** — Update CHANGELOG, module docs, guides
7. **smoke_test** — Run workspace build check on feature branch
   - If FAIL -> fix-build-1 agent + zone-specific troubleshooter
   - If still failing after retry -> AskUserQuestion: Skip task or fix manually?
8. **complete_task** — Push branch from worktree, create PR to owner branch, merge it, update board

### Agent Spawning Pattern
For each task: `Agent(isolation: "worktree", prompt: "Implement task #NNN on branch feat/p1/component/name...")`

After ALL parallel agents complete, report which tasks succeeded and which were skipped.
