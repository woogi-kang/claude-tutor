#!/usr/bin/env bash
# UserPromptSubmit: 질문 모양을 보고 맞는 학습 명령(스킬)을 Claude에게 귀띔해요.
# 모델을 따로 부르지 않고 글자 모양만 봐요. 확실할 때만 하나를 고르고, 나머지 질문은 그냥 통과해요.
# 의존: bash, grep, sed, tr, date
TUTOR_DIR="${TUTOR_DIR:-$HOME/.claude/tutor}"
INPUT="$(cat | tr -d '\r')"
PROMPT="$(printf '%s' "$INPUT" | sed -n -E 's/.*"prompt"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' | head -1)"
[ -z "$PROMPT" ] && exit 0
case "$PROMPT" in /*) exit 0;; esac   # 이미 명령을 쳤으면 그대로

has() { printf '%s' "$PROMPT" | grep -q -i -E "$1"; }
S=""
# 순서가 우선순위예요. 오류를 붙여 넣은 질문은 다른 말이 섞여도 /error 예요.
if has '(Traceback|[A-Za-z]+(Error|Exception)\b|ERR_[A-Z_]+|command not found|No such file|fatal: |cannot find module|is not defined)' \
   || has '(오류|에러)(가|이|는)? ?(나|났|떠|떴|뜨|뜹|발생|생겨|생겼)|(이|이런|이 ?코드) ?(오류|에러).*(뭐|왜|무슨)'; then S=error
elif has '(오늘|이제)(은|는)? ?(공부)?(는|를)? ?(끝|마무리|그만|여기까지)|(정리|마무리)하고 (끝|마칠|마치|갈)|오늘 배운 (거|것|내용).*정리|복습 ?노트'; then S=wrapup
elif has '(문제|퀴즈) ?(좀 |하나 |몇 ?개 ?|를 )?(내|만들어) ?(줘|주세요|줄래|봐)|퀴즈|이해했는지 (확인|테스트|점검)'; then S=quiz
elif has '(내|제) ?코드 ?(좀 |를 )?(봐|리뷰|검토|평가|확인해)|코드 ?리뷰|리뷰해|잘 ?(짰|썼|만들었|했)는지'; then S=review
elif has '힌트|막혔|막혀|어디서(부터)? ?(시작|손)|어떻게 (시작|풀어야|접근)|감이 (안|잘 안) ?(와|잡)'; then S=hint
elif has '(왜|어째서) ?(굳이 )?(필요|써|쓰|사용|배우|배워|나눠|나누|분리|따로|(이렇게|저렇게) ?(써|쓰|해야|적어|나눠))|(이거|이걸|이것을?|그걸) 왜|필요한지 (모르|잘 모르)|(없으면|안 쓰면) (안 ?돼|뭐가|어떻게)|왜 (파일|폴더)(을|를)? ?(나눠|나누|따로|분리)'; then S=why
elif has '이해가 (안|잘 안)|헷갈|무슨 (뜻|말)인지|뭔지 (모르|잘 모르)|왜 그런지 모르'; then S=explain
fi
[ -z "$S" ] && exit 0

# 같은 명령을 세 번 넘게 안내했으면 짧게만 알려요.
LOG="$TUTOR_DIR/route.log"
N="$(grep -c "^$S\$" "$LOG" 2>/dev/null)"; N="${N:-0}"
{ echo "$S" >> "$LOG"; } 2>/dev/null
if [ "$N" -lt 3 ]; then
  LINE="이번 질문은 /$S 방식으로 볼게요. 다음엔 /$S 를 직접 쳐도 돼요."
else
  LINE="(/$S 방식)"
fi
CTX="[학습 명령 안내] 이 질문은 /$S 명령에 잘 맞아 보여요. 질문이 정말 그 일이면 Skill 도구로 $S 스킬을 불러 그 순서대로 답하고, 답 맨 첫 줄에 '$LINE' 를 적어요. 맞지 않으면 이 안내는 무시하고 평소처럼 답해요."
printf '{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"%s"}}\n' "$CTX"
exit 0
