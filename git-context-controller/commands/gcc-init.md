---
description: Initialize the Git-Context-Controller for the current project. Creates the .GCC/ directory with main.md roadmap and branches/main/ structure. Run once per project.
argument-hint: "[project goal]"
allowed-tools: [Read, Write, Bash]
---

Initialize GCC (Git-Context-Controller) for this project.

## Steps

1. **Check for existing GCC**
   - Look for `$CLAUDE_PROJECT_DIR/.GCC/` directory
   - If it already exists, read its `main.md` and ask the user: "GCC already initialized. Reinitialize and reset? (yes/no)"
   - If no, exit without changes

2. **Gather project goal**
   - If an argument was provided, use it as the project goal
   - Otherwise ask: "What is this project's goal? (one sentence)"

3. **Ask about initial milestones**
   - Ask: "List 3-5 initial milestones, or press Enter to skip"
   - Parse the response

4. **Create directory structure**
   Run these commands via Bash:
   ```bash
   mkdir -p "$CLAUDE_PROJECT_DIR/.GCC/branches/main"
   echo "main" > "$CLAUDE_PROJECT_DIR/.GCC/current_branch"
   ```

5. **Write `.GCC/main.md`** with this format:
   ```markdown
   # Project: [Infer project name from directory or goal]

   **Goal**: [User's project goal]
   **Initialized**: [Today's date, ISO format]
   **Active Branch**: main

   ## Milestones
   - [ ] [Milestone 1]
   - [ ] [Milestone 2]
   - [ ] [Milestone 3]

   ## Branches
   - `main` — primary development track

   ## Notes
   *Add cross-session notes here.*
   ```

6. **Write `.GCC/branches/main/commit.md`**:
   ```markdown
   # Commit Log — Branch: main

   *No commits yet. Use /gcc-commit to save your first milestone.*
   ```

7. **Write `.GCC/branches/main/log.md`**:
   ```markdown
   # OTA Log — Branch: main

   ```

8. **Write `.GCC/branches/main/metadata.yaml`**:
   ```yaml
   branch: main
   parent: null
   created: [ISO date]
   file_structure: []
   env_config: {}
   dependencies: []
   notes: ""
   ```

9. **Write or update `CLAUDE.md`** in the project root — this is what drives autonomous GCC behavior.
   - Check if `$CLAUDE_PROJECT_DIR/CLAUDE.md` already exists
   - If it exists, append the GCC block after a `---` separator
   - If not, create it with only the GCC block

   Write this exact content (as the GCC section):
   ````markdown
   ## GCC: Git-Context-Controller

   This project uses GCC for versioned agent memory. You MUST use GCC commands autonomously — do not wait to be asked.

   ### When to COMMIT
   Call `/gcc-commit <summary>` whenever you:
   - Complete a function, class, module, or feature
   - Fix a bug or make an important architectural decision
   - Finish a test, validation, or experiment
   - Reach any milestone that represents coherent, completed work

   Write a thorough "This Commit's Contribution" — future sessions will resume from this summary.

   ### When to BRANCH
   Call `/gcc-branch <name>` when:
   - You want to explore an alternative approach (new algorithm, different API design, etc.)
   - You are about to try something experimental that might not work
   - You need to isolate a parallel workstream from the main track

   ### When to MERGE
   Call `/gcc-merge <branch>` when:
   - An experiment concludes (whether adopted, rejected, or partial)
   - A parallel workstream is complete and should rejoin main

   ### Session discipline
   - Before stopping or considering yourself done: call `/gcc-commit` if any meaningful work was done this session
   - If you are unsure whether to commit: commit. It is better to over-commit than to lose context
   - Use `/gcc-context` at any time to review the full project history
   ````

10. **Confirm to user**:
   "✓ GCC initialized at `.GCC/`

   Claude will now commit, branch, and merge autonomously based on the instructions written to `CLAUDE.md`.
   The Stop hook will also block session end if uncommitted work is detected.

   From now on:
   - Every tool call and user message is logged to `.GCC/branches/main/log.md`
   - Session context loads automatically each time you open this project
   - Claude commits milestones automatically — you can also call `/gcc-commit` manually
   - Use `/gcc-branch <name>` to explore alternative approaches
   - Use `/gcc-context` to review full history"
