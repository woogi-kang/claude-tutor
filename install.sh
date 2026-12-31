#!/usr/bin/env bash
# claude-tutor install (macOS Terminal, Windows Git Bash)
# Go into the class folder first; the kit goes into THAT folder's .claude only:
#   cd ~/practice
#   curl -fsSL https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.sh | bash
# Running the same line again in the same folder updates the kit (level and study notes are kept).
# Options: --yes  no questions, --update  update (keeps the level)
#          --project DIR  install into DIR instead of the current folder
#          --global  old global install into ~/.claude with a PATH line (hidden; tests only)
# All messages are English and this file is ASCII only: a Windows console may not show Korean.
set -u
REPO="${CLAUDE_TUTOR_REPO:-woogi-kang/claude-tutor}"
YES="${CLAUDE_TUTOR_YES:-0}"; UPDATE=0; PROJECT=""; GLOBAL=0
while [ $# -gt 0 ]; do
  case "$1" in
    --yes) YES=1;; --update) UPDATE=1;; --global) GLOBAL=1;;
    --project) PROJECT="${2:-}"; [ -n "$PROJECT" ] || { echo "Install stopped: put a folder after --project."; exit 1; }; shift;;
  esac
  shift
done
# Default: the folder this was run from.
[ "$GLOBAL" = 1 ] || PROJECT="${PROJECT:-$PWD}"
if [ -n "$PROJECT" ]; then
  # Resolve to a full path without creating anything yet (a refused folder must not be left behind).
  if [ -d "$PROJECT" ]; then PROJECT="$(cd "$PROJECT" && pwd)"
  elif [ -d "$(dirname "$PROJECT")" ]; then PROJECT="$(cd "$(dirname "$PROJECT")" && pwd)/$(basename "$PROJECT")"
  else echo "Install stopped: cannot open the folder: $PROJECT"; exit 1; fi
  HOMEP="$(cd "$HOME" 2>/dev/null && pwd)"
  if [ "$PROJECT" = "$HOMEP" ] || [ "$PROJECT" = "/" ]; then
    echo "Install stopped: you are in your home folder. Go into your class folder first, then run the same line again:"
    echo "  mkdir -p ~/practice && cd ~/practice"
    exit 1
  fi
  case "$PROJECT/" in "$HOMEP/.claude/"*) echo "Install stopped: run this in your class folder, not inside ~/.claude."; exit 1;; esac
  # Already installed in a parent folder? Then update there instead of making a second copy.
  up="$(dirname "$PROJECT")"
  while [ "$up" != "/" ] && [ -n "$up" ] && [ "$up" != "." ]; do
    if [ "$up" != "$HOMEP" ] && [ -f "$up/.claude/tutor/VERSION" ]; then
      echo "Install stopped: claude-tutor is already installed in $up"
      echo "  To update it, go there and run the same line again:  cd \"$up\""
      exit 1
    fi
    up="$(dirname "$up")"
  done
  # Kit files point to the folder as ~/sub/folder when it is inside home, so a space in the
  # home path itself (C:\Users\Kim Minsu) is fine. The part after home must have no spaces.
  case "$PROJECT/" in
    "$HOMEP/"*) REL="${PROJECT#"$HOMEP"/}"; TILDE_REF="~/$REL/.claude"; HOME_REF="\$HOME/$REL/.claude";;
    *) REL="$PROJECT"; TILDE_REF="$PROJECT/.claude"; HOME_REF="$PROJECT/.claude";;
  esac
  case "$REL" in *[[:space:]\"\'\|\&\\]*) echo "Install stopped: the folder name must not contain spaces or quotes: $PROJECT"
    echo "  Make a folder without spaces (for example ~/practice), go into it, and run the same line again."; exit 1;; esac
  mkdir -p "$PROJECT" 2>/dev/null || { echo "Install stopped: cannot make the folder: $PROJECT"; exit 1; }
  # The class folder can be anywhere (Desktop, Documents, a synced folder). It only has to be writable.
  ( printf 'ok' > "$PROJECT/.claude-tutor-write-test" ) 2>/dev/null && rm -f "$PROJECT/.claude-tutor-write-test" || {
    echo "Install stopped: cannot write in this folder: $PROJECT"
    echo "  Check that the folder is yours and not read-only, or make a new folder (for example ~/practice) and run the same line there."; exit 1; }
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
  # A temp folder we can really write to: TMPDIR, /tmp, home, then the class folder.
  # curl error 23 means the file could not be saved (no permission or no disk space), not a network problem.
  TMP=""
  for base in "${TMPDIR:-}" /tmp "$HOME" "${PROJECT:-$PWD}"; do
    [ -n "$base" ] && [ -d "$base" ] && [ -w "$base" ] || continue
    d="$(mktemp -d "$base/claude-tutor.XXXXXX" 2>/dev/null)" || continue
    if ( printf 'ok' > "$d/.write-test" ) 2>/dev/null && [ -s "$d/.write-test" ]; then rm -f "$d/.write-test"; TMP="$d"; break; fi
    rm -rf "$d" 2>/dev/null
  done
  [ -n "$TMP" ] || die "Cannot write a temporary file (tried TMPDIR, /tmp, home). Check free disk space with: df -h ~"
  trap 'rm -rf "$TMP"' EXIT
  BASE="https://github.com/$REPO/releases/latest/download"
  # Download with retries. Many students at once can hit slow or dropped connections.
  fetch() {  # $1 = file name
    local i rc=0
    for i in 1 2 3 4; do
      curl -fsSL --connect-timeout 20 --retry 2 --retry-delay 2 "$BASE/$1" -o "$TMP/$1" && return 0
      rc=$?
      if [ "$rc" = 23 ]; then die "Could not save the download to $TMP (no permission or no disk space). Check free space with: df -h ~"; fi
      [ "$i" -lt 4 ] && { say "  Download of $1 failed (curl error $rc). Trying again ($((i+1))/4)..."; sleep $((i * 3)); }
    done
    die "Download failed (curl error $rc). Check the internet connection and run the same line again."
  }
  say "Downloading the latest version..."
  fetch claude-tutor.tar.gz
  fetch SHA256SUMS
  WANT="$(grep ' claude-tutor.tar.gz$' "$TMP/SHA256SUMS" | cut -d' ' -f1)"
  [ -n "$WANT" ] && [ "$(sha "$TMP/claude-tutor.tar.gz")" = "$WANT" ] || die "Checksum mismatch. Please try again."
  tar xzf "$TMP/claude-tutor.tar.gz" -C "$TMP" || die "Could not unpack the archive."
  SRC="$TMP/claude-tutor"
fi
[ -d "$SRC/kit" ] || die "kit folder not found: $SRC"
VERSION="$(cat "$SRC/VERSION" 2>/dev/null || echo dev)"

# 3. Show what will happen and ask
OLDV="$(cat "$TUTOR_DIR/VERSION" 2>/dev/null)"
if [ -n "$OLDV" ]; then say "Updating claude-tutor $OLDV -> $VERSION. Your level and study notes are kept."
else say "Installing claude-tutor $VERSION."; fi
if [ -n "$PROJECT" ]; then
  say "  Folder: $PROJECT"
  say "  The tutor is on only when you run claude in this folder. ~/.claude is not touched; the short command claude-tutor goes in ~/.local/bin."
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

SKILLS="hint review explain why quiz commit-help level error wrapup"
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
cp "$SRC/kit/command.sh" "$TUTOR_DIR/command.sh" 2>/dev/null
cp "$SRC/kit/viz/player.html" "$TUTOR_DIR/viz-player.html"
cp "$SRC/install.sh" "$TUTOR_DIR/install.sh" 2>/dev/null
# The learned scope goes inside CLAUDE.md. As an @import it counts as an outside file in subfolders and needs an approval.
{ cat "$SRC/kit/CLAUDE.md"; [ -f "$SRC/learned.md" ] && { printf '\n'; cat "$SRC/learned.md"; }; } > "$CLAUDE_HOME/CLAUDE.md"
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
  # Kit files only; the student's own skills are not touched. Loop per skill so a space in HOME is fine.
  pointfix() {
    [ -f "$1" ] || return 0
    sed -e "s|\$HOME/\.claude|$HOME_REF|g" -e "s|~/\.claude|$TILDE_REF|g" -e "s|$KR_GLOBAL CLAUDE\.md|$KR_FOLDER CLAUDE.md|g" "$1" > "$1.tmp" && mv "$1.tmp" "$1"
  }
  for s in $SKILLS; do pointfix "$CLAUDE_HOME/skills/$s/SKILL.md"; done
  for f in "$TUTOR_DIR"/hooks/*.sh "$TUTOR_DIR"/bin/* "$TUTOR_DIR/uninstall.sh" "$TUTOR_DIR"/levels/*.json "$CLAUDE_HOME/CLAUDE.md"; do
    pointfix "$f"
  done
fi
chmod +x "$TUTOR_DIR"/hooks/*.sh "$TUTOR_DIR"/bin/* "$TUTOR_DIR/uninstall.sh" 2>/dev/null

# 6. Level: update and reinstall keep the current level.
LEVEL="$(cat "$TUTOR_DIR/level" 2>/dev/null || echo 1)"
case "$LEVEL" in 1|2|3) ;; *) LEVEL=1;; esac
cp "$TUTOR_DIR/levels/level-$LEVEL.json" "$CLAUDE_HOME/settings.json"
echo "$LEVEL" > "$TUTOR_DIR/level"
# Check the level signature: a level above 1 that was not set by /level with the class code goes back to Level1.
bash "$TUTOR_DIR/bin/claude-tutor" verify >/dev/null 2>&1 || true
# Folder install: claude only reads settings.json from the folder it starts in, so copy it into subfolders too.
# Subfolders that are their own Git repository also get the skills (claude stops looking for them at the repository root).
if [ -n "$PROJECT" ]; then
  NSUB="$(bash "$TUTOR_DIR/bin/claude-tutor" link --quiet --fresh 2>/dev/null)"
  [ "${NSUB:-0}" -gt 0 ] 2>/dev/null && say "  Also set up $NSUB subfolder(s) so claude works there too. New subfolders: go into the folder and run  claude-tutor link"
fi

# 7. Folder install: the short command claude-tutor in ~/.local/bin (shared by all class folders).
#    Adds ~/.local/bin to PATH only when it is not there yet; the last uninstall takes it all back.
CMDNOTE=""
if [ -n "$PROJECT" ] && [ -f "$SRC/kit/command.sh" ] && [ "${CLAUDE_TUTOR_NO_COMMAND:-0}" != 1 ]; then
  CMDNOTE="$(bash "$SRC/kit/command.sh" add "$PROJECT" "$SRC")"
  case "$CMDNOTE" in *"not added"*) say "$CMDNOTE"; CMDNOTE="";; *NEWTERM*) CMDNOTE=new;; *) CMDNOTE=ok;; esac
fi

# 7b. PATH line, wrapped in marker comments so uninstall removes it exactly. Not for folder installs.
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
  say "Done. Start claude in this folder:"
  say "  cd \"$PROJECT\" && claude"
  say "When claude asks whether to trust this folder, choose Yes. The first line then shows: claude-tutor $VERSION - Level$LEVEL"
  if [ -n "$CMDNOTE" ]; then say "To update later, come back to this folder and run:  claude-tutor update"
    [ "$CMDNOTE" = new ] && say "  (Open a new terminal first so it finds the claude-tutor command.)"
  elif [ "${CLAUDE_TUTOR_VIA:-}" = npm ]; then say "To update later, come back to this folder and run:  npx claude-tutor@latest update"
  else say "To update later, come back to this folder and run the same install line again."; fi
else
  say "Done. Open a new terminal and run claude. The first line shows: claude-tutor $VERSION - Level$LEVEL"
fi
if [ "$NEEDLOGIN" = 1 ]; then say "Claude Code is not logged in yet. Run claude and follow the login steps."; fi
