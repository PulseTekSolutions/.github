@echo off
REM PTS-PIPELINE Setup — Windows Batch Script
REM Creates directory junctions from .claude/ to PTS-PIPELINE/
REM Installs safety hooks
REM Idempotent: safe to run multiple times
REM
REM Run from repository root:
REM   workflow-export\scripts\setup-pipeline.cmd

echo.
echo ========================================
echo   PTS-PIPELINE — Directory Setup
echo   Windows (directory junctions)
echo ========================================
echo.

REM --- Verify we're in the repo root ---
if not exist ".git" (
    echo ERROR: Run this script from the repository root.
    echo   cd your-repo
    echo   workflow-export\scripts\setup-pipeline.cmd
    exit /b 1
)

REM --- Verify PTS-PIPELINE exists ---
if not exist "PTS-PIPELINE" (
    echo ERROR: PTS-PIPELINE directory not found.
    echo   Copy it first: xcopy /E workflow-export\PTS-PIPELINE PTS-PIPELINE\
    exit /b 1
)

REM --- Create .claude directory if needed ---
if not exist ".claude" mkdir ".claude"

REM --- Junction: .claude\agents -> PTS-PIPELINE\Corporate\Employees ---
echo [1/6] Setting up agents junction...
if exist ".claude\agents" (
    echo   Removing existing .claude\agents...
    rmdir ".claude\agents" 2>nul
    if exist ".claude\agents" (
        echo   WARNING: Could not remove .claude\agents — it may be a real directory.
        echo   Back it up and remove manually, then re-run this script.
        goto :skip_agents
    )
)
mklink /J ".claude\agents" "PTS-PIPELINE\Corporate\Employees"
if %errorlevel% equ 0 (
    echo   OK: .claude\agents -^> PTS-PIPELINE\Corporate\Employees
) else (
    echo   FAIL: Could not create junction. Try running as Administrator.
)
:skip_agents

REM --- Junction: .claude\commands -> PTS-PIPELINE\AI-TOOLS\claude\commands ---
echo [2/6] Setting up commands junction...
if exist ".claude\commands" (
    echo   Removing existing .claude\commands...
    rmdir ".claude\commands" 2>nul
    if exist ".claude\commands" (
        echo   WARNING: Could not remove .claude\commands — it may be a real directory.
        goto :skip_commands
    )
)
mklink /J ".claude\commands" "PTS-PIPELINE\AI-TOOLS\claude\commands"
if %errorlevel% equ 0 (
    echo   OK: .claude\commands -^> PTS-PIPELINE\AI-TOOLS\claude\commands
) else (
    echo   FAIL: Could not create junction. Try running as Administrator.
)
:skip_commands

REM --- Junction: CLAUDE.md -> PTS-PIPELINE\AI-TOOLS\claude\CLAUDE.md ---
echo [3/6] Setting up CLAUDE.md junction...
if exist "CLAUDE.md" (
    echo   Removing existing CLAUDE.md...
    del "CLAUDE.md" 2>nul
)
mklink "CLAUDE.md" "PTS-PIPELINE\AI-TOOLS\claude\CLAUDE.md"
if %errorlevel% equ 0 (
    echo   OK: CLAUDE.md -^> PTS-PIPELINE\AI-TOOLS\claude\CLAUDE.md
) else (
    echo   WARN: File symlink may require Developer Mode or Admin.
    echo   Alternative: copy PTS-PIPELINE\AI-TOOLS\claude\CLAUDE.md to CLAUDE.md
)

REM --- Create transit directory ---
echo [4/6] Setting up transit directory...
if not exist "PTS-PIPELINE\transit" mkdir "PTS-PIPELINE\transit"
echo   OK: transit/ directory ready

REM --- Install safety hooks ---
echo [5/6] Installing safety hooks...
if not exist ".claude\hooks" mkdir ".claude\hooks"
if exist "workflow-export\hooks\hallucination-guard.sh" (
    copy "workflow-export\hooks\hallucination-guard.sh" ".claude\hooks\hallucination-guard.sh" >nul
    echo   OK: Installed hallucination-guard.sh
)
if exist "workflow-export\hooks\destructive-op-guard.sh" (
    copy "workflow-export\hooks\destructive-op-guard.sh" ".claude\hooks\destructive-op-guard.sh" >nul
    echo   OK: Installed destructive-op-guard.sh
)
if exist "workflow-export\hooks\zone-boundary-guard.sh" (
    copy "workflow-export\hooks\zone-boundary-guard.sh" ".claude\hooks\zone-boundary-guard.sh" >nul
    echo   OK: Installed zone-boundary-guard.sh
)

REM --- Register hooks in settings.json ---
echo [6/6] Registering hooks in settings.json...
if not exist ".claude\settings.json" (
    (
        echo {
        echo   "hooks": {
        echo     "PreToolUse": [
        echo       {
        echo         "matcher": "Bash",
        echo         "hooks": [
        echo           {
        echo             "type": "command",
        echo             "command": "bash .claude/hooks/hallucination-guard.sh"
        echo           },
        echo           {
        echo             "type": "command",
        echo             "command": "bash .claude/hooks/destructive-op-guard.sh"
        echo           }
        echo         ]
        echo       },
        echo       {
        echo         "matcher": "Edit|Write",
        echo         "hooks": [
        echo           {
        echo             "type": "command",
        echo             "command": "bash .claude/hooks/zone-boundary-guard.sh"
        echo           }
        echo         ]
        echo       }
        echo     ]
        echo   }
        echo }
    ) > ".claude\settings.json"
    echo   OK: Created .claude\settings.json with hook registrations
) else (
    echo   SKIP: .claude\settings.json already exists — add hooks manually if needed
)

REM --- Verification ---
echo.
echo ========================================
echo   Verification
echo ========================================
echo.

set PASS=0
set FAIL=0

if exist ".claude\agents" (
    echo   [OK] .claude\agents junction exists
    set /a PASS+=1
) else (
    echo   [FAIL] .claude\agents junction missing
    set /a FAIL+=1
)

if exist ".claude\commands" (
    echo   [OK] .claude\commands junction exists
    set /a PASS+=1
) else (
    echo   [FAIL] .claude\commands junction missing
    set /a FAIL+=1
)

if exist "PTS-PIPELINE\transit" (
    echo   [OK] transit/ directory exists
    set /a PASS+=1
) else (
    echo   [FAIL] transit/ directory missing
    set /a FAIL+=1
)

if exist ".claude\hooks\hallucination-guard.sh" (
    echo   [OK] hallucination guard hook installed
    set /a PASS+=1
) else (
    echo   [FAIL] hallucination guard hook missing
    set /a FAIL+=1
)

if exist ".claude\hooks\destructive-op-guard.sh" (
    echo   [OK] destructive op guard hook installed
    set /a PASS+=1
) else (
    echo   [FAIL] destructive op guard hook missing
    set /a FAIL+=1
)

if exist ".claude\hooks\zone-boundary-guard.sh" (
    echo   [OK] zone boundary guard hook installed
    set /a PASS+=1
) else (
    echo   [FAIL] zone boundary guard hook missing
    set /a FAIL+=1
)

echo.
echo   Results: %PASS% passed, %FAIL% failed
echo.

if %FAIL% gtr 0 (
    echo   Some steps failed. Try running as Administrator.
) else (
    echo   Setup complete. Run: claude /brainstorm
)
echo.
