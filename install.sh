#!/usr/bin/env bash
# claude-tutor install (macOS Terminal, Windows Git Bash)
#   curl -fsSL https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.sh | bash
# Options: --yes  no questions, --update  update (keeps the level)
#          --project DIR  install into DIR/.claude only (not ~/.claude); no PATH line.
# All messages are English and this file is ASCII only: a Windows console may not show Korean.
set -u
REPO="${CLAUDE_TUTOR_REPO:-woogi-kang/claude-tutor}"
YES="${CLAUDE_TUTOR_YES:-0}"; UPDATE=0; PROJECT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --yes) YES=1;; --update) UPDATE=1;;
    --project) PROJECT="${2:-}"; [ -n "$PROJECT" ] || { echo "Install stopped: put a folder after --project."; exit 1; }; shift;;
  esac
  shift
done
if [ -n "$PROJECT" ]; then
  bad_path() { case "$1" in *[[:space:]\"\'\|\&\\]*) echo "Install stopped: the folder path must not contain spaces or quotes: $1"; exit 1;; esac; }
  bad_path "$PROJECT"
  mkdir -p "$PROJECT" 2>/dev/null
  PROJECT="$(cd "$PROJECT" 2>/dev/null && pwd)" || { echo "Install stopped: cannot open the folder."; exit 1; }
  bad_path "$PROJECT"
  [ "$PROJECT" = "$HOME" ] && { echo "Install stopped: pick a practice folder, not your home folder."; exit 1; }
  CLAUDE_HOME="$PROJECT/.claude"
else
  CLAUDE_HOME="${CLAUDE_HOME:-$HOME/.claude}"
fi
TUTOR_DIR="$CLAUDE_HOME/tutor"

say() { printf '%s\n' "$*"; }
die() { say "Install stopped: $*"; exit 1; }
sha() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }

# 1. Check the environment
# Without Claude Code, offer brew (macOS) or winget (Windows).
# A fresh install is not logged in yet, so remind at the end (claude auth status writes into ~/.claude, so we do not call it).
NEEDLOGIN=0
OSK="$(uname -s)"
find_claude() {
  command -v claude >/dev/null 2>&1 && return 0
  local la="${LOCALAPPDATA:-}" d
  [ -n "$la" ] && command -v cygpath >/dev/null 2>&1 && la="$(cygpath -u "$la")"
  for d in "$HOME/.local/bin" /opt/homebrew/bin /usr/local/bin ${la:+"$la/Microsoft/WinGet/Links"}; do
    if [ -x "$d/claude" ] || [ -x "$d/claude.exe" ]; then PATH="$d:$PATH"; export PATH; return 0; fi
  done
  return 1
}
if ! find_claude; then
  ICMD=""
  case "$OSK" in
    Darwin) command -v brew >/dev/null 2>&1 && ICMD="brew install --cask claude-code";;
    MINGW*|MSYS*|CYGWIN*) command -v winget >/dev/null 2>&1 && ICMD="winget install --id Anthropic.ClaudeCode -e --accept-source-agreements --accept-package-agreements";;
  esac
  if [ -n "$ICMD" ] && [ "$YES" != "1" ]; then
    say "Claude Code is not installed. It can be installed now with:"
    say "  $ICMD"
    printf 'Install it now? [Y/n] '
    read -r ans < /dev/tty 2>/dev/null || ans=n
    case "$ans" in ""|y|Y) $ICMD || die "Claude Code install failed. See the messages above.";; *) die "Install Claude Code first, then run this again.";; esac
    find_claude || die "Claude Code was installed but the claude command is not found yet. Open a new terminal and run the install command again."
    say "Claude Code installed."; NEEDLOGIN=1
  else
    case "$OSK" in
      Darwin) die "claude command not found. Install Claude Code first.
  With Homebrew: brew install --cask claude-code
  Without:       curl -fsSL https://claude.ai/install.sh | bash";;
      MINGW*|MSYS*|CYGWIN*) die "claude command not found. Install Claude Code first.
  winget install --id Anthropic.ClaudeCode -e
  Without winget, in PowerShell: irm https://claude.ai/install.ps1 | iex";;
      *) die "claude command not found. Install Claude Code first: curl -fsSL https://claude.ai/install.sh | bash";;
    esac
  fi
