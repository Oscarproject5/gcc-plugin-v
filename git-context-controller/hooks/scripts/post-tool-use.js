#!/usr/bin/env node
// GCC PostToolUse Hook
// Logs every tool call (Action step) to the current branch's log.md.
// Node.js version avoids the MSYS2/bash long-path stdin-consumption bug on Windows.

const fs = require('fs');
const path = require('path');

const PROJECT_DIR = process.env.CLAUDE_PROJECT_DIR || process.cwd();
const GCC_DIR = path.join(PROJECT_DIR, '.GCC');

// Skip if GCC not initialized
if (!fs.existsSync(GCC_DIR)) process.exit(0);

// Read current branch
let branch = 'main';
try { branch = fs.readFileSync(path.join(GCC_DIR, 'current_branch'), 'utf8').trim(); } catch (e) {}

const branchDir = path.join(GCC_DIR, 'branches', branch);
const LOG_FILE = path.join(branchDir, 'log.md');

// Ensure branch directory exists
fs.mkdirSync(branchDir, { recursive: true });

// Initialize log.md if needed
if (!fs.existsSync(LOG_FILE)) {
  fs.writeFileSync(LOG_FILE, `# OTA Log — Branch: ${branch}\n\n`);
}

// Read stdin
let input = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', chunk => { input += chunk; });
process.stdin.on('end', () => {
  let toolName = 'unknown';
  let toolInput = '{}';
  let status = '○';

  try {
    const data = JSON.parse(input);
    toolName = String(data.tool_name || 'unknown').replace(/[\n\r]/g, '');
    toolInput = JSON.stringify(data.tool_input || {}).slice(0, 400);
    if (data.tool_response != null) status = '✓';
  } catch (e) {}

  const now = new Date();
  const timestamp = now.toISOString().substring(11, 19); // HH:MM:SS UTC
  const entry = `[${timestamp}] ${status} **${toolName}** — \`${toolInput}\`\n`;

  try { fs.appendFileSync(LOG_FILE, entry); } catch (e) {}
});
