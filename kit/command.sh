#!/usr/bin/env bash
# claude-tutor short command: puts "claude-tutor" in ~/.local/bin so a student can type
#   claude-tutor update      (and status, check, level, notes, uninstall ...)
# in the class folder or any folder below it. install.sh calls "add", uninstall.sh calls "remove".
#   bash command.sh add    <class folder> <kit source folder>
#   bash command.sh remove <class folder>
# The command is shared by every class folder on this computer. "remove" takes it away (with the
# PATH line it added) only when the last class folder is uninstalled, so the home folder ends up
# exactly as before. CLAUDE_TUTOR_NO_COMMAND=1 skips all of this (tests that compare shell files).
# All messages are English and this file is ASCII only: a Windows console may not show Korean.
set -u
[ "${CLAUDE_TUTOR_NO_COMMAND:-0}" = 1 ] && exit 0
ACT="${1:-}"; PROJ="${2:-}"; SRC="${3:-}"
BIN="$HOME/.local/bin"
STATE="$HOME/.local/share/claude-tutor"
CMD="$BIN/claude-tutor"
WIN=0; case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) WIN=1;; esac

# Windows: the user PATH lives in the registry. PowerShell reads and writes it; the folder goes in as C:\...
# The value before our change is kept in a file, so remove can put back the exact same text.
winpath() {  # $1 = add|remove, $2 = folder (C:\...), $3 = file for the old value (C:\...)
  WP_ACT="$1" WP_DIR="$2" WP_OLD="$3" powershell.exe -NoProfile -NonInteractive -Command '
    $d = $env:WP_DIR; $p = [Environment]::GetEnvironmentVariable("Path", "User"); if ($null -eq $p) { $p = "" }
    $parts = @($p -split ";" | Where-Object { $_ -ne "" })
    if ($env:WP_ACT -eq "add") {
      if ($parts -notcontains $d) {
        [IO.File]::WriteAllText($env:WP_OLD, $p, (New-Object Text.UTF8Encoding($false)))
        $n = if ($p -eq "" -or $p.EndsWith(";")) { $p + $d } else { $p + ";" + $d }
        [Environment]::SetEnvironmentVariable("Path", $n, "User"); "added"
      }
    } else {
      $n = @($parts | Where-Object { $_ -ne $d })
      if ($n.Count -ne $parts.Count) {
        $old = if (Test-Path $env:WP_OLD) { [IO.File]::ReadAllText($env:WP_OLD) } else { $null }
        $oldParts = if ($null -ne $old) { @($old -split ";" | Where-Object { $_ -ne "" }) } else { $null }
        # Nothing else changed since install: the exact old text. Otherwise only our folder comes out.
        if ($null -ne $old -and (($oldParts -join ";") -eq ($n -join ";"))) { $v = $old } else { $v = ($n -join ";") }
        [Environment]::SetEnvironmentVariable("Path", $v, "User"); "removed"
      }
    }' 2>/dev/null | tr -d '\r'
}
mkdir_track() {  # make a folder and remember it if we made it, so remove can take it back
  [ -d "$1" ] && return 0
  mkdir_track "$(dirname "$1")"
  mkdir "$1" 2>/dev/null || return 1
  NEWDIRS="${NEWDIRS:-}$1
"
}

