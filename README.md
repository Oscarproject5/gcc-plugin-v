# GCC Plugin — Git Context Controller for Claude Code

A Claude Code plugin that gives Claude **persistent, versioned memory** across sessions — like Git, but for reasoning.

Based on the research paper *"GCC: Manage the Context of LLM-Based Agents Like Git"* (Wu, 2025, University of Oxford), which achieved **48% resolution on SWE-Bench-Lite** (SOTA at time of publication).

## The Problem

Without GCC, Claude forgets everything when a session ends. You re-explain the project, re-establish context, re-describe decisions every time.

## The Solution

GCC makes Claude's memory:

- **Persistent** — survives session boundaries
- **Versioned** — milestones are committed with structured summaries
- **Branching** — alternative approaches are explored in isolation
- **Retrievable** — history is queryable at any granularity

## Installation

### Option 1: Install from this repo via `extraKnownMarketplaces`

Add to your `~/.claude/settings.json`:

```json
{
  "enabledPlugins": {
    "git-context-controller@gcc-plugin": true
  },
  "extraKnownMarketplaces": {
    "gcc-plugin": {
      "source": {
        "source": "github",
        "repo": "Oscarproject5/gcc-plugin-v"
      }
    }
  }
}
```

Then restart Claude Code. The plugin will be installed automatically.

### Option 2: Clone locally

```bash
git clone https://github.com/Oscarproject5/gcc-plugin-v.git ~/.claude/plugins/gcc-marketplace
```

Then add to `~/.claude/settings.json`:

```json
{
  "enabledPlugins": {
    "git-context-controller@gcc-local": true
  },
  "extraKnownMarketplaces": {
    "gcc-local": {
      "source": {
        "source": "directory",
        "path": "~/.claude/plugins/gcc-marketplace"
      }
    }
  }
}
```

## Commands

| Command | Purpose |
|---------|---------|
| `/gcc-init [goal]` | Initialize GCC for a project |
| `/gcc-commit <summary>` | Checkpoint a milestone |
| `/gcc-branch <name>` | Create/switch to an isolated branch |
| `/gcc-merge <branch>` | Synthesize branch results back into main |
| `/gcc-context [options]` | Retrieve history at any granularity |

## How It Works

```
.GCC/
├── main.md                    # Global project roadmap
├── current_branch             # Active branch name
└── branches/
    └── <branch-name>/
        ├── commit.md          # Structured milestone log
        ├── log.md             # Fine-grained execution trace
        └── metadata.yaml      # File structure, env config, dependencies
```

**Session Start** — GCC automatically loads your project roadmap and recent commits into Claude's context. Claude immediately knows where it left off.

**During Session** — Every tool call and user message is logged to `log.md` in real time via hooks.

**At Milestones** — Run `/gcc-commit` to create a durable checkpoint that future sessions can retrieve.

**Cross-Session** — New session starts with full context. No re-teaching needed.

## Hooks

The plugin includes automatic hooks for:

- `SessionStart` — Loads GCC context at session start
- `PostToolUse` — Logs all tool actions to the execution trace
- `UserPromptSubmit` — Logs user messages
- `Stop` — Auto-commits before session ends
- `PreCompact` — Preserves context through compaction

## Based On

Wu, J. (2025). *Git-Context-Controller: Manage the Context of LLM-Based Agents Like Git*. arXiv:2508.00031. University of Oxford.

Original research code: https://github.com/theworldofagents/GCC