fi
for c in grep sed awk cp; do command -v "$c" >/dev/null 2>&1 || die "$c is missing. Run this in Git Bash or the macOS Terminal."; done

# 2. Find the kit files (local folder, then env var, then download the release)
SRC=""
SELF="${BASH_SOURCE[0]:-}"
if [ -n "${CLAUDE_TUTOR_SRC:-}" ]; then SRC="$CLAUDE_TUTOR_SRC"
elif [ -n "$SELF" ] && [ -f "$SELF" ] && [ -d "$(dirname "$SELF")/kit" ]; then SRC="$(cd "$(dirname "$SELF")" && pwd)"
else
  command -v curl >/dev/null 2>&1 || die "curl is missing. Download the archive from the releases page, unpack it, and run: bash install.sh"
  TMP="$(mktemp -d)"
  BASE="https://github.com/$REPO/releases/latest/download"
  say "Downloading the latest version..."
  curl -fsSL "$BASE/claude-tutor.tar.gz" -o "$TMP/claude-tutor.tar.gz" || die "Download failed. Check the internet connection."
  curl -fsSL "$BASE/SHA256SUMS" -o "$TMP/SHA256SUMS" || die "Could not download the checksum file."
  WANT="$(grep ' claude-tutor.tar.gz$' "$TMP/SHA256SUMS" | cut -d' ' -f1)"
  [ -n "$WANT" ] && [ "$(sha "$TMP/claude-tutor.tar.gz")" = "$WANT" ] || die "Checksum mismatch. Please try again."
  tar xzf "$TMP/claude-tutor.tar.gz" -C "$TMP" || die "Could not unpack the archive."
  SRC="$TMP/claude-tutor"
fi
[ -d "$SRC/kit" ] || die "kit folder not found: $SRC"
VERSION="$(cat "$SRC/VERSION" 2>/dev/null || echo dev)"

# 3. Show what will happen and ask
say "Installing claude-tutor $VERSION."
if [ -n "$PROJECT" ]; then
  say "  Target: $CLAUDE_HOME (active only when claude runs in this folder; ~/.claude and shell settings are not touched)"
else
  say "  Target: $CLAUDE_HOME (CLAUDE.md, settings.json, skills, output-styles, tutor)"
fi
say "  Your current files are backed up first to $TUTOR_DIR/backup"
if [ "$YES" != "1" ]; then
  printf 'Continue? [y/N] '
  read -r ans < /dev/tty 2>/dev/null || ans=n
  case "$ans" in y|Y) ;; *) say "Install cancelled."; exit 0;; esac
fi

mkdir -p "$CLAUDE_HOME" "$TUTOR_DIR/backup"

SKILLS="hint review explain quiz commit-help level error wrapup"
# 4. Backup: copy only files that are not ours. Files that did not exist go into ABSENT.
TS="$(date +%Y%m%d-%H%M%S)-$$"; BK="$TUTOR_DIR/backup/$TS"; mkdir -p "$BK"; : > "$BK/ABSENT"
MARK="<!-- claude-tutor -->"
backup_item() {  # $1 = path under CLAUDE_HOME, $2 = ours (1/0)
  local p="$1" ours="$2"
  if [ ! -e "$CLAUDE_HOME/$p" ]; then echo "$p" >> "$BK/ABSENT"; return; fi
  [ "$ours" = "1" ] && return
  mkdir -p "$BK/$(dirname "$p")"; cp -R "$CLAUDE_HOME/$p" "$BK/$p"
}
ours_settings=0
for f in "$SRC"/kit/levels/level-*.json "$TUTOR_DIR"/levels/level-*.json; do
  [ -f "$f" ] && cmp -s "$f" "$CLAUDE_HOME/settings.json" && ours_settings=1