case "$ACT" in
add)
  [ -n "$PROJ" ] && [ -f "$SRC/kit/bin/claude-tutor-command" ] || exit 0
  # Our own command is replaced on update. A different program with the same name is left alone.
  if [ -e "$CMD" ] && ! grep -q 'claude-tutor short command' "$CMD" 2>/dev/null; then
    echo "  $CMD already exists and is not ours. The short command was not added."; exit 0
  fi
  NEWDIRS=""
  mkdir_track "$BIN" && mkdir_track "$STATE" || { echo "  Could not make $BIN. The short command was not added."; exit 0; }
  [ -n "$NEWDIRS" ] && printf '%s' "$NEWDIRS" >> "$STATE/created_dirs"
  cp "$SRC/kit/bin/claude-tutor-command" "$CMD" && chmod +x "$CMD"
  if [ "$WIN" = 1 ]; then
    # For PowerShell and cmd: start Git Bash on the same script. Git Bash itself runs the file above.
    GB="$(cygpath -w / 2>/dev/null)"; GB="${GB%\\}\\bin\\bash.exe"
    printf '@"%s" "%%~dp0claude-tutor" %%*\r\n' "$GB" > "$CMD.cmd"
  fi
  grep -qxF "$PROJ" "$STATE/folders" 2>/dev/null || echo "$PROJ" >> "$STATE/folders"
  # PATH: nothing to do if ~/.local/bin is already there (the Claude Code installer often adds it).
  case ":$PATH:" in *":$BIN:"*|*":$BIN/:"*) exit 0;; esac
  if [ "$WIN" = 1 ]; then
    [ "$(winpath add "$(cygpath -w "$BIN")" "$(cygpath -w "$STATE/winpath_old")")" = added ] && echo 1 > "$STATE/winpath"
  else
    RC="$HOME/.bashrc"; case "${SHELL:-}" in *zsh*) RC="$HOME/.zshrc";; esac
    if ! grep -q '# claude-tutor command begin' "$RC" 2>/dev/null; then
      [ -e "$RC" ] || echo "$RC" >> "$STATE/created_files"
      # A newline only if the file lacks one, and remember it, so remove restores the exact bytes.
      if [ -s "$RC" ] && [ -n "$(tail -c1 "$RC")" ]; then printf '\n' >> "$RC"; echo "$RC" >> "$STATE/added_newline"; fi
      { printf '# claude-tutor command begin\n'; printf 'export PATH="$HOME/.local/bin:$PATH"\n'; printf '# claude-tutor command end\n'; } >> "$RC"
      echo "$RC" >> "$STATE/rc_files"
    fi
  fi
  echo "NEWTERM"
  ;;
remove)
  [ -f "$STATE/folders" ] || exit 0
  grep -vxF "$PROJ" "$STATE/folders" > "$STATE/folders.tmp"; mv "$STATE/folders.tmp" "$STATE/folders"
  # Folders that were deleted without uninstall do not count.
  while IFS= read -r d; do [ -f "$d/.claude/tutor/VERSION" ] && [ "$d" != "$PROJ" ] && exit 0; done < "$STATE/folders"
  # Last class folder: take everything back.
  grep -q 'claude-tutor short command' "$CMD" 2>/dev/null && rm -f "$CMD" "$CMD.cmd"
  if [ -f "$STATE/winpath" ]; then winpath remove "$(cygpath -w "$BIN")" "$(cygpath -w "$STATE/winpath_old")" >/dev/null; fi
  if [ -f "$STATE/rc_files" ]; then
    while IFS= read -r rc; do
      [ -f "$rc" ] || continue
      awk '/# claude-tutor command begin/{skip=1} !skip{print} /# claude-tutor command end/{skip=0}' "$rc" > "$rc.tmp" && mv "$rc.tmp" "$rc"
      if grep -qxF "$rc" "$STATE/added_newline" 2>/dev/null && [ -s "$rc" ]; then
        perl -0pi -e 's/\n\z//' "$rc"
      fi
    done < "$STATE/rc_files"
  fi
  if [ -f "$STATE/created_files" ]; then
    while IFS= read -r f; do [ -f "$f" ] && [ ! -s "$f" ] && rm -f "$f"; done < "$STATE/created_files"
  fi
  dirs="$(cat "$STATE/created_dirs" 2>/dev/null)"
  rm -rf "${STATE:?}"
  # Remove the folders we made, deepest first, only while they are empty.
  printf '%s\n' "$dirs" | awk '{ print length($0) "\t" $0 }' | sort -rn | cut -f2- | while IFS= read -r d; do
    [ -n "$d" ] && rmdir "$d" 2>/dev/null
  done
  echo "  The short command claude-tutor was removed too (this was the last class folder)."
  ;;
esac
exit 0
