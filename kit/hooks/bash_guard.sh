#!/usr/bin/env bash
# PreToolUse(Bash, PowerShell): deny 규칙을 피해 가는 우회 모양을 막는다. 의존: bash, grep, sed, cat
INPUT="$(cat | tr -d '\r')"
LEVEL="$(cat "${TUTOR_DIR:-$HOME/.claude/tutor}/level" 2>/dev/null || echo 1)"
block(){ echo "$1" >&2; exit 2; }

# 명령 칸만 꺼내요. 설명(description) 칸의 "git commit" 같은 글자에 속지 않게 해요.
CMD="$(printf '%s' "$INPUT" | sed -n -E 's/.*"command"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' | head -1)"
[ -z "$CMD" ] && CMD="$INPUT"

# 공부 기록 명령(claude-tutor memo)과 그림 설명 명령(claude-tutor viz)은 정해진 모양일 때만 통과해요.
# 키트 명령으로 시작하고, 내용은 작은따옴표 안에 있고, 따옴표 밖에 ; & | < > $ 백틱 \ 이 없어야 해요.
if printf '%s' "$CMD" | perl -ne 'BEGIN{$/=undef} exit 1 unless m{^bash +[^\s;&|<>\$`"'"'"']*\.claude/tutor/bin/claude-tutor +(memo|viz|link)(\s|$)}; s/'"'"'[^'"'"']*'"'"'//g; exit(/[;&|<>\$`"'"'"'\\\n]/ ? 1 : 0)'; then exit 0; fi

# 키트를 지우거나 집중 모드를 끄거나 기록을 지우는 명령, 단계 바꾸기는 수강생이 터미널에서 직접 해요.
# 단계 바꾸기는 /level 스킬이 쓰는 모양(level --skill)만 열어 둬요.
printf '%s' "$CMD" | grep -q -E 'claude-tutor[^;&|]* (uninstall|focus)( |$)|claude-tutor[^;&|]* notes +--clear|tutor/uninstall\.sh' \
  && block "키트 지우기, 집중 모드, 기록 지우기는 터미널에서 직접 해 주세요."
printf '%s' "$CMD" | grep -q -E 'claude-tutor[^;&|]* level( |$)' && ! printf '%s' "$CMD" | grep -q -E 'claude-tutor +level +--skill( |$)' \
  && block "단계는 Claude 안에서 /level 로 바꾸거나 터미널에서 직접 바꿔 주세요."

# git commit/push 를 옵션으로 감춘 모양: git -C . commit, git -c x=y push
printf '%s' "$CMD" | grep -q -E '(^|[^a-zA-Z])git(\.exe)?([[:space:]][^;&|]*)?[[:space:]](commit|push)([^a-zA-Z0-9_-]|$)' \
  && block "커밋과 푸시는 터미널에서 직접 해 주세요. 메시지 쓰기가 막히면 /commit-help 를 써 보세요."

# 키트 설정을 끄거나 고치는 명령은 모든 단계에서 막아요.
printf '%s' "$CMD" | grep -q -E 'disableAllHooks' \
  && block "튜터 설정은 Claude가 바꿀 수 없어요."
printf '%s' "$CMD" | grep -q -E '\.claude[/\\]' \
  && printf '%s' "$CMD" | grep -q -E '>|(^|[ ;&|])(tee|cp|mv|rm|sed +-i|chmod|ln|Set-Content|Out-File|Remove-Item|Copy-Item|Move-Item)( |$)' \
  && block "튜터 설정이 있는 .claude 폴더는 Claude가 바꿀 수 없어요."

if [ "$LEVEL" = "1" ]; then
  # 파일을 쓰는 한 줄 우회: python -c, node -e, 파일에 쓰는 heredoc
  printf '%s' "$CMD" | grep -q -E '(^|[^a-zA-Z])(python3?|py|node|deno|ruby|perl|php)(\.exe)? +(-[a-zA-Z]+ +)*(-c|-e|-r|-) ?' \
    && block "지금 단계에서는 Claude가 파일을 만들거나 고칠 수 없어요. 직접 파일에 적어 보세요."
  printf '%s' "$CMD" | grep -q -E "cat +> *[^ ]+ *<<|printf .* > *[^ ]+|Set-Content|Out-File|New-Item" \
    && block "지금 단계에서는 Claude가 파일을 만들거나 고칠 수 없어요. 직접 파일에 적어 보세요."
  # 파일을 만들거나 고치거나 지우는 명령과 파일로 내보내기(> 파일)
  printf '%s' "$CMD" | grep -q -E '(^|[;&|(`]|[[:space:]])(cp|mv|rm|rmdir|touch|mkdir|tee|ln|sed +-i)([[:space:]]|$)|(^|[^0-9&>])>>? *([^ &>/]|/[^d])' \
    && block "지금 단계에서는 Claude가 파일을 만들거나 고칠 수 없어요. 직접 파일에 적어 보세요."
fi
exit 0
