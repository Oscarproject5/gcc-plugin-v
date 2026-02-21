# Git-Context-Controller (GCC) Plugin

A Claude Code plugin implementing the **Git-Context-Controller** framework from the research paper *"GCC: Manage the Context of LLM-Based Agents Like Git"* (Wu, 2025).

GCC achieved **48% resolution on SWE-Bench-Lite** (SOTA) by giving Claude persistent, versioned memory across sessions — like Git, but for reasoning.

## What it does

Without GCC, Claude forgets everything when a session ends. You re-explain the project, re-establish context, re-describe decisions. With GCC, Claude's memory is:

- **Persistent** — survives session boundaries
- **Versioned** — milestones are committed with structured summaries
- **Branching** — alternative approaches are explored in isolation
- **Retrievable** — history is queryable at any granularity

## Installation

The plugin is already installed at `~/.claude/plugins/gcc/`.

To enable it globally in Claude Code, add to your settings:
```json
{
  "plugins": ["~/.claude/plugins/gcc"]
}
```

Or enable it per-project by adding to `.claude/settings.json`.

## Usage

### Step 1: Initialize a project

Run once per project:
```
/gcc-init [optional: project goal]
```
Creates `.GCC/` with `main.md` (roadmap), `branches/main/` (log + commits).

### Step 2: Work normally

The hooks automatically log everything to `.GCC/branches/main/log.md`:
- Every tool call (Bash, Read, Write, Edit, etc.) is logged as an Action
- Every user message is logged as a User entry

### Step 3: Commit milestones

When you complete something meaningful:
```
/gcc-commit "Implemented authentication module"
```
Creates a structured checkpoint in `commit.md` with context that survives sessions.

### Step 4: Branch for experiments

```
/gcc-branch rag-memory-experiment
```
Creates an isolated workspace. Your main branch is untouched.

### Step 5: Merge or discard

```
/gcc-merge rag-memory-experiment
```
Synthesizes the branch outcome (adopted/rejected/partial) back into main.

### Step 6: Retrieve context anytime

```
/gcc-context                    # Project overview
/gcc-context --branch main      # Full commit history
/gcc-context --log              # Last 50 lines of execution trace
/gcc-context --metadata         # Project metadata
/gcc-context --all              # Everything
```

## Directory Structure

```
.GCC/
├── main.md                    # Global project roadmap (shared across all branches)
├── current_branch             # Plain text: name of active branch
└── branches/
    └── <branch-name>/
        ├── commit.md          # Structured milestone log (high-level summaries)
        ├── log.md             # Fine-grained OTA execution trace
        └── metadata.yaml      # File structure, env config, dependencies
```

## How sessions work

**Session Start**: The `SessionStart` hook fires, reads `.GCC/`, and injects the project roadmap + recent commits into Claude's context. Claude immediately knows where it left off.

**During session**: Every tool call and user message is appended to `log.md` in real time.

**At milestones**: You run `/gcc-commit` to checkpoint. This creates a durable summary that future sessions can retrieve.

**Cross-session**: New session? GCC loads the last commits automatically. No re-teaching needed.

## Commands

| Command | Purpose |
|---------|---------|
| `/gcc-init [goal]` | Initialize GCC for this project |
| `/gcc-commit <summary>` | Checkpoint a milestone |
| `/gcc-branch <name>` | Create/switch to an isolated branch |
| `/gcc-merge <branch>` | Synthesize branch results back |
| `/gcc-context [options]` | Retrieve history at any granularity |

## Based on

Wu, J. (2025). *Git-Context-Controller: Manage the Context of LLM-Based Agents Like Git*. arXiv:2508.00031. University of Oxford.

Code: https://github.com/theworldofagents/GCC
