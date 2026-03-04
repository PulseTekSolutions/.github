#!/bin/bash
# SessionStart hook: Check for unprocessed Gemini responses on GitHub Issues
# Looks for issues with ai:awaiting-claude label in the current repo

REPO=$(gh repo view --json nameWithOwner --jq '.nameWithOwner' 2>/dev/null)

if [ -z "$REPO" ]; then
  exit 0
fi

# Check for items awaiting Claude's attention
AWAITING=$(gh issue list --repo "$REPO" --label "ai:awaiting-claude" --state open --json number,title --jq '.[] | "  - #\(.number): \(.title)"' 2>/dev/null)

if [ -n "$AWAITING" ]; then
  echo "UNPROCESSED GEMINI RESPONSES FOUND:"
  echo "$AWAITING"
  echo ""
  echo "Run: /process_response to handle Gemini's feedback."
fi

# Check for items awaiting Claude to run next
RUN_NEXT=$(gh issue list --repo "$REPO" --label "run-next:claude" --state open --json number,title --jq '.[] | "  - #\(.number): \(.title)"' 2>/dev/null)

if [ -n "$RUN_NEXT" ]; then
  echo "ITEMS NEEDING CLAUDE ACTION:"
  echo "$RUN_NEXT"
  echo ""
  echo "Run: /process_response or /fetch_next as appropriate."
fi

exit 0
