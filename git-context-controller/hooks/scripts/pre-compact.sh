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

# Output JSON with systemMessage — try parsers in order
if command -v jq &>/dev/null 2>&1; then
    jq -n --arg msg "$PRESERVED" '{"systemMessage": $msg}'

elif command -v node &>/dev/null 2>&1; then
    node -e "process.stdout.write(JSON.stringify({systemMessage: process.argv[1]}))" "$PRESERVED"

elif command -v python3 &>/dev/null 2>&1; then
    python3 -c "
import sys, json
msg = sys.argv[1]
print(json.dumps({'systemMessage': msg}))
" "$PRESERVED"

elif command -v python &>/dev/null 2>&1; then
    python -c "
import sys, json
msg = sys.argv[1]
print(json.dumps({'systemMessage': msg}))
" "$PRESERVED"

else
    # Last-resort: manual escape (fragile but better than silence)
    ESCAPED=$(printf '%s' "$PRESERVED" | sed 's/\\/\\\\/g; s/"/\\"/g' | awk '{printf "%s\\n", $0}' | tr -d '\n')
    printf '{"systemMessage": "%s"}' "$ESCAPED"
fi

exit 0
