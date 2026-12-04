#!/usr/bin/env node
// claude-tutor npm CLI. The real work is done by install.sh and the kit's own bash scripts,
// so the npm package and the curl/PowerShell one-liners install exactly the same files.
//   npx claude-tutor@latest init       install into this folder
//   npx claude-tutor@latest update     update the install this folder belongs to
//   npx claude-tutor level 2 CODE      change level (raising needs the class code)
//   npx claude-tutor doctor            check the install and the computer
//   npx claude-tutor uninstall         remove the kit from this folder
// Messages are English only: a Windows console may not show Korean.
"use strict";
const fs = require("fs");
const os = require("os");
const path = require("path");
const cp = require("child_process");
const readline = require("readline");

const PKG = path.resolve(__dirname, "..");
const VERSION = fs.readFileSync(path.join(PKG, "VERSION"), "utf8").trim();
const WIN = process.platform === "win32";

const say = (s = "") => process.stdout.write(s + "\n");
const fail = (s) => { say(s); process.exit(1); };

// Git Bash on Windows, bash elsewhere. Never the WSL bash in System32.
function findBash() {
  if (process.env.CLAUDE_TUTOR_BASH) return process.env.CLAUDE_TUTOR_BASH;
  if (!WIN) return "bash";
  const c = [];
  for (const base of [process.env.ProgramFiles, process.env["ProgramFiles(x86)"], process.env.LOCALAPPDATA && path.join(process.env.LOCALAPPDATA, "Programs")]) {
    if (base) c.push(path.join(base, "Git", "bin", "bash.exe"));
  }
  try {
    const git = cp.execFileSync("where", ["git"], { encoding: "utf8", stdio: ["ignore", "pipe", "ignore"] }).split(/\r?\n/)[0].trim();
    if (git) c.push(path.join(path.dirname(path.dirname(git)), "bin", "bash.exe"));
  } catch (e) { /* git not on PATH */ }
  // Already inside Git Bash: its own bash is fine.
  if (process.env.EXEPATH) c.push(path.join(process.env.EXEPATH, "bash.exe"));
  return c.find((p) => { try { return fs.statSync(p).isFile(); } catch (e) { return false; } }) || null;
}
function needBash() {
  const b = findBash();
  if (!b) fail("Git Bash not found. Install Git, then run this again in a new terminal:\n  winget install --id Git.Git -e");
  return b;
}
// Git Bash reads C:/Users/... fine; backslashes would be eaten as escapes.
const bashPath = (p) => (WIN ? p.replace(/\\/g, "/") : p);

function runBash(script, args, env) {
  const r = cp.spawnSync(needBash(), [bashPath(script), ...args], {
    stdio: "inherit",
    env: { ...process.env, ...env },
  });
  if (r.error) fail("Could not start bash: " + r.error.message);
  return r.status == null ? 1 : r.status;
}

function ask(q) {
  return new Promise((resolve) => {
    if (!process.stdin.isTTY) { say(q + "(no terminal to answer, use --yes)"); return resolve(""); }
    const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
    rl.question(q, (a) => { rl.close(); resolve(a.trim()); });
  });
}

// The class folder this command belongs to: the nearest folder (not home) with .claude/tutor/VERSION.
function findInstall(start) {
  const home = path.resolve(os.homedir());
  let d = path.resolve(start);
  for (;;) {
    if (d !== home && fs.existsSync(path.join(d, ".claude", "tutor", "VERSION"))) return d;
    const up = path.dirname(d);
    if (up === d) return null;
    d = up;
  }
}
function needInstall() {
  const root = findInstall(process.cwd());
  if (!root) fail("claude-tutor is not installed in this folder or above it.\n  Go into your class folder and run:  npx claude-tutor@latest init");
  return root;
}
const installedVersion = (root) => { try { return fs.readFileSync(path.join(root, ".claude", "tutor", "VERSION"), "utf8").trim(); } catch (e) { return "?"; } };

// Run the kit's own command in that folder (level, status, check, notes, focus, link).
function kit(root, args) {
  const home = path.join(root, ".claude");
  return runBash(path.join(home, "tutor", "bin", "claude-tutor"), args, {
    TUTOR_DIR: bashPath(path.join(home, "tutor")),
    CLAUDE_HOME: bashPath(home),
  });
}

