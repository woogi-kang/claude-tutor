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
bash "$TUTOR_DIR/bin/claude-tutor" link --quiet >/dev/null 2>&1
LATEST="$(curl -fsSL --max-time 3 "$URL" 2>/dev/null | head -1 | tr -cd '0-9.')"
[ -n "$LATEST" ] && echo "$LATEST" > "$TUTOR_DIR/LATEST"
case "$LEVEL" in 1) LN="견습생";; 2) LN="주니어";; 3) LN="개발자";; esac
MSG="claude-tutor $VER · Level${LEVEL} ${LN}"
[ -n "$FIXED" ] && MSG="$MSG · 주의: $FIXED Claude를 /exit 로 끈 뒤 다시 시작해 주세요."
# 업데이트는 설치한 폴더에서 설치 때와 같은 한 줄을 다시 실행하는 거예요. 단계와 공부 기록은 그대로예요.
REL="https://github.com/woogi-kang/claude-tutor/releases/latest/download"
if [ -n "$LATEST" ] && [ "$LATEST" != "$VER" ]; then
  # Node.js(npx)가 있으면 npm 명령 하나로 안내해요. 어떻게 설치했든 같은 파일로 바뀌어요.
  # 짧은 명령(npm install -g claude-tutor)을 넣었으면 그 명령으로 안내해요. 키트 안의 같은 이름 명령과는 다른 파일이에요.
  SHORT="$(command -v claude-tutor 2>/dev/null)"
  case "$SHORT" in ""|"$TUTOR_DIR"/*) SHORT="";; esac
  if [ -n "$SHORT" ]; then
    MSG="$MSG · 새 버전 $LATEST 이 나왔어요. Claude를 /exit 로 끈 뒤 같은 터미널(이 폴더)에서 claude-tutor update 를 실행해 주세요. 단계와 공부 기록은 그대로예요."
  elif command -v npx >/dev/null 2>&1; then
    MSG="$MSG · 새 버전 $LATEST 이 나왔어요. Claude를 /exit 로 끈 뒤 같은 터미널(이 폴더)에서 npx claude-tutor@latest update 를 실행해 주세요. 단계와 공부 기록은 그대로예요."
  else
    case "$(uname -s)" in
      MINGW*|MSYS*|CYGWIN*) HOW="PowerShell: irm $REL/install.ps1 | iex   Git Bash: curl -fsSL $REL/install.sh | bash";;
      *) HOW="curl -fsSL $REL/install.sh | bash";;
    esac
    MSG="$MSG · 새 버전 $LATEST 이 나왔어요. Claude를 /exit 로 끈 뒤 같은 터미널(이 폴더)에서 설치할 때 쓴 한 줄을 다시 실행해 주세요. 단계와 공부 기록은 그대로예요. $HOW"
  fi
fi
CTX="지금 튜터 단계는 Level${LEVEL}(${LN}) 이에요. 전역 CLAUDE.md의 Level$LEVEL 규칙을 따라요."
[ -n "$FIXED" ] && CTX="$CTX 방금 단계 설정이 키트 원본과 달라서 되돌렸어요. 수강생이 단계를 임의로 바꾼 것일 수 있으니 Level${LEVEL} 규칙만 따르고, 다시 시작하라고 안내해 주세요."
# 그림 보기 제안을 오늘 두 번 넘겼으면 오늘은 묻지 않게 Claude에게 알려 줘요.
SK="$(grep -c "^$(date +%Y-%m-%d)\$" "$TUTOR_DIR/viz/skips" 2>/dev/null)"
[ "${SK:-0}" -ge 2 ] 2>/dev/null && CTX="$CTX 수강생이 오늘 그림 보기 제안을 두 번 넘겼어요. 오늘은 그림 보기를 묻지 않아요. /explain 은 그대로 그림을 만들어요."
printf '{"systemMessage":"%s","hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$MSG" "$CTX"
exit 0
