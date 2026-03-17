#!/usr/bin/env bash
# PTS-PIPELINE Verification Script
# Checks that all tools are installed and junctions/symlinks are in place.
#
# Works on Windows (Git Bash/MSYS2), Linux, and macOS.
#
# Usage:
#   chmod +x verify-setup.sh
#   ./verify-setup.sh

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

echo ""
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  PTS-PIPELINE — Setup Verification${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

PASS=0
FAIL=0
WARN=0

ok() {
    echo -e "  ${GREEN}[OK]${NC} $1"
    PASS=$((PASS + 1))
}

fail() {
    echo -e "  ${RED}[FAIL]${NC} $1"
    FAIL=$((FAIL + 1))
}

warn() {
    echo -e "  ${YELLOW}[WARN]${NC} $1"
    WARN=$((WARN + 1))
}

# --- CLI Tools ---
echo -e "${CYAN}CLI Tools${NC}"

if command -v node &>/dev/null; then
    ok "Node.js found: $(node --version)"
else
    fail "Node.js not found — install from https://nodejs.org"
fi

if command -v claude &>/dev/null; then
    ok "Claude CLI found"
else
    fail "Claude CLI not found — npm install -g @anthropic-ai/claude-code"
fi

if command -v gemini &>/dev/null; then
    ok "Gemini CLI found"
else
    warn "Gemini CLI not found — follow Google's install docs"
fi

if command -v codex &>/dev/null; then
    ok "Codex CLI found"
else
    warn "Codex CLI not found — npm install -g @openai/codex"
fi

if command -v gh &>/dev/null; then
    ok "GitHub CLI found"
else
    fail "GitHub CLI not found — https://cli.github.com"
fi

echo ""

# --- Directory Structure ---
echo -e "${CYAN}Directory Structure${NC}"

if [ -d ".git" ]; then
    ok "Git repository detected"
else
    fail "Not in a git repository root"
fi

if [ -d "PTS-PIPELINE" ]; then
    ok "PTS-PIPELINE/ directory exists"
else
    fail "PTS-PIPELINE/ directory missing"
fi

# Check agents junction/symlink
if [ -L ".claude/agents" ] || [ -d ".claude/agents" ]; then
    # Verify it points to the right place
    if [ -f ".claude/agents/_ROSTER.md" ]; then
        ok ".claude/agents -> PTS-PIPELINE/Corporate/Employees (verified)"
    else
        warn ".claude/agents exists but may not point to the right location"
    fi
else
    fail ".claude/agents junction/symlink missing — run setup script"
fi

# Check commands junction/symlink
if [ -L ".claude/commands" ] || [ -d ".claude/commands" ]; then
    if [ -f ".claude/commands/brainstorm.md" ]; then
        ok ".claude/commands -> PTS-PIPELINE/AI-TOOLS/claude/commands (verified)"
    else
        warn ".claude/commands exists but may not point to the right location"
    fi
else
    fail ".claude/commands junction/symlink missing — run setup script"
fi

# Check transit directory
if [ -d "PTS-PIPELINE/transit" ]; then
    ok "transit/ directory exists"
else
    fail "transit/ directory missing"
fi

echo ""

# --- Build Tools (optional) ---
echo -e "${CYAN}Build Tools (optional)${NC}"

if command -v cargo &>/dev/null; then
    ok "Cargo found: $(cargo --version 2>/dev/null | head -1)"
else
    warn "Cargo not found — needed for Rust projects"
fi

if command -v npm &>/dev/null; then
    ok "npm found: $(npm --version)"
else
    warn "npm not found — needed for frontend projects"
fi

if command -v docker &>/dev/null; then
    ok "Docker found"
else
    warn "Docker not found — needed for container builds"
fi

echo ""

# --- Summary ---
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  Summary${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""
echo -e "  ${GREEN}Passed: $PASS${NC}  ${YELLOW}Warnings: $WARN${NC}  ${RED}Failed: $FAIL${NC}"
echo ""

if [ "$FAIL" -eq 0 ]; then
    echo -e "  ${GREEN}All checks passed. Pipeline is ready.${NC}"
    echo -e "  Run: ${GREEN}claude /brainstorm${NC} to start."
else
    echo -e "  ${RED}Some checks failed. Fix the issues above and re-run.${NC}"
fi
echo ""

exit $FAIL