async function install(target, yes, isUpdate, opts = {}) {
  const there = fs.existsSync(path.join(target, ".claude", "tutor", "VERSION"));
  // install.sh checks the folder (home, spaces, parent install), prints what it does and stops with a message.
  // Ask here because Git Bash started from node cannot read the answer on Windows. update never asks.
  if (!yes && !isUpdate) {
    if (there) say(`Update claude-tutor ${installedVersion(target)} -> ${VERSION} in: ${target}`);
    else say(`Install claude-tutor ${VERSION} into this folder: ${target}`);
    const a = await ask("Continue? [y/N] ");
    if (!/^[yY]$/.test(a)) { say("Install cancelled."); return 0; }
  }
  const args = ["--yes", "--project", bashPath(target)];
  if (isUpdate || there) args.push("--update");
  const short = hasCmd("claude-tutor");
  const st = runBash(path.join(PKG, "install.sh"), args, { CLAUDE_TUTOR_SRC: bashPath(PKG), CLAUDE_TUTOR_VIA: short ? "npm-short" : "npm" });
  if (st !== 0 || isUpdate || short) return st;
  // First install: offer the short command so updating is just  claude-tutor update.
  let want = opts.shortcut;
  if (!want && !yes) {
    say("");
    want = /^([yY]|)$/.test(await ask("Add the short command claude-tutor? Then updating is just: claude-tutor update  [Y/n] "));
  }
  if (want) addShortcut();
  return st;
}

// npm and npx are .cmd files on Windows; Node only starts those through a shell. Arguments here are fixed words.
function npmRun(tool, args, capture) {
  return cp.spawnSync(WIN ? tool + ".cmd" : tool, args, {
    shell: WIN,
    stdio: capture ? ["ignore", "pipe", "ignore"] : "inherit",
    encoding: "utf8",
    timeout: capture ? 20000 : 0,
  });
}
// a > b for x.y.z versions.
function newer(a, b) {
  const x = String(a).split(".").map(Number), y = String(b).split(".").map(Number);
  for (let i = 0; i < 3; i++) { if ((x[i] || 0) !== (y[i] || 0)) return (x[i] || 0) > (y[i] || 0); }
  return false;
}
function latestVersion() {
  if (process.env.CLAUDE_TUTOR_LATEST !== undefined) return process.env.CLAUDE_TUTOR_LATEST.trim() || null;
  const r = npmRun("npm", ["view", "claude-tutor", "version"], true);
  const v = r.status === 0 && r.stdout ? r.stdout.trim().split(/\s+/).pop() : "";
  return /^\d+\.\d+\.\d+$/.test(v) ? v : null;
}
// Installed with npm install -g (the short command), not run by npx from its cache.
function isGlobal() {
  if (/[\\/]_npx[\\/]/.test(PKG)) return false;
  const r = npmRun("npm", ["root", "-g"], true);
  const root = r.status === 0 && r.stdout ? r.stdout.trim() : "";
  return !!root && path.resolve(PKG).toLowerCase().startsWith(path.resolve(root).toLowerCase() + path.sep);
}
// update always uses the newest package: when this one is older, hand over to the newest one.
function selfUpdate(rest) {
  if (rest.includes("--no-self") || process.env.CLAUDE_TUTOR_NO_SELF === "1") return null;
  const latest = latestVersion();
  if (!latest || !newer(latest, VERSION)) return null;
  say(`claude-tutor ${latest} is out (this command is ${VERSION}).`);
  if (isGlobal()) {
    say("Updating the claude-tutor command first: npm install -g claude-tutor@latest");
    if (npmRun("npm", ["install", "-g", "claude-tutor@latest"]).status === 0) {
      const r = cp.spawnSync("claude-tutor", ["update", "--no-self"], { stdio: "inherit", shell: WIN });
      if (r.status !== null && !r.error) return r.status;
    }
    say("Could not update the claude-tutor command. Using npx instead.");
  }
  const r = npmRun("npx", ["-y", "claude-tutor@latest", "update", "--no-self"]);
  return r.status == null ? 1 : r.status;
}
// The short command: npm install -g puts claude-tutor on PATH (npm's own folder; shell settings are not touched).
function addShortcut() {
  say(`Adding the short command: npm install -g claude-tutor@${VERSION}`);
  const r = npmRun("npm", ["install", "-g", `claude-tutor@${VERSION}`]);
  if (r.status === 0) {
    say("Done. From now on, in your class folder:  claude-tutor update");
    return 0;
  }
  say("Could not add the short command. Updating still works with:  npx claude-tutor@latest update");
  if (!WIN) say("  If npm said EACCES (permission denied) on macOS, install Node.js with Homebrew (brew install node) and try again.");
  return 1;
}

