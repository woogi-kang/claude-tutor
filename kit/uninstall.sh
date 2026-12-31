#!/usr/bin/env bash
# claude-tutor uninstall: restore the files from before install, remove kit files and the PATH line.
# All messages are English and this file is ASCII only: a Windows console may not show Korean.
TUTOR_DIR="${TUTOR_DIR:-$HOME/.claude/tutor}"
CLAUDE_HOME="${CLAUDE_HOME:-$HOME/.claude}"
KEEP=0; YES=0
for a in "$@"; do case "$a" in --keep-backup) KEEP=1;; --yes) YES=1;; esac; done

if [ "$YES" -ne 1 ]; then
  printf 'Restore your original settings and remove claude-tutor? [y/N] '
  read -r ans < /dev/tty 2>/dev/null || ans=n
  case "$ans" in y|Y) ;; *) echo "Cancelled."; exit 0;; esac
fi

# Remove the kit skills copied into subfolders that are their own Git repository (listed in tutor/linked-skills).
# Only folders whose .gitignore starts with our mark are ours; a team's own skill of the same name stays.
if [ -f "$TUTOR_DIR/linked-skills" ]; then
  while IFS= read -r d; do
    [ -d "$d" ] || continue
    for s in hint review explain why quiz commit-help level error wrapup; do
      case "$(head -1 "$d/$s/.gitignore" 2>/dev/null)" in '# claude-tutor'*) rm -rf "${d:?}/$s";; esac
    done
    rmdir "$d" 2>/dev/null
  done < "$TUTOR_DIR/linked-skills"
  rm -f "$TUTOR_DIR/linked-skills"
fi

# Remove the settings.json copies placed in subfolders (they are listed in tutor/linked).
if [ -f "$TUTOR_DIR/linked" ]; then
  while IFS= read -r f; do
    [ -f "$f" ] || continue
    d="$(dirname "$f")"; rm -f "$f"
    [ -f "$d/.gitignore" ] && case "$(cat "$d/.gitignore")" in '*'|'# claude-tutor'*) rm -f "$d/.gitignore";; esac
    rmdir "$d" 2>/dev/null
  done < "$TUTOR_DIR/linked"
  rm -f "$TUTOR_DIR/linked"
fi

BK="$TUTOR_DIR/backup"
# Copy newest to oldest so the oldest backup (the original before install) wins.
if [ -d "$BK" ]; then
  # Read line by line so paths with spaces (Windows user "Kim Minsu") work.
  ls -1d "$BK"/*/ 2>/dev/null | sort -r | while IFS= read -r d; do
    [ -d "$d" ] && cp -R "$d". "$CLAUDE_HOME/" 2>/dev/null
  done
  oldest="$(ls -1d "$BK"/*/ 2>/dev/null | sort | head -1)"
  if [ -n "$oldest" ] && [ -f "$oldest/ABSENT" ]; then
    while IFS= read -r p; do [ -n "$p" ] && rm -rf "${CLAUDE_HOME:?}/$p"; done < "$oldest/ABSENT"
  fi
  rm -f "$CLAUDE_HOME"/backup-marker 2>/dev/null
fi
# Skills added by a later update are not in the first backup's ABSENT list.
# Remove a kit skill unless some backup holds the student's own copy of it.
for s in hint review explain why quiz commit-help level error wrapup; do
  own=0
  for d in "$BK"/*/; do [ -e "$d/skills/$s" ] && own=1; done
  [ "$own" -eq 0 ] && rm -rf "${CLAUDE_HOME:?}/skills/$s"
done
rm -f "$CLAUDE_HOME/ABSENT" "$CLAUDE_HOME/.keep"

# Remove the PATH line (folder installs never added one)
[ -f "$TUTOR_DIR/project" ] || for rc in "$HOME/.zshrc" "$HOME/.bashrc"; do
  [ -f "$rc" ] || continue
  awk '/# claude-tutor begin/{skip=1} !skip{print} /# claude-tutor end/{skip=0}' "$rc" > "$rc.tmp" && mv "$rc.tmp" "$rc"
done

# Remove shell files the install created if they only hold the kit line.
if [ -f "$TUTOR_DIR/created_files" ]; then
  while IFS= read -r f; do
    [ -f "$f" ] || continue
    if [ ! -s "$f" ] || [ "$(cat "$f")" = '[ -f ~/.bashrc ] && . ~/.bashrc' ]; then rm -f "$f"; fi
  done < "$TUTOR_DIR/created_files"
fi

PROJ="$(cat "$TUTOR_DIR/project" 2>/dev/null)"
CMDSH="$(cat "$TUTOR_DIR/command.sh" 2>/dev/null)"
# Ask whether to keep study notes (wrong answers, recaps, log). --yes keeps them.
MEM="$TUTOR_DIR/memory"
# log.tsv alone is not kept. Ask only when wrong.md or recaps exist; when kept, log.tsv goes along.
if [ -s "$MEM/wrong.md" ] || [ -n "$(ls -A "$MEM/recap" 2>/dev/null)" ]; then
  keep=1
  if [ "$YES" -ne 1 ]; then
    printf 'Keep your study notes (wrong answers, recaps)? [Y/n] '
    read -r ans < /dev/tty 2>/dev/null || ans=y
    case "$ans" in n|N) keep=0;; esac
  fi
  if [ "$keep" -eq 1 ]; then
    if [ -n "$PROJ" ]; then dest="$PROJ/claude-tutor-notes-$(date +%Y%m%d)"; else dest="$HOME/claude-tutor-notes-$(date +%Y%m%d)"; fi
    [ -e "$dest" ] && dest="$dest-$(date +%H%M%S)"
    mkdir -p "$dest" && cp -R "$MEM/." "$dest/" && rm -f "$dest/.gitignore" && echo "Study notes kept in: $dest"
  fi
fi
if [ "$KEEP" -eq 1 ]; then
  find "$TUTOR_DIR" -mindepth 1 -maxdepth 1 ! -name backup -exec rm -rf {} +
else
  rm -rf "$TUTOR_DIR"
fi
if [ -n "$PROJ" ]; then
  # The short command goes too when this was the last class folder (command.sh was read before tutor/ was removed).
  [ -n "${CMDSH:-}" ] && bash -c "$CMDSH" _ remove "$PROJ"
  # Remove only empty folders the kit made; keep any with other files.
  rmdir "$CLAUDE_HOME/skills" "$CLAUDE_HOME/output-styles" "$CLAUDE_HOME" 2>/dev/null
  echo "claude-tutor removed from $PROJ."
else
  echo "claude-tutor removed. New terminals will not have the claude-tutor command."
fi
