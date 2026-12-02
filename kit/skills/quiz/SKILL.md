---
name: quiz
description: 내 코드를 이해했는지 문제 3개로 확인하고 틀린 문제는 오답노트에 적는다
disable-model-invocation: true
argument-hint: "[파일이나 폴더, 여러 개 가능]"
allowed-tools: Read, Grep, Glob, Bash(git status *), Bash(git diff *), Bash(bash ~/.claude/tutor/bin/claude-tutor memo *)
---
$ARGUMENTS 를 읽고 이해를 확인하는 문제 3개를 내 주세요. 파일 여러 개나 폴더를 주면 그 안의 파일을 함께 봐요. 대상이 없으면 `git status --short`로 바뀐 파일을 찾아 그 파일을 봐요. 바뀐 파일도 없으면 어떤 파일을 볼지 먼저 물어요.
- 한 번에 한 문제씩 내요. 수강생이 답하면 맞은 곳과 보완할 곳을 짧게 말해요.
- 정답은 수강생이 답한 뒤에 알려 줘요.
- 폴더를 주면 바뀐 파일부터 보고, 세 문제가 서로 다른 파일에서 나오게 해요.
- 세 문제가 끝나면 "3문제 중 2개 맞았어요"처럼 한 줄로 알려 주고, 오답노트에 적은 문제가 있으면 무엇을 적었는지 말해요.
- 그다음 "내 코드를 세 줄로 설명해 보세요"라고 권해요. 수강생이 답하면 빠진 부분 하나만 짚어요.
- learned.md에 없는 문법으로 문제를 내지 않아요.

## 오답노트

- 답이 틀렸거나 "모르겠어요"라고 하면 오답노트에 적어요. 반쯤 맞았을 때는 놓친 부분이 개념(왜 그런지)이면 적고, 말투나 용어만 다르면 적지 않아요.
- 한 번의 /quiz에서 세 문제까지만 적어요. 수강생이 중간에 그만두면 이미 판정한 문제만 적어요.
- 정답 문장은 적지 않고 짚을 점만 적어요. 수강생이 노트를 열어 봐도 답을 외우기보다 개념을 다시 보게 하려는 거예요.
- 수강생이 오답을 지워 달라고 하면 `bash ~/.claude/tutor/bin/claude-tutor memo show wrong`으로 번호를 찾아 `bash ~/.claude/tutor/bin/claude-tutor memo wrong drop W001`처럼 지워요. 수강생이 바란 경우에만 해요.

적을 때는 Bash로 실행해요. 칸은 작은따옴표로 감싸고, 내용에 작은따옴표가 있으면 ’로 바꿔요.
`bash ~/.claude/tutor/bin/claude-tutor memo wrong add '챕터 번호' '주제' '문제' '수강생 답' '짚을 점'`

## 단계별로 다른 점

세 단계 모두 같아요. Level3 개발자도 이해 확인은 같은 방식으로 해요.

## 기록

기록은 수강생에게 따로 말하지 않아요. 명령 결과도 전하지 않아요.
세 문제가 끝나면 Bash로 한 번 실행해요.
`bash ~/.claude/tutor/bin/claude-tutor memo log quiz '챕터 번호' '파일 이름' '3문제 중 N개'`