done
backup_item settings.json "$ours_settings"
ours_md=0; grep -q "$MARK" "$CLAUDE_HOME/CLAUDE.md" 2>/dev/null && ours_md=1
backup_item CLAUDE.md "$ours_md"
backup_item output-styles/tutor.md 0
for s in $SKILLS; do backup_item "skills/$s" 0; done
# Folder install: add .claude/.gitignore (only if absent) so git add . does not commit kit files.
[ -n "$PROJECT" ] && backup_item .gitignore 0
[ -s "$BK/ABSENT" ] || rm -f "$BK/ABSENT"; : > "$BK/.keep"

# 5. Copy files
mkdir -p "$TUTOR_DIR/hooks" "$TUTOR_DIR/bin" "$TUTOR_DIR/levels" "$CLAUDE_HOME/skills" "$CLAUDE_HOME/output-styles"
cp "$SRC"/kit/hooks/*.sh "$TUTOR_DIR/hooks/"
cp "$SRC"/kit/bin/* "$TUTOR_DIR/bin/"
cp "$SRC"/kit/levels/*.json "$TUTOR_DIR/levels/"
cp "$SRC/kit/gates.txt" "$TUTOR_DIR/gates.txt" 2>/dev/null
cp "$SRC/kit/uninstall.sh" "$TUTOR_DIR/uninstall.sh"
cp "$SRC/install.sh" "$TUTOR_DIR/install.sh" 2>/dev/null
cp "$SRC/kit/CLAUDE.md" "$CLAUDE_HOME/CLAUDE.md"
cp "$SRC/kit/output-styles/tutor.md" "$CLAUDE_HOME/output-styles/tutor.md"
for s in $SKILLS; do rm -rf "$CLAUDE_HOME/skills/$s"; cp -R "$SRC/kit/skills/$s" "$CLAUDE_HOME/skills/$s"; done
[ -n "$PROJECT" ] && [ ! -e "$CLAUDE_HOME/.gitignore" ] && echo '*' > "$CLAUDE_HOME/.gitignore"
# Study notes folder (wrong answers, recaps, log). Update and reinstall never touch the files inside.
mkdir -p "$TUTOR_DIR/memory/recap"
[ -f "$TUTOR_DIR/memory/FORMAT" ] || echo 1 > "$TUTOR_DIR/memory/FORMAT"
[ -f "$TUTOR_DIR/memory/.gitignore" ] || echo '*' > "$TUTOR_DIR/memory/.gitignore"
# If notes were kept at uninstall and current notes are empty, offer to import them.
if [ -z "$PROJECT" ] && [ "$YES" != "1" ] && [ -z "$(ls -A "$TUTOR_DIR/memory/recap" 2>/dev/null)" ] && [ ! -e "$TUTOR_DIR/memory/wrong.md" ] && [ ! -e "$TUTOR_DIR/memory/log.tsv" ]; then
  OLDN="$(ls -1d "$HOME"/claude-tutor-notes-*/ 2>/dev/null | sort | tail -1)"
  if [ -n "$OLDN" ]; then
    printf 'Found earlier study notes: %s\nImport them? [Y/n] ' "$OLDN"
    read -r ans < /dev/tty 2>/dev/null || ans=n
    case "$ans" in n|N) ;; *) cp -R "$OLDN". "$TUTOR_DIR/memory/" && say "Study notes imported.";; esac
  fi
