#!/usr/bin/env bash
# Destructive Operation Guard — PreToolUse hook for Bash tool
# Hard-blocks dangerous git operations, force pushes, and destructive rm commands.
# These are always blocked regardless of workflow context.
#
# Generic version — adapted from PTS-PIPELINE for use in any project.

set -euo pipefail

# Read the command from TOOL_INPUT (JSON with "command" field)
if [ -z "${TOOL_INPUT:-}" ]; then
  exit 0
fi

# Parse command from JSON — use jq if available, fall back to python3, then regex
if command -v jq &>/dev/null; then
  COMMAND=$(echo "$TOOL_INPUT" | jq -r '.command // empty' 2>/dev/null || true)
elif command -v python3 &>/dev/null; then
  COMMAND=$(python3 -c "import json,sys; print(json.loads(sys.stdin.read()).get('command',''))" <<< "$TOOL_INPUT" 2>/dev/null || true)
else
  # Fallback: extract command value with grep/sed
  COMMAND=$(echo "$TOOL_INPUT" | grep -oP '"command"\s*:\s*"([^"]*)"' 2>/dev/null | sed 's/"command"\s*:\s*"//;s/"$//' || true)
fi
if [ -z "$COMMAND" ]; then
  exit 0
fi

# --- Check 1: git reset --hard ---
if echo "$COMMAND" | grep -qP "git\s+reset\s+--hard" 2>/dev/null; then
  echo "BLOCK: 'git reset --hard' is a destructive operation that discards uncommitted changes." >&2
  echo "Use 'git stash' to save changes, or 'git reset --soft' / 'git reset --mixed' for safer alternatives." >&2
  exit 2
fi

# --- Check 2: git push --force (to any branch) ---
if echo "$COMMAND" | grep -qP "git\s+push\s+.*(-f|--force(?!-with-lease))" 2>/dev/null; then
  # Extra severity for main/develop
  if echo "$COMMAND" | grep -qP "(main|master|develop)" 2>/dev/null; then
    echo "BLOCK: Force push to main/develop is extremely dangerous and can destroy shared history." >&2
    exit 2
  fi
  echo "BLOCK: 'git push --force' can overwrite remote history. Use '--force-with-lease' for safer force pushes." >&2
  exit 2
fi

# --- Check 3: git clean -f ---
if echo "$COMMAND" | grep -qP "git\s+clean\s+.*-f" 2>/dev/null; then
  echo "BLOCK: 'git clean -f' permanently deletes untracked files." >&2
  echo "Use 'git clean -n' (dry run) first to see what would be deleted." >&2
  exit 2
fi

# --- Check 4: git checkout . / git restore . (discard all changes) ---
if echo "$COMMAND" | grep -qP "git\s+checkout\s+\.\s*$" 2>/dev/null; then
  echo "BLOCK: 'git checkout .' discards all unstaged changes in the working directory." >&2
  echo "Use 'git stash' to save changes, or checkout specific files instead." >&2
  exit 2
fi

if echo "$COMMAND" | grep -qP "git\s+restore\s+\.\s*$" 2>/dev/null; then
  echo "BLOCK: 'git restore .' discards all unstaged changes in the working directory." >&2
  echo "Use 'git stash' to save changes, or restore specific files instead." >&2
  exit 2
fi

# --- Check 5: rm -rf on critical project directories ---
if echo "$COMMAND" | grep -qP "rm\s+(-rf|-fr|--recursive\s+--force)\s+" 2>/dev/null; then
  PROTECTED_DIRS="src/ lib/ app/ backend/ frontend/ shared/ docs/ .claude/ .github/"
  for dir in $PROTECTED_DIRS; do
    if echo "$COMMAND" | grep -q "$dir" 2>/dev/null; then
      echo "BLOCK: 'rm -rf' on protected directory '${dir}' would destroy project files." >&2
      echo "Delete specific files instead, or confirm with the operator first." >&2
      exit 2
    fi
  done
fi

# --- Check 6: git branch -D on protected branches ---
if echo "$COMMAND" | grep -qP "git\s+branch\s+-D\s+(main|master|develop)" 2>/dev/null; then
  echo "BLOCK: Cannot force-delete protected branch. This would lose branch tracking." >&2
  exit 2
fi

# All checks passed
exit 0
