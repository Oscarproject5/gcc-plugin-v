#!/usr/bin/env node
// GCC UserPromptSubmit Hook
// Logs each user message as a section break in the OTA trace.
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

// Ensure branch directory and log.md exist
fs.mkdirSync(branchDir, { recursive: true });
if (!fs.existsSync(LOG_FILE)) {
  fs.writeFileSync(LOG_FILE, `# OTA Log — Branch: ${branch}\n\n`);
}

// Read stdin
let input = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', chunk => { input += chunk; });
process.stdin.on('end', () => {
  let prompt = '';

  try {
    const data = JSON.parse(input);
    prompt = String(data.user_prompt || '').slice(0, 800);
  } catch (e) {}

  if (!prompt) process.exit(0);

  const now = new Date();
  const timestamp = now.toISOString().substring(11, 19); // HH:MM:SS UTC
  const entry = `\n---\n### User [${timestamp}]\n${prompt}\n\n`;

  try { fs.appendFileSync(LOG_FILE, entry); } catch (e) {}
});
