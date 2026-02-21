---
description: Checkpoint meaningful progress into GCC version history. Like a git commit, saves a structured summary of what was accomplished to commit.md. Call this when a coherent milestone is reached.
argument-hint: "<summary of what was accomplished>"
allowed-tools: [Read, Write, Bash]
---

Create a GCC commit checkpoint for the current branch.

## Steps

1. **Read current state**
   - `$CLAUDE_PROJECT_DIR/.GCC/current_branch` → get active branch name (call it `BRANCH`)
   - `$CLAUDE_PROJECT_DIR/.GCC/branches/BRANCH/commit.md` → read previous commits
   - `$CLAUDE_PROJECT_DIR/.GCC/branches/BRANCH/log.md` (last 50 lines) → read recent OTA trace

2. **Get commit summary**
   - If a summary argument was provided, use it
   - If not, ask: "Describe what was just accomplished in this milestone:"

3. **Determine branch purpose**
   - If this is the `main` branch: use "Main development track"
   - If another branch: look for the "Branch Purpose" section in `commit.md` and reuse it

4. **Build Previous Progress Summary**
   - Read the most recent commit's "Previous Progress Summary" + "This Commit's Contribution"
   - Combine them into a 2-3 sentence coarse summary of all history so far
   - This becomes the new "Previous Progress Summary"

5. **Write new commit entry** — append to `commit.md`:

   ```markdown
   ---

   ## Commit: [Summary, max 60 chars]
   **Date**: [ISO timestamp]
   **Branch**: [branch name]

   ### Branch Purpose
   [Purpose of this branch — reuse from previous if exists]

   ### Previous Progress Summary
   [2-3 sentence coarse summary of all work BEFORE this commit]

   ### This Commit's Contribution
   [Detailed narrative: what was built, what decisions were made, what was tested,
   what was learned. Be thorough — this is what Claude reads to resume in a new session.
   Include: files changed, functions added, bugs fixed, approach taken, and why.]
   ```

6. **Update roadmap (optional)**
   - Ask: "Should I update main.md with any completed milestones? (yes/no)"
   - If yes, read `main.md`, mark relevant milestones with ✅, update "Active Branch" if changed, rewrite the file

7. **Update the Stop hook sentinel** — run this via Bash so the Stop hook knows a commit just happened:
   ```bash
   wc -l < "$CLAUDE_PROJECT_DIR/.GCC/branches/$(cat $CLAUDE_PROJECT_DIR/.GCC/current_branch)/log.md" | tr -d ' ' > "$CLAUDE_PROJECT_DIR/.GCC/.last_commit_line"
   ```

8. **Confirm**:
   "✓ Committed: '[summary]' to branch `[branch]`
   Run /gcc-context to review your full history."
