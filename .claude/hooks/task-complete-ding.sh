#!/bin/bash
# Play a notification sound when Claude finishes a response.
# Uses PowerShell's Console.Beep on Windows, afplay on macOS, paplay on Linux.

if command -v powershell.exe &>/dev/null; then
  powershell.exe -NoProfile -Command "[Console]::Beep(800, 300)"
elif command -v afplay &>/dev/null; then
  afplay /System/Library/Sounds/Ping.aiff &
elif command -v paplay &>/dev/null; then
  paplay /usr/share/sounds/freedesktop/stereo/complete.oga &
fi
