#!/bin/bash
# Apply standard PulseTek Solutions labels to a repository.
# Usage: ./apply-labels.sh <owner/repo>
#
# Reads labels.json from the same directory as this script and
# creates or updates each label in the target repository.

set -euo pipefail

REPO="${1:?Usage: apply-labels.sh <owner/repo>}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LABELS_FILE="$SCRIPT_DIR/../labels.json"

if [ ! -f "$LABELS_FILE" ]; then
  echo "Error: labels.json not found at $LABELS_FILE"
  exit 1
fi

echo "Applying standard labels to $REPO..."

# Parse each label from the JSON file
COUNT=$(python3 -c "import json; print(len(json.load(open('$LABELS_FILE'))))" 2>/dev/null || \
        node -e "console.log(JSON.parse(require('fs').readFileSync('$LABELS_FILE')).length)")

for i in $(seq 0 $((COUNT - 1))); do
  NAME=$(node -e "const l=JSON.parse(require('fs').readFileSync('$LABELS_FILE'))[$i]; console.log(l.name)")
  COLOR=$(node -e "const l=JSON.parse(require('fs').readFileSync('$LABELS_FILE'))[$i]; console.log(l.color)")
  DESC=$(node -e "const l=JSON.parse(require('fs').readFileSync('$LABELS_FILE'))[$i]; console.log(l.description)")

  # Try to create; if it exists, update it
  if gh label create "$NAME" --repo "$REPO" --color "$COLOR" --description "$DESC" 2>/dev/null; then
    echo "  + Created: $NAME"
  else
    gh label edit "$NAME" --repo "$REPO" --color "$COLOR" --description "$DESC" 2>/dev/null && \
      echo "  ~ Updated: $NAME" || \
      echo "  ! Failed: $NAME"
  fi
done

echo "Done. $COUNT labels applied to $REPO."
