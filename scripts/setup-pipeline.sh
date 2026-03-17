#!/usr/bin/env bash
# PTS-PIPELINE Setup — Linux / macOS
# Creates symlinks from .claude/ to PTS-PIPELINE/
# Installs safety hooks
# Idempotent: safe to run multiple times
#
# Run from repository root:
#   chmod +x workflow-export/scripts/setup-pipeline.sh
#   ./workflow-export/scripts/setup-pipeline.sh

set -euo pipefail

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  PTS-PIPELINE — Directory Setup${NC}"
echo -e "${CYAN}  Linux / macOS (symlinks)${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

# --- Verify we're in the repo root ---
if [ ! -d ".git" ]; then
    echo -e "${RED}ERROR: Run this script from the repository root.${NC}"
    echo "  cd your-repo"
    echo "  ./workflow-export/scripts/setup-pipeline.sh"
    exit 1
fi

# --- Verify PTS-PIPELINE exists ---
if [ ! -d "PTS-PIPELINE" ]; then
    echo -e "${RED}ERROR: PTS-PIPELINE directory not found.${NC}"
    echo "  Copy it first: cp -r workflow-export/PTS-PIPELINE ./PTS-PIPELINE"
    exit 1
fi

# --- Create .claude directory if needed ---
mkdir -p .claude

# --- Symlink: .claude/agents -> PTS-PIPELINE/Corporate/Employees ---
echo -e "${YELLOW}[1/6] Setting up agents symlink...${NC}"
if [ -L ".claude/agents" ]; then
    rm ".claude/agents"
    echo "  Removed existing symlink"
elif [ -d ".claude/agents" ]; then
    echo -e "  ${YELLOW}WARNING: .claude/agents is a real directory, not a symlink.${NC}"
    echo "  Back it up and remove it, then re-run this script."
    echo "  Skipping..."
fi
if [ ! -e ".claude/agents" ]; then
    ln -s "../PTS-PIPELINE/Corporate/Employees" ".claude/agents"
    echo -e "  ${GREEN}OK: .claude/agents -> PTS-PIPELINE/Corporate/Employees${NC}"
fi

# --- Symlink: .claude/commands -> PTS-PIPELINE/AI-TOOLS/claude/commands ---
echo -e "${YELLOW}[2/6] Setting up commands symlink...${NC}"
if [ -L ".claude/commands" ]; then
    rm ".claude/commands"
    echo "  Removed existing symlink"
elif [ -d ".claude/commands" ]; then
    echo -e "  ${YELLOW}WARNING: .claude/commands is a real directory, not a symlink.${NC}"
    echo "  Back it up and remove it, then re-run this script."
    echo "  Skipping..."
fi
if [ ! -e ".claude/commands" ]; then
    ln -s "../PTS-PIPELINE/AI-TOOLS/claude/commands" ".claude/commands"
    echo -e "  ${GREEN}OK: .claude/commands -> PTS-PIPELINE/AI-TOOLS/claude/commands${NC}"
fi

# --- Symlink: CLAUDE.md -> PTS-PIPELINE/AI-TOOLS/claude/CLAUDE.md ---
echo -e "${YELLOW}[3/6] Setting up CLAUDE.md symlink...${NC}"
if [ -L "CLAUDE.md" ]; then
    rm "CLAUDE.md"
    echo "  Removed existing symlink"
elif [ -f "CLAUDE.md" ]; then
    echo -e "  ${YELLOW}WARNING: CLAUDE.md is a real file, not a symlink.${NC}"
    echo "  Back it up if needed. Skipping to avoid data loss."
fi
if [ ! -e "CLAUDE.md" ]; then
    ln -s "PTS-PIPELINE/AI-TOOLS/claude/CLAUDE.md" "CLAUDE.md"
    echo -e "  ${GREEN}OK: CLAUDE.md -> PTS-PIPELINE/AI-TOOLS/claude/CLAUDE.md${NC}"
fi

# --- Create transit directory ---
echo -e "${YELLOW}[4/6] Setting up transit directory...${NC}"
mkdir -p PTS-PIPELINE/transit
echo -e "  ${GREEN}OK: transit/ directory ready${NC}"

# --- Install safety hooks ---
echo -e "${YELLOW}[5/6] Installing safety hooks...${NC}"
mkdir -p .claude/hooks
HOOKS_SRC=""
if [ -d "workflow-export/hooks" ]; then
    HOOKS_SRC="workflow-export/hooks"
fi
if [ -n "$HOOKS_SRC" ]; then
    for hook in "$HOOKS_SRC"/*.sh; do
        if [ -f "$hook" ]; then
            cp "$hook" ".claude/hooks/"
            chmod +x ".claude/hooks/$(basename "$hook")"
            echo -e "  ${GREEN}OK: Installed $(basename "$hook")${NC}"
        fi
    done
else
    echo -e "  ${YELLOW}SKIP: No hooks found in workflow-export/hooks/${NC}"
fi

# --- Register hooks in settings.json ---
echo -e "${YELLOW}[6/6] Registering hooks in settings.json...${NC}"
if [ ! -f ".claude/settings.json" ]; then
    cat > ".claude/settings.json" << 'SETTINGS_EOF'
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/hallucination-guard.sh"
          },
          {
            "type": "command",
            "command": "bash .claude/hooks/destructive-op-guard.sh"
          }
        ]
      },
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/zone-boundary-guard.sh"
          }
        ]
      }
    ]
  }
}
SETTINGS_EOF
    echo -e "  ${GREEN}OK: Created .claude/settings.json with hook registrations${NC}"
else
    echo -e "  ${YELLOW}SKIP: .claude/settings.json already exists — add hooks manually if needed${NC}"
    echo "  See workflow-export/README.md for hook registration instructions"
fi

# --- Verification ---
echo ""
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  Verification${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

PASS=0
FAIL=0

check() {
    if [ -e "$1" ]; then
        echo -e "  ${GREEN}[OK]${NC} $2"
        PASS=$((PASS + 1))
    else
        echo -e "  ${RED}[FAIL]${NC} $2"
        FAIL=$((FAIL + 1))
    fi
}

check ".claude/agents" ".claude/agents symlink exists"
check ".claude/commands" ".claude/commands symlink exists"
check "PTS-PIPELINE/transit" "transit/ directory exists"
check ".claude/hooks/hallucination-guard.sh" "hallucination guard hook installed"
check ".claude/hooks/destructive-op-guard.sh" "destructive op guard hook installed"
check ".claude/hooks/zone-boundary-guard.sh" "zone boundary guard hook installed"
check ".claude/settings.json" "settings.json exists"

echo ""
echo "  Results: $PASS passed, $FAIL failed"
echo ""

if [ "$FAIL" -gt 0 ]; then
    echo -e "  ${YELLOW}Some steps failed. Check permissions and re-run.${NC}"
else
    echo -e "  ${GREEN}Setup complete. Run: claude /brainstorm${NC}"
fi
echo ""
