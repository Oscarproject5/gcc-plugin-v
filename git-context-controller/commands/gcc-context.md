---
description: Retrieve GCC context at varying granularity. Options: --branch <name> (branch history), --log (execution trace), --metadata [segment] (project metadata), --all (everything). No options = project overview.
argument-hint: "[--branch <name>] [--commit <n>] [--log] [--log --all] [--metadata <segment>] [--all]"
allowed-tools: [Read, Bash]
---

Retrieve versioned context from the GCC memory store.

## Parse Arguments

Read the argument string and determine which mode to use:

---

### Mode: No arguments — Project Overview (default)

1. Read `.GCC/main.md` → show in full
2. Read `.GCC/current_branch`
3. List all directories under `.GCC/branches/`
4. Read current branch's `commit.md` → show last 3 commit entries (split on `---` separator)

Output format:
```
=== GCC Status ===
Active Branch: [branch]

━━━ Project Roadmap ━━━
[main.md contents]

━━━ Branches ━━━
[list of branch names]

━━━ Recent Commits ([branch]) ━━━
[last 3 commit entries]
=== End GCC Status ===
```

---

### Mode: `--branch [name]`

- If name given: show that branch's full `commit.md`
- If no name: use current branch

Output:
```
=== Branch: [name] ===
[full commit.md contents]
=== End Branch ===
```

---

### Mode: `--commit <n>`

Show the Nth most recent commit entry (1 = most recent).

1. Read current branch's `commit.md`
2. Split on `---` to get individual commit blocks
3. Return the Nth block from the end

Output:
```
=== Commit #[n] ([branch]) ===
[commit block contents]
=== End Commit ===
```

---

### Mode: `--log`

Show the last 50 lines of the current branch's `log.md`.

Output:
```
=== Execution Log ([branch]) — last 50 lines ===
[log content]
=== End Log (use --log --all for full trace) ===
```

---

### Mode: `--log --all`

Show full `log.md`. If file exceeds 500 lines, warn:
"⚠ Full log is [N] lines. Showing all — this may be large."

---

### Mode: `--metadata [segment]`

1. Read current branch's `metadata.yaml`
2. If a segment name is provided (e.g., "file_structure", "dependencies", "env_config"):
   - Extract and show only that key's value
3. If no segment: show the full file

Output:
```
=== Metadata ([segment or "all"]) ===
[yaml content]
=== End Metadata ===
```

---

### Mode: `--all`

Show everything in sequence:
1. `main.md`
2. All branches' `commit.md` files (with branch name headers)
3. Current branch's full `log.md`

Warn if total content is very large (>200 lines).

---

## Error Handling

- If `.GCC/` not found: "GCC not initialized. Run /gcc-init to get started."
- If branch not found: "Branch '[name]' not found. Available: [list]"
- If log.md is empty: "No execution trace yet. Start working and the log will populate automatically."
