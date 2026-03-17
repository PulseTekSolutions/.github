# PTS-PIPELINE Tool Installer — Windows PowerShell
# Run as Administrator for best results
#
# Installs: Claude CLI, Gemini CLI, Codex CLI, GitHub CLI
# Requires: Node.js 18+ (checked first)

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PTS-PIPELINE — Tool Installer" -ForegroundColor Cyan
Write-Host "  Windows PowerShell" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# --- Check Node.js ---
Write-Host "[1/5] Checking Node.js..." -ForegroundColor Yellow
try {
    $nodeVersion = & node --version 2>$null
    if ($nodeVersion) {
        $major = [int]($nodeVersion -replace '^v','').Split('.')[0]
        if ($major -lt 18) {
            Write-Host "  FAIL: Node.js $nodeVersion found, but 18+ required." -ForegroundColor Red
            Write-Host "  Install from https://nodejs.org" -ForegroundColor Red
            exit 1
        }
        Write-Host "  OK: Node.js $nodeVersion" -ForegroundColor Green
    } else {
        throw "not found"
    }
} catch {
    Write-Host "  FAIL: Node.js not found." -ForegroundColor Red
    Write-Host "  Install from https://nodejs.org and restart this terminal." -ForegroundColor Red
    exit 1
}

# --- Check npm ---
Write-Host "[2/5] Checking npm..." -ForegroundColor Yellow
try {
    $npmVersion = & npm --version 2>$null
    Write-Host "  OK: npm $npmVersion" -ForegroundColor Green
} catch {
    Write-Host "  FAIL: npm not found. Reinstall Node.js." -ForegroundColor Red
    exit 1
}

# --- Install Claude CLI ---
Write-Host "[3/5] Installing Claude CLI..." -ForegroundColor Yellow
try {
    & npm install -g @anthropic-ai/claude-code 2>&1 | Out-Null
    $claudeCheck = & claude --version 2>$null
    if ($claudeCheck) {
        Write-Host "  OK: Claude CLI installed ($claudeCheck)" -ForegroundColor Green
    } else {
        Write-Host "  WARN: Install completed but 'claude' not found in PATH." -ForegroundColor Yellow
        Write-Host "  Try restarting your terminal." -ForegroundColor Yellow
    }
} catch {
    Write-Host "  WARN: Could not install Claude CLI via npm." -ForegroundColor Yellow
    Write-Host "  Try manually: npm install -g @anthropic-ai/claude-code" -ForegroundColor Yellow
}

# --- Install Codex CLI ---
Write-Host "[4/5] Installing Codex CLI..." -ForegroundColor Yellow
try {
    & npm install -g @openai/codex 2>&1 | Out-Null
    $codexCheck = & codex --version 2>$null
    if ($codexCheck) {
        Write-Host "  OK: Codex CLI installed ($codexCheck)" -ForegroundColor Green
    } else {
        Write-Host "  WARN: Install completed but 'codex' not found in PATH." -ForegroundColor Yellow
        Write-Host "  Try restarting your terminal." -ForegroundColor Yellow
    }
} catch {
    Write-Host "  WARN: Could not install Codex CLI via npm." -ForegroundColor Yellow
    Write-Host "  Try manually: npm install -g @openai/codex" -ForegroundColor Yellow
}

# --- Install GitHub CLI ---
Write-Host "[5/5] Installing GitHub CLI..." -ForegroundColor Yellow
try {
    $ghCheck = & gh --version 2>$null
    if ($ghCheck) {
        Write-Host "  OK: GitHub CLI already installed" -ForegroundColor Green
    } else {
        throw "not found"
    }
} catch {
    Write-Host "  Installing via winget..." -ForegroundColor Yellow
    try {
        & winget install --id GitHub.cli --accept-package-agreements --accept-source-agreements 2>&1 | Out-Null
        Write-Host "  OK: GitHub CLI installed" -ForegroundColor Green
    } catch {
        Write-Host "  WARN: Could not install GitHub CLI." -ForegroundColor Yellow
        Write-Host "  Try manually: winget install GitHub.cli" -ForegroundColor Yellow
    }
}

# --- Summary ---
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Installation Complete" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps — authenticate each tool:" -ForegroundColor White
Write-Host ""
Write-Host "  claude auth login" -ForegroundColor Green
Write-Host "  gh auth login" -ForegroundColor Green
Write-Host "  codex auth login" -ForegroundColor Green
Write-Host ""
Write-Host "Gemini CLI:" -ForegroundColor White
Write-Host "  Follow Google's installation docs for Gemini CLI," -ForegroundColor Yellow
Write-Host "  then run: gemini auth login" -ForegroundColor Yellow
Write-Host ""
Write-Host "After authenticating, run the setup script:" -ForegroundColor White
Write-Host "  .\workflow-export\scripts\setup-pipeline.cmd" -ForegroundColor Green
Write-Host ""
