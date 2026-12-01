#!/usr/bin/env bash
# UserPromptSubmit: "해줘" 식 요청이면 먼저 본인 시도를 쓰게 돌려보낸다.
# 의존: bash, grep, sed, cat, date (macOS, Windows Git Bash 모두 기본 제공)
TUTOR_DIR="${TUTOR_DIR:-$HOME/.claude/tutor}"
LEVEL="$(cat "$TUTOR_DIR/level" 2>/dev/null || echo 1)"
INPUT="$(cat | tr -d '\r')"   # stdin 전체(JSON). jq 없이 글자만 검사한다.

# 집중 모드: 정해진 시각까지 모든 질문을 돌려보낸다.
UNTIL="$(cat "$TUTOR_DIR/focus_until" 2>/dev/null)"
NOW="$(date +%s)"
if [ -n "$UNTIL" ] && [ "$NOW" -lt "$UNTIL" ] 2>/dev/null; then
  echo "지금은 집중 시간이에요. $(( (UNTIL - NOW + 59) / 60 ))분 뒤에 다시 질문할 수 있어요." >&2
  exit 2
fi

# 프롬프트 칸만 꺼내요. 폴더 경로(cwd) 같은 다른 칸의 글자에 속지 않게 해요.
PROMPT="$(printf '%s' "$INPUT" | sed -n -E 's/.*"prompt"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' | head -1)"
[ -z "$PROMPT" ] && PROMPT="$INPUT"

# 슬래시 명령(/hint 등)은 그대로 통과
case "$PROMPT" in /*) exit 0;; esac

# 커밋 메시지는 어느 단계에서도 수강생이 써요.
if printf '%s' "$PROMPT" | grep -q -i -E '(커밋|commit) ?(메시지|message).*(써|적어|작성해|만들어|지어) ?(줘|주세요|주실|줄래|달라|봐)' \
  || printf '%s' "$PROMPT" | grep -q -i -E '(write|make|generate|suggest).*commit message'; then
  echo "/commit-help 를 입력하면 바뀐 내용부터 같이 정리해요. 커밋 메시지는 그걸 보고 직접 써 보세요." >&2
  exit 2
fi

[ "$LEVEL" = "3" ] && exit 0

# 질문은 통과: 영어 how do I 질문, 예시를 보여 달라는 요청
printf '%s' "$PROMPT" | grep -q -i -E '^(how (do|can|should) i|why |what )' && exit 0
printf '%s' "$PROMPT" | grep -q -E '예시' && ! printf '%s' "$PROMPT" | grep -q -E '완성|전부|통째|구현|과제' && exit 0

# 본인 시도를 적었으면 통과: 안내 문구의 첫 줄, 코드 블록
printf '%s' "$PROMPT" | grep -q -E '내가 해 본|내가 해본|내 시도|내 코드|```' && exit 0

# 대신 만들어 달라는 말. 끝말은 줘, 주세요, 줄래, 달라를 모두 잡아요.
END='( ?(줘|주세요|주실|주고|주면|주라|줄래|줄 수|달라|봐))'
if [ "$LEVEL" = "1" ]; then
  PAT="(만들어|짜|작성해|구현해|고쳐|수정해|완성해|채워|바꿔|대신 ?해|해결해)$END|(작성|구현|수정|해결) ?(좀 )?해$END|(만들어|짜|작성|구현|수정|해결|완성)[^ ]* ?(좀 )?부탁|완성해|전부 ?(다 )?(해|만들)|다 ?해 ?(줘|주세요)|통째로|코드 ?(좀 )?(줘|주세요|짜)|정답 ?코드|(숙제|과제) ?(좀 )?(다 )?(해|풀어)$END|(전체|전부|완성|모든) ?코드 ?(를 )?(좀 )?(줘|주세요|보여|알려|짜|써)|코드 ?(를 )?(전부|전체|다) ?(보여|줘|주세요|알려)"
  EN='(write|make|build|create|fix|implement|finish|code) (me|it|this|the|a|an) |do it for me|give me the (code|answer)'
else
  PAT="완성해$END|전부 ?(다 )?(해|만들)|통째로|대신 ?(해|써|짜)"
  EN='do it for me|(write|build|implement) (the whole|everything)'
fi

if printf '%s' "$PROMPT" | grep -q -E "$PAT" || printf '%s' "$PROMPT" | grep -q -i -E "$EN"; then
  echo "직접 만들어 볼 수 있게 도와드릴게요. 아래 세 줄을 채워서 보내 주세요." >&2
  echo "1) 내가 해 본 것: (코드나 명령을 붙여 넣기)" >&2
  echo "2) 기대한 결과:" >&2
  echo "3) 실제로 나온 결과나 오류:" >&2
  echo "어디서부터 시작할지 모르겠다면 /hint 로 힌트를 받아 보세요." >&2
  exit 2
fi
exit 0
