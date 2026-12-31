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
if printf '%s' "$PROMPT" | grep -q -i -E '(커밋|commit) ?(메시지|메세지|message|-m).*(써|적어|작성해|만들어|지어|추천해|뽑아|골라|정해) ?(줘|주세요|주실|줄래|달라|봐)|(커밋|commit) ?(메시지|메세지|message) ?추천' \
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
  # Level2: 함수 하나처럼 작은 일은 통과하고, 통째로 맡기는 말과 과제를 대신 풀어 달라는 말만 돌려보내요.
  REQ='(줘|주세요|주라|주실|주시|줄래|줄 수|달라|부탁)'
  # 묻는 말과 직접 해 본 이야기는 통과해요.
  if ! printf '%s' "$PROMPT" | grep -q -E "$REQ"; then
    printf '%s' "$PROMPT" | grep -q -E '(요|까|니|냐|죠|야)\?' && exit 0
  fi
  printf '%s' "$PROMPT" | grep -q -E '(해|만들어|고쳐|짜) ?(준|주신)|해 ?봤|(만들었|짰|작성했|고쳤)는데' && exit 0
  # 설명, 확인처럼 공부를 돕는 부탁은 빼고 봐요.
  PROMPT="$(printf '%s' "$PROMPT" | sed -E "s/(설명|확인|리뷰|검토|점검|정리|비교|요약|복습|번역|안내|소개|분석|해석|추천)(을|를)? ?(좀 )?해 ?(줘|주세요|주실|줄래|줄 수)|힌트[^?]{0,20}(줘|주세요|주실|줄래|줄 수)//g")"
  PAT="통째로|통으로 ?(만들|짜|해|다)|처음부터 끝까지|알아서[^?]*$REQ|(네|니|너)가 ?(다 |그냥 |전부 )?(해|짜|만들어|써|고쳐|풀어) ?(줘|주세요|라|봐|$)"
  PAT="$PAT|(정답|완성|완성된|전체|모든|풀) ?(코드|소스)(를|만|로)? ?(좀 )?(다 )?(써|짜|보여|알려|만들어|작성해)? ?$REQ|(정답|모범 ?답안)(을|만|부터|좀)? ?(좀 )?(다 )?(보여|알려)? ?($REQ|주면)|답만 ?(좀 )?(보여|알려)? ?$REQ|(답|답안) ?코드[^?]{0,10}(줘|주)|코드 ?만 ?$REQ"
  PAT="$PAT|(과제|숙제|미션|check\.py)[^?]*((풀어|해|만들어|짜|고쳐|채워|써|적어) ?$REQ|통과(하게|하도록|되게|시켜)[^?]*$REQ)|문제[^?]{0,30}풀어 ?$REQ|(과제|숙제) ?(좀 )?부탁"
  # 입력과 출력이나 설계를 말했으면 여기까지만 봐요.
  if ! printf '%s' "$PROMPT" | grep -q -E '입력|출력|반환|돌려|설계|받아서|->'; then
    PAT="$PAT|대신 ?(해|써|짜|풀어)|완성해 ?$REQ|(전부|싹|모두|다) ?(다 )?(만들어|짜|채워|해|고쳐|풀어|구현해|작성해|넣어) ?$REQ"
    # 함수나 버튼처럼 작은 것이 아니라 화면, 앱, API 를 맡기는 말이에요.
    printf '%s' "$PROMPT" | grep -q -E '함수|메서드|버튼|한 줄|이 부분|이 줄' \
      || PAT="$PAT|(화면|페이지|앱|사이트|서비스|게시판|쇼핑몰|백엔드|프론트|프로젝트|기능|API|CRUD)[^?]*(만들어|구현해|짜|작성해|추가해|개발해) ?($REQ|$)|코드 ?(좀 )?(짜|작성해|써) ?$REQ"
  fi
  EN='do it for me|(write|build|implement|create|make|code) (me )?(the (whole|entire|full|complete)|everything|an? ([a-z-]+ ){0,3}(app|website|site|page|api|backend|frontend|project|service))|(full|complete|entire|whole) code|(do|solve|finish|complete) (my|the|this) (whole |entire )?(homework|assignment)|check\.py pass'
fi

if printf '%s' "$PROMPT" | grep -q -E "$PAT" || printf '%s' "$PROMPT" | grep -q -i -E "$EN"; then
  echo "직접 만들어 볼 수 있게 도와드릴게요. 아래 세 줄을 채워서 보내 주세요." >&2
  echo "1) 내가 해 본 것: (코드나 명령을 붙여 넣기)" >&2
  echo "2) 기대한 결과:" >&2
  echo "3) 실제로 나온 결과나 오류:" >&2
  [ "$LEVEL" = "2" ] && echo "새로 만들 함수라면 무엇이 들어가고(입력) 무엇이 나오는지(출력)를 적어도 돼요." >&2
  echo "어디서부터 시작할지 모르겠다면 /hint 로 힌트를 받아 보세요." >&2
  exit 2
fi
exit 0
