#!/usr/bin/env node
// GCC PostToolUse Hook
// Logs every tool call to the current branch's log.md.
// Node.js version avoids the MSYS2/bash long-path stdin-consumption bug on Windows.

const fs = require('fs');
const path = require('path');

const PROJECT_DIR = process.env.CLAUDE_PROJECT_DIR || process.cwd();
const GCC_DIR = path.join(PROJECT_DIR, '.GCC');

if (!fs.existsSync(GCC_DIR)) process.exit(0);

let branch = 'main';
try { branch = fs.readFileSync(path.join(GCC_DIR, 'current_branch'), 'utf8').trim(); } catch (e) {}

const branchDir = path.join(GCC_DIR, 'branches', branch);
const LOG_FILE = path.join(branchDir, 'log.md');

fs.mkdirSync(branchDir, { recursive: true });
if (!fs.existsSync(LOG_FILE)) {
  fs.writeFileSync(LOG_FILE, `# OTA Log — Branch: ${branch}\n\n`);
}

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

  const timestamp = new Date().toISOString().substring(11, 19);
  try { fs.appendFileSync(LOG_FILE, `[${timestamp}] ${status} **${toolName}** — \`${toolInput}\`\n`); } catch (e) {}
});
