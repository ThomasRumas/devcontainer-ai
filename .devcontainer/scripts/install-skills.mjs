#!/usr/bin/env node
// =============================================================================
// DevContainer — Agent Skills Installer
// =============================================================================
// Runs at every container start (postStartCommand).
// Reads skills from .devcontainer/skills.txt — one full command per line.
//
// skills.txt format:
//   # Lines starting with # are comments and are skipped.
//   npx skills add https://github.com/microsoft/playwright-cli --skill playwright-cli
//   npx skills add https://github.com/vercel-labs/skills --skill find-skills
//
// Skills are always installed to .agents/skills/ (universal agent).
// If Claude Code is detected, also installed to .claude/skills/.
// If OpenCode is detected, also installed to .config/opencode/skills/.
// All installs are non-interactive (-y) using file copies (--copy).
// =============================================================================

import { readFileSync, existsSync } from "fs";
import { execSync, spawnSync } from "child_process";
import { fileURLToPath } from "url";
import { dirname, resolve } from "path";

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------
const BOLD = "\x1b[1m";
const GREEN = "\x1b[1;32m";
const CYAN = "\x1b[1;36m";
const RED = "\x1b[1;31m";
const RESET = "\x1b[0m";

const log = (msg) => console.log(`${GREEN}[skills]${RESET} ${BOLD}${msg}${RESET}`);
const info = (msg) => console.log(`${CYAN}[skills]${RESET} ${msg}`);
const err = (msg) => console.error(`${RED}[skills]${RESET} ✗ ${msg}`);

// ---------------------------------------------------------------------------
// Locate skills.txt relative to this script
// ---------------------------------------------------------------------------
const __dirname = dirname(fileURLToPath(import.meta.url));
const skillsFile = resolve(__dirname, "../skills.txt");

if (!existsSync(skillsFile)) {
  info(`No skills.txt found at ${skillsFile} — skipping skill installation.`);
  info("Create .devcontainer/skills.txt with one 'npx skills add ...' command per line.");
  process.exit(0);
}

// ---------------------------------------------------------------------------
// Build agent flag list
// ---------------------------------------------------------------------------
const agentFlags = ["-a", "universal"];

const isAvailable = (cmd) => {
  try {
    execSync(`command -v ${cmd}`, { stdio: "ignore", shell: true });
    return true;
  } catch {
    return false;
  }
};

if (isAvailable("claude")) {
  let version = "version unknown";
  try {
    version = execSync("claude --version 2>/dev/null", { encoding: "utf8", shell: true }).trim();
  } catch {}
  info(`Claude Code detected (${version}) — adding claude-code agent`);
  agentFlags.push("-a", "claude-code");
}

if (isAvailable("opencode")) {
  info("OpenCode detected — adding opencode agent");
  agentFlags.push("-a", "opencode");
}

info(`Target agents: ${agentFlags.join(" ")}`);

// ---------------------------------------------------------------------------
// Parse skills.txt
// ---------------------------------------------------------------------------
const lines = readFileSync(skillsFile, "utf8").split("\n");
const entries = lines
  .map((l) => l.trim())
  .filter((l) => l.length > 0 && !l.startsWith("#"));

if (entries.length === 0) {
  info("skills.txt has no entries — nothing to install.");
  process.exit(0);
}

// ---------------------------------------------------------------------------
// Install each skill sequentially (await each npx call before the next)
// ---------------------------------------------------------------------------
let installed = 0;
let failed = 0;

for (const entry of entries) {
  log(`Installing skill: ${CYAN}${entry}${RESET}`);

  // Split the entry into tokens so spawnSync handles quoting correctly,
  // then append agent flags, --copy and -y.
  const tokens = entry.match(/(?:[^\s"']+|"[^"]*"|'[^']*')+/g) ?? [];
  const [bin, ...args] = tokens;
  const allArgs = [...args, ...agentFlags, "--copy", "-y"];

  const result = spawnSync(bin, allArgs, {
    stdio: "inherit",   // stream output directly — no buffering
    shell: false,       // no shell; no race with shell startup
    env: { ...process.env, FORCE_COLOR: "1" },
  });

  if (result.status === 0) {
    info("✓ Installed");
    installed++;
  } else {
    err(`Failed to install: ${entry} (exit ${result.status ?? "signal"})`);
    failed++;
  }
}

// ---------------------------------------------------------------------------
// Summary
// ---------------------------------------------------------------------------
console.log();
log("=========================================");
if (failed === 0) {
  log(` Skills ready — ${installed} installed ✓`);
} else {
  log(` Skills done — ${installed} ok, ${failed} failed`);
}
log("=========================================");

try {
  execSync("npx --yes skills list", { stdio: "inherit", shell: true });
} catch {}

console.log();
