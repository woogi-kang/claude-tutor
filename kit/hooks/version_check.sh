#!/usr/bin/env bash
# SessionStart: 시작할 때 버전과 단계를 한 줄로 보여 주고, 최신보다 낮으면 안내를 덧붙인다.
# Claude에게도 지금 단계를 알려 줘요(additionalContext).
TUTOR_DIR="${TUTOR_DIR:-$HOME/.claude/tutor}"
URL="${TUTOR_LATEST_URL:-https://github.com/woogi-kang/claude-tutor/releases/latest/download/LATEST}"
VER="$(cat "$TUTOR_DIR/VERSION" 2>/dev/null || echo ?)"
# 단계와 settings.json 이 코드 확인 없이 바뀌었으면 Level1 로 되돌려요.
FIXED="$(bash "$TUTOR_DIR/bin/claude-tutor" verify 2>/dev/null | head -1 | tr -d '"\\')"
LEVEL="$(cat "$TUTOR_DIR/level" 2>/dev/null || echo 1)"
case "$LEVEL" in 1|2|3) ;; *) LEVEL=1;; esac
# 수업 폴더 아래에 새로 만든 폴더도 연결해 둬요(설정 파일은 시작한 폴더에서만 읽혀서 복사해 둬야 해요).
# 지금 폴더가 새로 만든 Git 저장소라서 방금 학습 명령을 넣었으면 new 가 나와요.
NEWSK="$(bash "$TUTOR_DIR/bin/claude-tutor" link --start 2>/dev/null)"
LATEST="$(curl -fsSL --max-time 3 "$URL" 2>/dev/null | head -1 | tr -cd '0-9.')"
[ -n "$LATEST" ] && echo "$LATEST" > "$TUTOR_DIR/LATEST"
case "$LEVEL" in 1) LN="견습생";; 2) LN="주니어";; 3) LN="개발자";; esac
MSG="claude-tutor $VER · Level${LEVEL} ${LN}"
[ -n "$FIXED" ] && MSG="$MSG · 주의: $FIXED Claude를 /exit 로 끈 뒤 다시 시작해 주세요."
[ "$NEWSK" = new ] && MSG="$MSG · 이 폴더에 학습 명령을 넣었어요. /exit 로 끄고 다시 켜면 /hint 같은 명령이 보여요."
# 업데이트는 설치한 폴더에서 설치 때와 같은 한 줄을 다시 실행하는 거예요. 단계와 공부 기록은 그대로예요.
REL="https://github.com/woogi-kang/claude-tutor/releases/latest/download"
UPD=""
if [ -n "$LATEST" ] && [ "$LATEST" != "$VER" ]; then
  # 업데이트 안내는 영어로 따로 한 줄에 띄워요(윈도우 콘솔에서도 깨지지 않고, 명령을 그대로 복사하기 쉬워요).
  # 설치가 ~/.local/bin 에 넣은 짧은 명령이 있으면 claude-tutor update, 없으면 설치 한 줄이에요.
  if grep -q 'claude-tutor short command' "$HOME/.local/bin/claude-tutor" 2>/dev/null; then HOW="claude-tutor update"
  else
    case "$(uname -s)" in
      MINGW*|MSYS*|CYGWIN*) HOW="curl -fsSL $REL/install.sh | bash   (PowerShell: irm $REL/install.ps1 | iex)";;
      *) HOW="curl -fsSL $REL/install.sh | bash";;
    esac
  fi
  UPD="Update available: claude-tutor $VER -> $LATEST. Type /exit, then run this in the same terminal (this folder): $HOW   Your level and study notes are kept."
  MSG="$MSG\\n$UPD"
fi
CTX="지금 튜터 단계는 Level${LEVEL}(${LN}) 이에요. 전역 CLAUDE.md의 Level$LEVEL 규칙을 따라요."
# 새 버전이 있으면 Claude도 첫 답 맨 위에 같은 영어 안내를 한 번 적어요. 시작 줄을 놓친 수강생도 보게요.
[ -n "$UPD" ] && CTX="$CTX 키트 새 버전이 나왔어요. 이 대화의 첫 답 맨 위에 다음 영어 한 줄을 코드 블록 없이 그대로 한 번만 적고, 그다음 질문에 답해요: $UPD"
[ "$NEWSK" = new ] && CTX="$CTX 이 폴더에 학습 명령을 방금 넣어서 지금 대화에서는 아직 안 보여요. 첫 답에 /exit 로 끄고 다시 켜 달라고 한 줄로 알려 줘요."
[ -n "$FIXED" ] && CTX="$CTX 방금 단계 설정이 키트 원본과 달라서 되돌렸어요. 수강생이 단계를 임의로 바꾼 것일 수 있으니 Level${LEVEL} 규칙만 따르고, 다시 시작하라고 안내해 주세요."
# 그림 보기 제안을 오늘 두 번 넘겼으면 오늘은 묻지 않게 Claude에게 알려 줘요.
SK="$(grep -c "^$(date +%Y-%m-%d)\$" "$TUTOR_DIR/viz/skips" 2>/dev/null)"
[ "${SK:-0}" -ge 2 ] 2>/dev/null && CTX="$CTX 수강생이 오늘 그림 보기 제안을 두 번 넘겼어요. 오늘은 그림 보기를 묻지 않아요. /explain 은 그대로 그림을 만들어요."
printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$MSG" "$CTX"
exit 0
