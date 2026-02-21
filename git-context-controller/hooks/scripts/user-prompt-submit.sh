#!/bin/bash
# GCC UserPromptSubmit Hook
# Logs each user message to the current branch's log.md.
# Creates "User:" section markers in the OTA trace for navigability.

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
GCC_DIR="$PROJECT_DIR/.GCC"

# Skip if GCC not initialized
if [ ! -d "$GCC_DIR" ]; then
    exit 0
fi

# Read hook input
INPUT=$(cat 2>/dev/null || echo '{}')

# Get current branch
CURRENT_BRANCH=$(cat "$GCC_DIR/current_branch" 2>/dev/null || echo "main")
LOG_FILE="$GCC_DIR/branches/$CURRENT_BRANCH/log.md"

# Ensure branch directory exists
mkdir -p "$GCC_DIR/branches/$CURRENT_BRANCH"

# Initialize log.md if needed
if [ ! -f "$LOG_FILE" ]; then
    echo "# OTA Log — Branch: $CURRENT_BRANCH" > "$LOG_FILE"
    echo "" >> "$LOG_FILE"
fi

# Extract user prompt (truncate to 800 chars)
if command -v jq &>/dev/null; then
    USER_PROMPT=$(echo "$INPUT" | jq -r '.user_prompt // ""' 2>/dev/null | cut -c1-800 || echo "")
elif command -v python3 &>/dev/null; then
    USER_PROMPT=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    print(d.get('user_prompt', '')[:800])
except:
    print('')
" 2>/dev/null || echo "")
else
    USER_PROMPT=""
fi

# Skip empty prompts
if [ -z "$USER_PROMPT" ]; then
    exit 0
fi

TIMESTAMP=$(date -u +"%H:%M:%S" 2>/dev/null || date)

# Write a clear section break + user message to the log
cat >> "$LOG_FILE" <<EOF

---
### 👤 User [$TIMESTAMP]
$USER_PROMPT

EOF

exit 0
