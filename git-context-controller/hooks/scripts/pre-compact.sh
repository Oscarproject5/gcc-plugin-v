#!/bin/bash
# GCC PreCompact Hook
# Injects the current GCC state as a systemMessage that survives context compaction.
# This ensures Claude never loses project roadmap + recent commits even after compression.

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
GCC_DIR="$PROJECT_DIR/.GCC"

# Not a GCC project — nothing to preserve
if [ ! -d "$GCC_DIR" ]; then
    exit 0
fi

CURRENT_BRANCH=$(cat "$GCC_DIR/current_branch" 2>/dev/null || echo "main")
BRANCH_DIR="$GCC_DIR/branches/$CURRENT_BRANCH"

# Build the preserved context string
PRESERVED="[GCC: Context preserved through compaction]
Active Branch: $CURRENT_BRANCH
"

if [ -f "$GCC_DIR/main.md" ]; then
    PRESERVED="$PRESERVED
$(cat "$GCC_DIR/main.md")
"
fi

if [ -f "$BRANCH_DIR/commit.md" ]; then
    PRESERVED="$PRESERVED
--- Recent Commits ($CURRENT_BRANCH) ---
$(tail -80 "$BRANCH_DIR/commit.md")
"
fi

PRESERVED="$PRESERVED
Use /gcc-context for full history. Use /gcc-commit to checkpoint progress."

# Output JSON with systemMessage (survives compaction)
if command -v jq &>/dev/null; then
    jq -n --arg msg "$PRESERVED" '{"systemMessage": $msg}'
elif command -v python3 &>/dev/null; then
    python3 -c "
import sys, json
msg = sys.argv[1]
print(json.dumps({'systemMessage': msg}))
" "$PRESERVED"
else
    # Fallback: escape manually
    ESCAPED=$(echo "$PRESERVED" | sed 's/\\/\\\\/g; s/"/\\"/g; s/$/\\n/' | tr -d '\n')
    echo "{\"systemMessage\": \"$ESCAPED\"}"
fi

exit 0
