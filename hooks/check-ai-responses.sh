#!/bin/bash
# SessionStart hook: Check for unprocessed AI responses
#
# Scans a configured responses directory for files that indicate a secondary AI
# (e.g., Gemini, GPT-4, etc.) has responded but Claude has not yet acted.
#
# By default, looks for files matching *GTC*.md (Gemini-to-Claude naming convention)
# with 'status: "sent"' in their frontmatter. Adjust RESPONSES_DIR and the
# filename pattern below to match your project's AI communication convention.
#
# Generic version — adapted from PTS-PIPELINE for use in any project.

# --- Configuration ---
# Directory containing AI response files (relative to repo root)
RESPONSES_DIR="$(git rev-parse --show-toplevel 2>/dev/null)/prompts"

# Filename pattern to match inbound AI responses
# Default: files with GTC (secondary-AI-to-Claude) in the name
RESPONSE_PATTERN="*GTC*.md"

# Frontmatter field that marks a response as unprocessed
UNPROCESSED_STATUS='status:.*sent'
# ---

if [ ! -d "$RESPONSES_DIR" ]; then
  exit 0
fi

# Find non-archived files matching the pattern that have unprocessed status
UNPROCESSED=""
for f in "$RESPONSES_DIR"/$RESPONSE_PATTERN; do
  [ -f "$f" ] || continue
  if grep -q "$UNPROCESSED_STATUS" "$f" 2>/dev/null; then
    UNPROCESSED="$UNPROCESSED\n  - $(basename "$f")"
  fi
done

if [ -n "$UNPROCESSED" ]; then
  echo "UNPROCESSED AI RESPONSES FOUND:$UNPROCESSED"
  echo ""
  echo "Action required: Read the files above and implement the AI's recommendations."
  echo "Then update their status to 'processed' and archive when complete."
fi

exit 0
