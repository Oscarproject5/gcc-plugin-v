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

USER_PROMPT=""

# Parse JSON with the first available tool
if command -v jq &>/dev/null 2>&1; then
    USER_PROMPT=$(printf '%s' "$INPUT" | jq -r '.user_prompt // ""' 2>/dev/null | cut -c1-800 || echo "")

elif command -v node &>/dev/null 2>&1; then
    USER_PROMPT=$(printf '%s' "$INPUT" | node -e "
let d = '';
process.stdin.on('data', c => d += c);
process.stdin.on('end', () => {
  try {
    const o = JSON.parse(d);
    process.stdout.write((o.user_prompt || '').slice(0, 800));
  } catch(e) {
    process.stdout.write('');
  }
});
" 2>/dev/null || echo "")

elif command -v python3 &>/dev/null 2>&1; then
    USER_PROMPT=$(printf '%s' "$INPUT" | python3 -c "
import sys, json
try:
    d = json.loads(sys.stdin.read())
    print(d.get('user_prompt', '')[:800], end='')
except:
    print('', end='')
" 2>/dev/null || echo "")

elif command -v python &>/dev/null 2>&1; then
    USER_PROMPT=$(printf '%s' "$INPUT" | python -c "
import sys, json
try:
    d = json.loads(sys.stdin.read())
    print(d.get('user_prompt', '')[:800], end='')
except:
    print('', end='')
" 2>/dev/null || echo "")
fi

# Skip empty prompts
if [ -z "$USER_PROMPT" ]; then
    exit 0
fi

TIMESTAMP=$(date -u +"%H:%M:%S" 2>/dev/null || date)

# Write a clear section break + user message to the log
cat >> "$LOG_FILE" <<EOF

---
### User [$TIMESTAMP]
$USER_PROMPT

EOF

exit 0
