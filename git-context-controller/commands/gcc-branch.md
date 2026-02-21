---
description: Create a new GCC branch to explore an alternative approach in isolation, without affecting the current branch. Like git branch, sandboxes a new line of reasoning. Switch back with /gcc-branch main.
argument-hint: "<branch-name>"
allowed-tools: [Read, Write, Bash]
---

Create or switch to a GCC branch for isolated exploration.

## Steps

1. **Get branch name**
   - If an argument was provided, use it as the branch name (enforce kebab-case)
   - If not, list existing branches and ask: "Branch name? (kebab-case, e.g. 'rag-memory-experiment')"

2. **Read current state**
   - `$CLAUDE_PROJECT_DIR/.GCC/current_branch` → get `PARENT_BRANCH`

3. **Check if branch exists**
   - Look for `$CLAUDE_PROJECT_DIR/.GCC/branches/<name>/`
   - If it exists, ask: "Branch '<name>' already exists. Switch to it? (yes/no)"
     - If yes: update `current_branch` file and report "Switched to branch '<name>'"
     - If no: cancel

4. **Get branch purpose**
   - Ask: "What is the purpose of this branch? What hypothesis are you exploring?"

5. **Create branch directory**
   ```bash
   mkdir -p "$CLAUDE_PROJECT_DIR/.GCC/branches/<name>"
   ```

6. **Copy parent metadata**
   - Read `$CLAUDE_PROJECT_DIR/.GCC/branches/PARENT_BRANCH/metadata.yaml`
   - Write it to the new branch's `metadata.yaml` with `branch: <name>` and `parent: PARENT_BRANCH`

7. **Write initial `commit.md`**:
   ```markdown
   # Commit Log — Branch: <name>

   **Created**: [ISO date]
   **Parent Branch**: [parent branch]

   ## Branch Purpose
   [User's explanation: what hypothesis is being explored, why this alternative approach]

   *No commits yet. Use /gcc-commit to save milestones.*
   ```

8. **Write empty `log.md`**:
   ```markdown
   # OTA Log — Branch: <name>

   ```

9. **Update `.GCC/current_branch`**
   ```bash
   echo "<name>" > "$CLAUDE_PROJECT_DIR/.GCC/current_branch"
   ```

10. **Update `main.md`** — add the new branch to the "## Branches" section

11. **Confirm**:
    "✓ Created and switched to branch `<name>`.
    Your `<parent>` branch is fully preserved.

    - Use /gcc-commit to save milestones on this branch
    - Use /gcc-merge <name> to integrate results back
    - Use /gcc-branch <parent> to switch back anytime"
