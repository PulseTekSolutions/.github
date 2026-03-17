#!/usr/bin/env bash
# PTS-PIPELINE Tool Installer — Linux / macOS
#
# Installs: Claude CLI, Gemini CLI, Codex CLI, GitHub CLI
# Requires: Node.js 18+ (checked first)
#
# Usage:
#   chmod +x install-tools.sh
#   ./install-tools.sh

set -euo pipefail

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  PTS-PIPELINE — Tool Installer${NC}"
echo -e "${CYAN}  Linux / macOS${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

# Detect OS
OS="unknown"
if [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="linux"
fi

# --- Check Node.js ---
echo -e "${YELLOW}[1/5] Checking Node.js...${NC}"
if command -v node &>/dev/null; then
    NODE_VERSION=$(node --version)
    MAJOR=$(echo "$NODE_VERSION" | sed 's/^v//' | cut -d. -f1)
    if [ "$MAJOR" -lt 18 ]; then
        echo -e "  ${RED}FAIL: Node.js $NODE_VERSION found, but 18+ required.${NC}"
        echo -e "  ${RED}Install from https://nodejs.org${NC}"
        exit 1
    fi
    echo -e "  ${GREEN}OK: Node.js $NODE_VERSION${NC}"
else
    echo -e "  ${RED}FAIL: Node.js not found.${NC}"
    echo -e "  ${RED}Install from https://nodejs.org and restart your terminal.${NC}"
    exit 1
fi

# --- Check npm ---
echo -e "${YELLOW}[2/5] Checking npm...${NC}"
if command -v npm &>/dev/null; then
    NPM_VERSION=$(npm --version)
    echo -e "  ${GREEN}OK: npm $NPM_VERSION${NC}"
else
    echo -e "  ${RED}FAIL: npm not found. Reinstall Node.js.${NC}"
    exit 1
fi

# --- Install Claude CLI ---
echo -e "${YELLOW}[3/5] Installing Claude CLI...${NC}"
if npm install -g @anthropic-ai/claude-code &>/dev/null; then
    echo -e "  ${GREEN}OK: Claude CLI installed${NC}"
else
    echo -e "  ${YELLOW}WARN: Could not install Claude CLI.${NC}"
    echo -e "  ${YELLOW}Try: npm install -g @anthropic-ai/claude-code${NC}"
fi

# --- Install Codex CLI ---
echo -e "${YELLOW}[4/5] Installing Codex CLI...${NC}"
if npm install -g @openai/codex &>/dev/null; then
    echo -e "  ${GREEN}OK: Codex CLI installed${NC}"
else
    echo -e "  ${YELLOW}WARN: Could not install Codex CLI.${NC}"
    echo -e "  ${YELLOW}Try: npm install -g @openai/codex${NC}"
fi

# --- Install GitHub CLI ---
echo -e "${YELLOW}[5/5] Installing GitHub CLI...${NC}"
if command -v gh &>/dev/null; then
    echo -e "  ${GREEN}OK: GitHub CLI already installed${NC}"
else
    if [ "$OS" = "macos" ]; then
        echo "  Installing via Homebrew..."
        if command -v brew &>/dev/null; then
            brew install gh &>/dev/null && echo -e "  ${GREEN}OK: GitHub CLI installed${NC}" \
                || echo -e "  ${YELLOW}WARN: brew install gh failed${NC}"
        else
            echo -e "  ${YELLOW}WARN: Homebrew not found. Install gh manually.${NC}"
            echo -e "  ${YELLOW}  brew install gh  OR  https://cli.github.com${NC}"
        fi
    elif [ "$OS" = "linux" ]; then
        echo "  Installing via apt..."
        if command -v apt-get &>/dev/null; then
            # Add GitHub CLI repo
            (type -p wget >/dev/null || sudo apt-get install wget -y) &>/dev/null
            sudo mkdir -p -m 755 /etc/apt/keyrings
            wget -qO- https://cli.github.com/packages/githubcli-archive-keyring.gpg | \
                sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null
            sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
            echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | \
                sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
            sudo apt-get update &>/dev/null && sudo apt-get install gh -y &>/dev/null \
                && echo -e "  ${GREEN}OK: GitHub CLI installed${NC}" \
                || echo -e "  ${YELLOW}WARN: apt install gh failed${NC}"
        else
            echo -e "  ${YELLOW}WARN: apt not available. Install gh manually: https://cli.github.com${NC}"
        fi
    else
        echo -e "  ${YELLOW}WARN: Unknown OS. Install gh manually: https://cli.github.com${NC}"
    fi
fi

# --- Summary ---
echo ""
echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  Installation Complete${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""
echo -e "Next steps — authenticate each tool:"
echo ""
echo -e "  ${GREEN}claude auth login${NC}"
echo -e "  ${GREEN}gh auth login${NC}"
echo -e "  ${GREEN}codex auth login${NC}"
echo ""
echo -e "Gemini CLI:"
echo -e "  ${YELLOW}Follow Google's installation docs for Gemini CLI,${NC}"
echo -e "  ${YELLOW}then run: gemini auth login${NC}"
echo ""
echo -e "After authenticating, run the setup script:"
echo -e "  ${GREEN}./workflow-export/scripts/setup-pipeline.sh${NC}"
echo ""
