#!/bin/bash
# Play a notification sound when Claude finishes a response.
# Detects OS and uses the appropriate audio command.
# Fails silently if no audio binary is available.
#
# Generic version — no project-specific content.

case "$(uname -s)" in
  Darwin)
    afplay /System/Library/Sounds/Glass.aiff 2>/dev/null || true
    ;;
  Linux)
    paplay /usr/share/sounds/freedesktop/stereo/complete.oga 2>/dev/null || true
    ;;
  MINGW*|MSYS*|CYGWIN*|Windows_NT)
    powershell.exe -NoProfile -Command "[Console]::Beep(800, 300)" 2>/dev/null || true
    ;;
esac
