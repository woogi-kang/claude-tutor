#!/usr/bin/env bash
# claude-tutor 제거: 설치 전 파일을 되돌리고 키트 파일과 PATH 줄을 지운다.
TUTOR_DIR="${TUTOR_DIR:-$HOME/.claude/tutor}"
CLAUDE_HOME="${CLAUDE_HOME:-$HOME/.claude}"
KEEP=0; YES=0
for a in "$@"; do case "$a" in --keep-backup) KEEP=1;; --yes) YES=1;; esac; done

if [ "$YES" -ne 1 ]; then
  printf '원래 설정으로 되돌리고 claude-tutor 를 지울까요? [y/N] '
  read -r ans < /dev/tty 2>/dev/null || ans=n
  case "$ans" in y|Y) ;; *) echo "취소했어요."; exit 0;; esac
fi

BK="$TUTOR_DIR/backup"
# 새것부터 옛것 순서로 복사하면 가장 오래된 백업(설치 전 원본)이 마지막에 이겨요.
if [ -d "$BK" ]; then
  # 경로에 띄어쓰기가 있어도(윈도우 사용자 이름 "Kim Minsu") 한 줄씩 읽어요.
  ls -1d "$BK"/*/ 2>/dev/null | sort -r | while IFS= read -r d; do
    [ -d "$d" ] && cp -R "$d". "$CLAUDE_HOME/" 2>/dev/null
  done
  oldest="$(ls -1d "$BK"/*/ 2>/dev/null | sort | head -1)"
  if [ -n "$oldest" ] && [ -f "$oldest/ABSENT" ]; then
    while IFS= read -r p; do [ -n "$p" ] && rm -rf "${CLAUDE_HOME:?}/$p"; done < "$oldest/ABSENT"
  fi
  rm -f "$CLAUDE_HOME"/backup-marker 2>/dev/null
fi
rm -f "$CLAUDE_HOME/ABSENT" "$CLAUDE_HOME/.keep"

# PATH 줄 지우기 (폴더 설치는 넣은 적이 없으니 건드리지 않아요)
[ -f "$TUTOR_DIR/project" ] || for rc in "$HOME/.zshrc" "$HOME/.bashrc"; do
  [ -f "$rc" ] || continue
  awk '/# claude-tutor begin/{skip=1} !skip{print} /# claude-tutor end/{skip=0}' "$rc" > "$rc.tmp" && mv "$rc.tmp" "$rc"
done

# 설치하면서 새로 만든 셸 설정 파일은 키트 줄만 있으면 지워요.
if [ -f "$TUTOR_DIR/created_files" ]; then
  while IFS= read -r f; do
    [ -f "$f" ] || continue
    if [ ! -s "$f" ] || [ "$(cat "$f")" = '[ -f ~/.bashrc ] && . ~/.bashrc' ]; then rm -f "$f"; fi
  done < "$TUTOR_DIR/created_files"
fi

PROJ="$(cat "$TUTOR_DIR/project" 2>/dev/null)"
if [ "$KEEP" -eq 1 ]; then
  find "$TUTOR_DIR" -mindepth 1 -maxdepth 1 ! -name backup -exec rm -rf {} +
else
  rm -rf "$TUTOR_DIR"
fi
if [ -n "$PROJ" ]; then
  # 키트가 만든 빈 폴더만 지워요. 다른 파일이 있으면 그대로 둬요.
  rmdir "$CLAUDE_HOME/skills" "$CLAUDE_HOME/output-styles" "$CLAUDE_HOME" 2>/dev/null
  echo "claude-tutor 를 $PROJ 에서 지웠어요."
else
  echo "claude-tutor 를 지웠어요. 새 터미널부터는 claude-tutor 명령이 없어요."
fi
