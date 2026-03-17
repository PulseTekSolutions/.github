#!/usr/bin/env bash
# Zone Boundary Guard — Prevents cross-zone contamination
#
# Called as a PreToolUse hook for Edit/Write operations.
# Enforces architectural boundaries between project zones to prevent
# accidental cross-contamination of incompatible code.
#
# Configure the ZONE_* variables below to match your project layout.
#
# Exit 0 = allow, Exit 2 = block with message (STDERR)
#
# Generic version — adapted from PTS-PIPELINE for use in any project.

# --- Configuration ---
# Define your project zones and their constraints below.
# Each zone has a path prefix and rules about what it can/cannot contain.

# Zone A: Backend / headless services (no GUI imports)
ZONE_A_PATH="backend/"
ZONE_A_NAME="Zone A (Backend)"
ZONE_A_FORBIDDEN_IMPORTS="use tauri|tauri::|extern crate tauri"
ZONE_A_FORBIDDEN_MSG="must be headless. Cannot import GUI framework crates."

# Zone B: Frontend / UI (no backend-only code)
ZONE_B_PATH="frontend/"
ZONE_B_NAME="Zone B (Frontend)"

# Zone C: Shared libraries (no application-specific code)
ZONE_C_PATH="shared/"
ZONE_C_NAME="Zone C (Shared)"

# --- Parse file path ---
# Hook receives file path via TOOL_INPUT JSON for Edit/Write tools
if [ -z "${TOOL_INPUT:-}" ]; then
  exit 0
fi

# Parse file_path from JSON
if command -v jq &>/dev/null; then
  FILE_PATH=$(echo "$TOOL_INPUT" | jq -r '.file_path // empty' 2>/dev/null || true)
elif command -v python3 &>/dev/null; then
  FILE_PATH=$(python3 -c "import json,sys; d=json.loads(sys.stdin.read()); print(d.get('file_path',''))" <<< "$TOOL_INPUT" 2>/dev/null || true)
else
  FILE_PATH=$(echo "$TOOL_INPUT" | grep -oP '"file_path"\s*:\s*"([^"]*)"' 2>/dev/null | sed 's/"file_path"\s*:\s*"//;s/"$//' || true)
fi

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# --- Zone A: Backend — no GUI imports ---
if echo "$FILE_PATH" | grep -q "$ZONE_A_PATH"; then
  if [ -f "$FILE_PATH" ]; then
    if grep -qE "$ZONE_A_FORBIDDEN_IMPORTS" "$FILE_PATH" 2>/dev/null; then
      echo "BLOCKED: ${ZONE_A_NAME} ${ZONE_A_FORBIDDEN_MSG}" >&2
      echo "Backend services should not depend on GUI frameworks." >&2
      exit 2
    fi
  fi
fi

# --- Zone B: Frontend — warn on backend patterns ---
if echo "$FILE_PATH" | grep -q "$ZONE_B_PATH"; then
  if [ -f "$FILE_PATH" ] && echo "$FILE_PATH" | grep -qE '\.rs$'; then
    if grep -qE 'loop\s*\{' "$FILE_PATH" 2>/dev/null; then
      if grep -qE 'tokio::time::sleep|std::thread::sleep' "$FILE_PATH" 2>/dev/null; then
        echo "WARNING: ${ZONE_B_NAME} should not contain daemon loops (loop + sleep)." >&2
        echo "GUI apps should use async commands, not long-running blocking loops." >&2
        # Warning only, not blocking — some legitimate uses exist
      fi
    fi
  fi
fi

# --- Add more zone checks below as needed ---
# Example: Prevent Zone C (shared) from importing application-specific types
# if echo "$FILE_PATH" | grep -q "$ZONE_C_PATH"; then
#   if [ -f "$FILE_PATH" ]; then
#     if grep -qE 'use (backend|frontend)::' "$FILE_PATH" 2>/dev/null; then
#       echo "BLOCKED: ${ZONE_C_NAME} must not import application-specific types." >&2
#       exit 2
#     fi
#   fi
# fi

exit 0
