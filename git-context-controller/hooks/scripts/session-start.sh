#!/bin/bash
# GCC SessionStart Hook
# Loads versioned project context from .GCC/ at session start.
# Output (stdout) is shown in transcript so Claude reads it as context.

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
GCC_DIR="$PROJECT_DIR/.GCC"

# Silently exit if GCC not initialized in this project
if [ ! -d "$GCC_DIR" ]; then
    exit 0
fi

# Read current branch
CURRENT_BRANCH=$(cat "$GCC_DIR/current_branch" 2>/dev/null || echo "main")
BRANCH_DIR="$GCC_DIR/branches/$CURRENT_BRANCH"

echo "╔══════════════════════════════════════════════╗"
echo "║  GCC: Git-Context-Controller — Session Start ║"
echo "╚══════════════════════════════════════════════╝"
echo "Active Branch : $CURRENT_BRANCH"
echo "Project Root  : $PROJECT_DIR"
echo ""

# Show main.md (project roadmap)
if [ -f "$GCC_DIR/main.md" ]; then
    echo "━━━ Project Roadmap (main.md) ━━━"
    cat "$GCC_DIR/main.md"
    echo ""
fi

# Show recent commit summary from current branch
if [ -f "$BRANCH_DIR/commit.md" ]; then
    echo "━━━ Recent Commits (branch: $CURRENT_BRANCH) ━━━"
    # Show last 60 lines to capture recent milestone history
    tail -60 "$BRANCH_DIR/commit.md"
    echo ""
fi

# List all branches
BRANCHES=$(ls "$GCC_DIR/branches/" 2>/dev/null | tr '\n' ' ')
echo "━━━ All Branches ━━━"
echo "$BRANCHES"
echo ""

echo "━━━ GCC Commands ━━━"
echo "  /gcc-commit <summary>    Checkpoint progress to versioned history"
echo "  /gcc-branch <name>       Isolate an alternative approach"
echo "  /gcc-merge <branch>      Synthesize branch back to main"
echo "  /gcc-context [options]   Retrieve history at any granularity"
echo ""
echo "Context loaded. Continuing from where you left off."
echo "══════════════════════════════════════════════════"

exit 0
