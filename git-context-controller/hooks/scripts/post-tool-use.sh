#!/bin/bash
# GCC PostToolUse Hook (bash fallback)
# NOTE: On Windows/MSYS2, the Node.js version (post-tool-use.js) is used instead.
# This bash version is kept as a reference but is no longer wired into hooks.json.
# The MSYS2 bash long-path stdin bug causes cat to get empty stdin when the script
# is invoked with a long absolute path — Node.js does not have this limitation.

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
GCC_DIR="$PROJECT_DIR/.GCC"

if [ ! -d "$GCC_DIR" ]; then exit 0; fi

INPUT=$(cat 2>/dev/null || echo '{}')

CURRENT_BRANCH=$(cat "$GCC_DIR/current_branch" 2>/dev/null || echo "main")
LOG_FILE="$GCC_DIR/branches/$CURRENT_BRANCH/log.md"
mkdir -p "$GCC_DIR/branches/$CURRENT_BRANCH"

if [ ! -f "$LOG_FILE" ]; then
    echo "# OTA Log — Branch: $CURRENT_BRANCH" > "$LOG_FILE"
    echo "" >> "$LOG_FILE"
fi

TOOL_NAME="unknown"
TOOL_INPUT="{}"
STATUS="○"

if command -v jq &>/dev/null 2>&1; then
    TOOL_NAME=$(printf '%s' "$INPUT" | jq -r '.tool_name // "unknown"' 2>/dev/null || echo "unknown")
    TOOL_INPUT=$(printf '%s' "$INPUT" | jq -c '.tool_input // {}' 2>/dev/null | cut -c1-400 || echo "{}")
    if printf '%s' "$INPUT" | jq -e 'has("tool_response")' &>/dev/null 2>&1; then STATUS="✓"; fi
elif command -v node &>/dev/null 2>&1; then
    _PARSED=$(printf '%s' "$INPUT" | node -e "
let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{
try{const o=JSON.parse(d);console.log((o.tool_name||'unknown').replace(/[\n\r]/g,''));
console.log(JSON.stringify(o.tool_input||{}).slice(0,400));
console.log(o.tool_response!=null?'true':'false');}
catch(e){console.log('unknown');console.log('{}');console.log('false');}
});" 2>/dev/null || printf 'unknown\n{}\nfalse\n')
    TOOL_NAME=$(printf '%s' "$_PARSED" | sed -n '1p')
    TOOL_INPUT=$(printf '%s' "$_PARSED" | sed -n '2p')
    _HAS=$(printf '%s' "$_PARSED" | sed -n '3p')
    [ "$_HAS" = "true" ] && STATUS="✓"
elif command -v python3 &>/dev/null 2>&1; then
    _PARSED=$(printf '%s' "$INPUT" | python3 -c "
import sys,json
try:
    d=json.loads(sys.stdin.read());name=str(d.get('tool_name','unknown')).replace('\n','')
    inp=json.dumps(d.get('tool_input',{}))[:400];has='true' if 'tool_response' in d else 'false'
    print(name);print(inp);print(has)
except:print('unknown');print('{}');print('false')
" 2>/dev/null || printf 'unknown\n{}\nfalse\n')
    TOOL_NAME=$(printf '%s' "$_PARSED" | sed -n '1p')
    TOOL_INPUT=$(printf '%s' "$_PARSED" | sed -n '2p')
    _HAS=$(printf '%s' "$_PARSED" | sed -n '3p')
    [ "$_HAS" = "true" ] && STATUS="✓"
fi

TIMESTAMP=$(date -u +"%H:%M:%S" 2>/dev/null || date)
printf '[%s] %s **%s** — `%s`\n' "$TIMESTAMP" "$STATUS" "$TOOL_NAME" "$TOOL_INPUT" >> "$LOG_FILE"

exit 0
