#!/usr/bin/env bash
# Hallucination Guard — PreToolUse hook for Bash tool
# Catches fabricated crate names, Linux-on-Windows commands, non-existent paths, and fake npm packages.
# Most checks are warnings (exit 0), only clearly impossible operations are hard blocks (exit 2).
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

# --- Check 1: Linux-only commands on Windows (hard block) ---
# These commands cannot exist on Windows and indicate a hallucination
# Skip this check on actual Linux/macOS
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || "$OSTYPE" == "win32" ]]; then
  LINUX_ONLY_CMDS="systemctl journalctl apt apt-get dpkg yum dnf pacman zypper service chkconfig update-rc.d timedatectl hostnamectl localectl loginctl networkctl resolvectl"

  for cmd in $LINUX_ONLY_CMDS; do
    # Match command at start of line or after pipe/semicolon/&&, but NOT after remote execution context
    if echo "$COMMAND" | grep -qP "(?<!\w)${cmd}(?:\s|$)" 2>/dev/null; then
      # Allow if it's inside an SSM send-command or SSH (running remotely on Linux)
      if echo "$COMMAND" | grep -q "aws ssm\|ssm send-command\|RunShellScript\|ssh " 2>/dev/null; then
        continue
      fi
      echo "BLOCK: '${cmd}' is a Linux-only command and cannot run on Windows." >&2
      echo "If targeting a remote Linux host, use SSH or a remote execution tool instead." >&2
      exit 2
    fi
  done
fi

# --- Check 2: Fabricated Rust crate names (warning) ---
# Check cargo commands that reference specific crates with -p flag
if echo "$COMMAND" | grep -qP "cargo\s+(check|test|build|clippy|bench|run)\s+.*-p\s+" 2>/dev/null; then
  CRATE=$(echo "$COMMAND" | grep -oP '(?<=-p\s)\S+' 2>/dev/null | head -1)
  if [ -n "$CRATE" ]; then
    # Check workspace crates via Cargo.toml
    WORKSPACE_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || echo ".")"
    if [ -f "$WORKSPACE_ROOT/Cargo.toml" ]; then
      if ! grep -q "\".*${CRATE}\"" "$WORKSPACE_ROOT/Cargo.toml" 2>/dev/null && \
         ! grep -q "'.*${CRATE}'" "$WORKSPACE_ROOT/Cargo.toml" 2>/dev/null && \
         ! find "$WORKSPACE_ROOT" -maxdepth 4 -name "Cargo.toml" -exec grep -l "^name = \"${CRATE}\"" {} \; 2>/dev/null | grep -q .; then
        echo "WARNING: Crate '${CRATE}' not found in workspace. Verify it exists before proceeding." >&2
        # Warning only — exit 0 to allow the command to proceed
      fi
    fi
  fi
fi

# --- Check 3: Non-existent absolute paths (warning) ---
# Catch attempts to read files at absolute Linux paths that don't exist on Windows
if echo "$COMMAND" | grep -qP "^(cat|head|tail|less|more|source|\.)\s+/(?!c/|tmp/|dev/)" 2>/dev/null; then
  TARGET_PATH=$(echo "$COMMAND" | grep -oP '(?:^(?:cat|head|tail|less|more|source|\.)\s+)(/\S+)' 2>/dev/null | head -1)
  if [ -n "$TARGET_PATH" ] && [ ! -e "$TARGET_PATH" ]; then
    echo "WARNING: Path '${TARGET_PATH}' does not exist on this system. This may be a Linux path on a Windows host." >&2
  fi
fi

# --- Check 4: Fabricated npm packages (warning) ---
# Warn on npm install of internal-scoped packages that may not exist
if echo "$COMMAND" | grep -qP "npm\s+install\s+.*@internal/" 2>/dev/null; then
  echo "WARNING: Installing an '@internal/' scoped npm package. Verify this is a real package." >&2
fi

# All checks passed or only warnings issued
exit 0
