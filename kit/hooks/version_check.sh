#!/usr/bin/env bash
# SessionStart: 시작할 때 버전과 단계를 한 줄로 보여 주고, 최신보다 낮으면 안내를 덧붙인다.
# Claude에게도 지금 단계를 알려 줘요(additionalContext).
TUTOR_DIR="${TUTOR_DIR:-$HOME/.claude/tutor}"
URL="${TUTOR_LATEST_URL:-https://github.com/woogi-kang/claude-tutor/releases/latest/download/LATEST}"
VER="$(cat "$TUTOR_DIR/VERSION" 2>/dev/null || echo ?)"
LEVEL="$(cat "$TUTOR_DIR/level" 2>/dev/null || echo 1)"
case "$LEVEL" in 1|2|3) ;; *) LEVEL=1;; esac
LATEST="$(curl -fsSL --max-time 3 "$URL" 2>/dev/null | head -1 | tr -cd '0-9.')"
[ -n "$LATEST" ] && echo "$LATEST" > "$TUTOR_DIR/LATEST"
case "$LEVEL" in 1) LN="견습생";; 2) LN="주니어";; 3) LN="개발자";; esac
MSG="claude-tutor $VER · Level${LEVEL} ${LN}"
if [ -n "$LATEST" ] && [ "$LATEST" != "$VER" ]; then
  MSG="$MSG · 새 버전 $LATEST 이 나왔어요. 터미널에서 claude-tutor update 를 입력해 주세요."
fi
CTX="지금 튜터 단계는 Level${LEVEL}(${LN}) 이에요. 전역 CLAUDE.md의 Level$LEVEL 규칙을 따라요."
printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$MSG" "$CTX"
exit 0
