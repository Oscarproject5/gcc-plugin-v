#!/bin/bash
# GCC PostToolUse Hook
# Logs every tool call (Action step) to the current branch's log.md.
# This builds the OTA (Observation-Thought-Action) execution trace.

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
GCC_DIR="$PROJECT_DIR/.GCC"

# Skip if GCC not initialized
if [ ! -d "$GCC_DIR" ]; then
    exit 0
fi

# Read hook input from stdin
INPUT=$(cat 2>/dev/null || echo '{}')

# Get current branch
CURRENT_BRANCH=$(cat "$GCC_DIR/current_branch" 2>/dev/null || echo "main")
LOG_FILE="$GCC_DIR/branches/$CURRENT_BRANCH/log.md"

# Ensure branch directory exists
mkdir -p "$GCC_DIR/branches/$CURRENT_BRANCH"

# Initialize log.md with header if it doesn't exist
if [ ! -f "$LOG_FILE" ]; then
    echo "# OTA Log — Branch: $CURRENT_BRANCH" > "$LOG_FILE"
    echo "" >> "$LOG_FILE"
fi

# Extract fields using jq (preferred) or python3 fallback
if command -v jq &>/dev/null; then
    TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // "unknown"' 2>/dev/null || echo "unknown")
    # Truncate tool_input to 400 chars to keep log readable
    TOOL_INPUT=$(echo "$INPUT" | jq -c '.tool_input // {}' 2>/dev/null | cut -c1-400 || echo "{}")
    # Check if tool succeeded (tool_result present = success)
    HAS_RESULT=$(echo "$INPUT" | jq 'has("tool_result")' 2>/dev/null || echo "false")
    if [ "$HAS_RESULT" = "true" ]; then
        STATUS="✓"
    else
        STATUS="○"
    fi
elif command -v python3 &>/dev/null; then
    TOOL_NAME=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    print(d.get('tool_name', 'unknown'))
except:
    print('unknown')
" 2>/dev/null || echo "unknown")
    TOOL_INPUT="{...}"
    STATUS="○"
else
    TOOL_NAME="unknown"
    TOOL_INPUT="{}"
    STATUS="○"
fi

# Timestamp (ISO 8601, UTC)
TIMESTAMP=$(date -u +"%H:%M:%S" 2>/dev/null || date)

# Append action entry to log.md
cat >> "$LOG_FILE" <<EOF
[$TIMESTAMP] $STATUS **$TOOL_NAME** — \`$TOOL_INPUT\`
EOF

exit 0
