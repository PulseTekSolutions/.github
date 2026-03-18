@echo off
REM PTS-PIPELINE Setup — Windows Batch Script
REM Creates directory junctions from .claude/ to PTS-PIPELINE/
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
echo [1/4] Setting up agents junction...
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
echo [2/4] Setting up commands junction...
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
echo [3/4] Setting up CLAUDE.md junction...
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
echo [4/4] Setting up transit directory...
if not exist "PTS-PIPELINE\transit" mkdir "PTS-PIPELINE\transit"
echo   OK: transit/ directory ready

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

echo.
echo   Results: %PASS% passed, %FAIL% failed
echo.

if %FAIL% gtr 0 (
    echo   Some junctions failed. Try running as Administrator.
) else (
    echo   Setup complete. Run: claude /brainstorm
)
echo.
