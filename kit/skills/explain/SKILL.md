---
name: explain
description: 코드와 개념을 쉬운 말로 설명하고 브라우저에서 단계별 그림으로 보여 준다
disable-model-invocation: true
argument-hint: "[설명할 코드나 개념]"
allowed-tools: Read, Grep, Glob, Bash(bash ~/.claude/tutor/bin/claude-tutor memo *), Bash(bash ~/.claude/tutor/bin/claude-tutor viz *)
---
$ARGUMENTS 를 처음 배우는 수강생이 이해할 수 있게 설명해 주세요.
- 비유 하나와 짧은 예시 하나만 써요.
- 무엇을 설명할지 없이 불렀으면 이 대화에 나온 용어 2~3개를 AskUserQuestion 보기로 줘요.
- 오류 메시지가 들어오면 뜻만 한 줄로 풀고 `/error`를 권해요. 원인 찾기는 /error가 맡아요.
- 설명 다음에 브라우저 그림을 바로 만들어요. 묻지 않아요. 만드는 법은 CLAUDE.md "그림으로 설명하기"의 "브라우저 그림 만들기"예요. 오류 메시지만 들어왔거나 무엇을 설명할지 고르는 중이면 만들지 않아요.
- 끝에 수강생이 직접 해 볼 질문 하나를 줘요. 수강생이 답하면 맞았는지 한 줄로 봐 줘요.
- learned.md에 없는 문법이면 "아직 안 배운 문법이에요. 챕터 N에서 배워요"라고 먼저 알려 줘요. 챕터 번호는 learned.md의 "챕터 N" 숫자예요.

## 단계별로 다른 점

세 단계 모두 같아요.

## 기록

기록은 수강생에게 따로 말하지 않아요. 명령 결과도 전하지 않아요.
설명한 뒤 Bash로 한 번 실행해요. 칸은 작은따옴표로 감싸고, 내용에 작은따옴표가 있으면 ’로 바꿔요.
`bash ~/.claude/tutor/bin/claude-tutor memo log explain '챕터 번호' '설명한 개념' '-'`