function hasCmd(name) {
  const r = cp.spawnSync(WIN ? "where" : "sh", WIN ? [name] : ["-c", `command -v ${name}`], { stdio: "ignore" });
  return r.status === 0;
}

function doctor() {
  let ok = true;
  const line = (k, v) => say(k.padEnd(14) + v);
  line("npm package", VERSION);
  const major = Number(process.versions.node.split(".")[0]);
  line("node", process.version + (major >= 18 ? "" : "  (too old: install Node.js 18 or newer)"));
  if (major < 18) ok = false;
  const b = findBash();
  line("bash", b ? (b === "bash" ? "found" : b) : "NOT FOUND  (Windows: winget install --id Git.Git -e)");
  if (!b) ok = false;
  const c = hasCmd("claude");
  line("claude", c ? "found" : "NOT FOUND  (macOS: brew install --cask claude-code, Windows: winget install --id Anthropic.ClaudeCode -e)");
  if (!c) ok = false;
  line("command", hasCmd("claude-tutor") ? "claude-tutor (short command added)" : "not added  (optional: npx claude-tutor@latest shortcut)");
  const root = findInstall(process.cwd());
  if (!root) {
    line("install", "none in this folder or above it  (run: npx claude-tutor@latest init)");
    return ok ? 0 : 1;
  }
  const v = installedVersion(root);
  line("install", root);
  line("kit version", v + (v === VERSION ? "" : `  (this package is ${VERSION}; run: claude-tutor update)`));
  if (!b) return 1;
  say("");
  const s = kit(root, ["check"]);
  return ok && s === 0 ? 0 : 1;
}

function help() {
  say(`claude-tutor ${VERSION}
Usage: npx claude-tutor@latest <command>

  init [--yes]          install into this folder (run it in your class folder)
                        asks to add the short command claude-tutor (--shortcut adds it without asking)
  update                update to the newest version (level and notes are kept)
  shortcut              add the short command, so you can type  claude-tutor update
  level                 show the level
  level <n> [code]      change level (raising needs the code from class)
  status                version and level in one line
  doctor                check this computer and the install
  uninstall [--yes]     remove the kit and restore the files from before install
  notes | focus <min> | link   same as the kit's own commands

With the short command, type claude-tutor instead of npx claude-tutor@latest.
On Windows run these in Git Bash (or the VS Code terminal set to Git Bash).`);
}

async function main() {
  const [cmd = "help", ...rest] = process.argv.slice(2);
  const yes = rest.includes("--yes") || rest.includes("-y") || process.env.CLAUDE_TUTOR_YES === "1";
  switch (cmd) {
    case "init":
    case "install": {
      const i = rest.indexOf("--project");
      const target = path.resolve(i >= 0 && rest[i + 1] ? rest[i + 1] : process.cwd());
      return install(target, yes, false, { shortcut: rest.includes("--shortcut") });
    }
    case "update":
    case "upgrade": {
      const root = needInstall();
      const handed = selfUpdate(rest);
      if (handed !== null) return handed;
      return install(root, yes, true);
    }
    case "shortcut":
      return addShortcut();
    case "doctor":
    case "check":
      return doctor();
    case "uninstall": {
      const root = needInstall();
      if (!yes) {
        say(`Removing claude-tutor from: ${root}\n  Files from before install are restored. Study notes are kept in claude-tutor-notes-<date>/.`);
        const a = await ask("Continue? [y/N] ");
        if (!/^[yY]$/.test(a)) { say("Uninstall cancelled."); return 0; }
      }
      const home = path.join(root, ".claude");
      return runBash(path.join(home, "tutor", "uninstall.sh"), ["--yes"], { TUTOR_DIR: bashPath(path.join(home, "tutor")), CLAUDE_HOME: bashPath(home) });
    }
    case "level":
    case "status":
    case "notes":
    case "focus":
    case "link":
      return kit(needInstall(), [cmd, ...rest]);
    case "-v":
    case "--version":
    case "version":
      say(VERSION);
      return 0;
    default:
      help();
      return cmd === "help" || cmd === "-h" || cmd === "--help" ? 0 : 1;
  }
}

main().then((code) => process.exit(code || 0), (e) => fail("claude-tutor: " + (e && e.message ? e.message : e)));