fi
[ -f "$SRC/learned.md" ] && cp "$SRC/learned.md" "$TUTOR_DIR/learned.md"
[ -f "$SRC/errors.md" ] && cp "$SRC/errors.md" "$TUTOR_DIR/errors.md"
echo "$VERSION" > "$TUTOR_DIR/VERSION"
# Folder install: point ~/.claude paths inside kit files to this folder.
# The Korean words for "global CLAUDE.md" and "this folder's CLAUDE.md" in UTF-8 (kept as bytes so this file stays ASCII).
KR_GLOBAL="$(printf '\354\240\204\354\227\255')"; KR_FOLDER="$(printf '\354\235\264 \355\217\264\353\215\224\354\235\230')"
if [ -n "$PROJECT" ]; then
  echo "$PROJECT" > "$TUTOR_DIR/project"
  for f in "$TUTOR_DIR"/hooks/*.sh "$TUTOR_DIR"/bin/* "$TUTOR_DIR/uninstall.sh" "$TUTOR_DIR"/levels/*.json "$CLAUDE_HOME/CLAUDE.md" $(for s in $SKILLS; do echo "$CLAUDE_HOME/skills/$s/SKILL.md"; done); do
    [ -f "$f" ] || continue
    sed -e "s|\$HOME/\.claude/tutor|$TUTOR_DIR|g" -e "s|~/\.claude/tutor|$TUTOR_DIR|g" \
        -e "s|\$HOME/\.claude|$CLAUDE_HOME|g" -e "s|$KR_GLOBAL CLAUDE\.md|$KR_FOLDER CLAUDE.md|g" "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  done
fi
chmod +x "$TUTOR_DIR"/hooks/*.sh "$TUTOR_DIR"/bin/* "$TUTOR_DIR/uninstall.sh" 2>/dev/null

# 6. Level: update and reinstall keep the current level.
LEVEL="$(cat "$TUTOR_DIR/level" 2>/dev/null || echo 1)"
case "$LEVEL" in 1|2|3) ;; *) LEVEL=1;; esac
cp "$TUTOR_DIR/levels/level-$LEVEL.json" "$CLAUDE_HOME/settings.json"
echo "$LEVEL" > "$TUTOR_DIR/level"

# 7. PATH line, wrapped in marker comments so uninstall removes it exactly. Not for folder installs.
add_path() {
  [ -n "$PROJECT" ] && return
  local rc="$1"
  grep -q '# claude-tutor begin' "$rc" 2>/dev/null && return
  [ -e "$rc" ] || echo "$rc" >> "$TUTOR_DIR/created_files"
  # Add a newline only if the file lacks one, so uninstall restores the exact original.
  [ -s "$rc" ] && [ -n "$(tail -c1 "$rc")" ] && printf '\n' >> "$rc"
  { printf '# claude-tutor begin\n'; printf 'export PATH="$HOME/.claude/tutor/bin:$PATH"\n'; printf '# claude-tutor end\n'; } >> "$rc"
}
add_path "$HOME/.bashrc"
case "${SHELL:-}" in *zsh*) add_path "$HOME/.zshrc";; esac
[ -f "$HOME/.zshrc" ] && add_path "$HOME/.zshrc"
if [ -z "$PROJECT" ] && [ ! -f "$HOME/.bash_profile" ] && [ ! -f "$HOME/.profile" ]; then
  printf '[ -f ~/.bashrc ] && . ~/.bashrc\n' > "$HOME/.bash_profile"
  echo "$HOME/.bash_profile" >> "$TUTOR_DIR/created_files"
fi

# 8. Check
say ""
if PATH="$TUTOR_DIR/bin:$PATH" bash "$TUTOR_DIR/bin/claude-tutor" check >/dev/null 2>&1; then say "Self-check passed."; else say "Self-check found a problem. Run: claude-tutor check"; fi
say ""
if [ -n "$PROJECT" ]; then
  say "Done. Run claude in $PROJECT and the first line shows: claude-tutor $VERSION - Level$LEVEL"
  say "Kit commands: bash $TUTOR_DIR/bin/claude-tutor status"
else
  say "Done. Open a new terminal and run claude. The first line shows: claude-tutor $VERSION - Level$LEVEL"
fi
if [ "$NEEDLOGIN" = 1 ]; then say "Claude Code is not logged in yet. Run claude and follow the login steps."; fi
