---
name: level
description: 튜터 단계를 목록에서 골라 바꿔요. /level 만 치면 단계별 설명을 보고 고르고, /level 2 코드 처럼 바로 바꿀 수도 있어요.
argument-hint: "[단계] [코드]"
disable-model-invocation: true
allowed-tools: Bash(bash "$HOME/.claude/tutor/bin/claude-tutor" level *), AskUserQuestion
---
# 지금 단계

!`bash "$HOME/.claude/tutor/bin/claude-tutor" level --skill $ARGUMENTS`

## 할 일

위 결과에 "바꿨어요"가 있으면 이미 바뀐 거예요. 결과를 한 문장으로 전하고 "`/exit`로 종료하고 `claude`를 다시 실행하면 새 단계가 적용돼요"라고 덧붙인 뒤 끝내요.
위 결과에 "코드가 맞지 않아요"나 "코드가 필요해요"가 있으면 그 문장을 전하고 아래 순서로 다시 고르게 해요.

그 밖에는 AskUserQuestion 한 번으로 두 가지를 물어요.

1. header "단계", 질문 "어느 단계로 바꿀까요?", 보기 세 개. 지금 단계 보기의 label 끝에 " (지금)"을 붙여요.
   - label "Level1 견습생", description "Claude가 선생님처럼 설명하고 힌트를 줘요. 코드는 내가 직접 쓰고 고쳐요."
   - label "Level2 주니어", description "Claude가 짝꿍처럼 같이 짜요. 내가 설계를 먼저 말하면 20줄 안팎으로 제안하고, 내가 승인할 때마다 파일을 고쳐요."
   - label "Level3 개발자", description "Claude가 조수처럼 맡은 일을 해요. 작업 폴더 안의 파일을 고치고, 무엇을 바꿨는지 알려 줘요."
2. header "코드", 질문 "올릴 때는 수업에서 받은 코드를 Type something 에 적어 주세요. 내릴 때는 첫 번째 보기를 골라요.", 보기 두 개.
   - label "내리기라서 코드 없음", description "지금보다 낮은 단계로 바꿀 때 골라요."
   - label "코드를 아직 몰라요", description "단계를 바꾸지 않고 끝내요."

답을 받으면 아래처럼 해요.
- "코드를 아직 몰라요"면 "코드는 수업에서 알려 줘요"라고 말하고 끝내요.
- 그 밖에는 Bash로 `bash "$HOME/.claude/tutor/bin/claude-tutor" level --skill 숫자 --code 코드`를 한 번 실행해요. 내리기면 `--code` 없이 실행해요. 지금과 같은 단계를 골랐으면 실행하지 않고 "이미 그 단계예요"라고 말해요.
- 실행 결과를 한 문장으로 전하고, 바뀌었으면 `/exit` 뒤 다시 실행하라고 덧붙여요.

코드를 짐작하거나 알려 주지 않아요. 이 명령 말고 다른 방법으로 단계를 바꾸지 않아요.
