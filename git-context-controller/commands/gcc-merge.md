---
description: Merge a completed GCC branch's results into the current branch. Synthesizes divergent reasoning paths, updates the project roadmap, and creates a merge commit. Use when an experiment branch reaches a conclusion.
argument-hint: "<branch-to-merge>"
allowed-tools: [Read, Write, Bash]
---

Merge a GCC branch into the current branch.

## Steps

1. **Identify source branch**
   - If an argument was provided, use it as SOURCE_BRANCH
   - If not, list all branches except current and ask: "Which branch should be merged?"
   - Read `.GCC/current_branch` → TARGET_BRANCH (must differ from SOURCE_BRANCH)

2. **Load source branch context (auto-CONTEXT)**
   - Read `.GCC/branches/SOURCE_BRANCH/commit.md` in full
   - Read `.GCC/branches/SOURCE_BRANCH/log.md` (last 50 lines)
   - Summarize in your internal reasoning: what did this branch accomplish? What was its conclusion?

3. **Load target branch context**
   - Read `.GCC/branches/TARGET_BRANCH/commit.md` (last commit)

4. **Determine merge outcome**
   - Ask: "What is the outcome of this merge?"
     - "Adopted: the branch approach is being integrated into main"
     - "Rejected: the approach was explored but not used (document why)"
     - "Partial: some elements are adopted, some discarded"
   - Ask: "Describe the synthesis — what did you learn and what changes going forward?"

5. **Write merge commit** — append to TARGET_BRANCH's `commit.md`:
   ```markdown
   ---

   ## Merge: `<source>` → `<target>`
   **Date**: [ISO timestamp]

   ### Source Branch Purpose
   [Original purpose of the merged branch]

   ### Merged Branch Summary
   [What the source branch accomplished — key findings, decisions, code produced]

   ### Merge Outcome
   [adopted/rejected/partial — explain why, what was learned, what changes now]

   ### Impact on Roadmap
   [How does this merge affect future milestones and approach?]
   ```

6. **Append source log to target log** with origin tags:
   ```markdown

   == Merged from: <source-branch> ==
   [full contents of source branch log.md]
   == End merge from: <source-branch> ==
   ```

7. **Update `main.md`**
   - Read current `main.md`
   - Add merge outcome to relevant milestone (mark ✅ if milestone complete)
   - Update "## Branches" section to note the merge
   - Rewrite `main.md`

8. **Ask about source branch cleanup**
   - "Keep the source branch directory for reference? (yes/no, default yes)"
   - If no: `rm -rf "$CLAUDE_PROJECT_DIR/.GCC/branches/SOURCE_BRANCH"`

9. **Confirm**:
   "✓ Merged `<source>` into `<target>`.

   Outcome: [adopted/rejected/partial]
   The branch's work has been synthesized into the main history."
