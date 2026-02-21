#!/bin/bash
# GCC Stop Hook
# Blocks session end if significant uncommitted work exists.
# Uses a sentinel file (.GCC/.last_commit_line) to track log growth since last commit.
# Output: JSON with decision "approve" or "block".

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
GCC_DIR="$PROJECT_DIR/.GCC"

# Not a GCC project — let it stop freely
if [ ! -d "$GCC_DIR" ]; then
    echo '{"decision": "approve"}'
    exit 0
fi

CURRENT_BRANCH=$(cat "$GCC_DIR/current_branch" 2>/dev/null || echo "main")
LOG_FILE="$GCC_DIR/branches/$CURRENT_BRANCH/log.md"
SENTINEL="$GCC_DIR/.last_commit_line"

# If no log yet, nothing to commit
if [ ! -f "$LOG_FILE" ]; then
    echo '{"decision": "approve"}'
    exit 0
fi

CURRENT_LINES=$(wc -l < "$LOG_FILE" | tr -d ' ')
LAST_COMMIT_LINE=$(cat "$SENTINEL" 2>/dev/null || echo "0")
NEW_LINES=$((CURRENT_LINES - LAST_COMMIT_LINE))

# Threshold: 15+ new log lines = meaningful work happened
if [ "$NEW_LINES" -gt 15 ]; then
    MSG="GCC: $NEW_LINES actions logged since last commit on branch '$CURRENT_BRANCH'. Run /gcc-commit <summary> to preserve this work to versioned memory, then you can stop."
    echo "{\"decision\": \"block\", \"reason\": \"$MSG\", \"systemMessage\": \"$MSG\"}"
else
    echo '{"decision": "approve"}'
fi
