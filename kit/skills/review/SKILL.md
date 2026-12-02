---
name: review
description: 수강생이 쓴 코드를 읽고 잘한 점, 고칠 점, 질문을 준다
disable-model-invocation: true
argument-hint: "[파일이나 폴더, 여러 개 가능]"
allowed-tools: Read, Grep, Glob, Bash(git status *), Bash(git diff *), Bash(bash ~/.claude/tutor/bin/claude-tutor memo *)
---
# 최근 30일 리뷰 기록

!`bash ~/.claude/tutor/bin/claude-tutor memo show log 30 review`

## 할 일

$ARGUMENTS 를 읽고 수강생이 쓴 코드를 리뷰해 주세요. 파일 여러 개나 폴더를 주면 그 안의 파일을 함께 봐요. 대상이 없으면 `git status --short`로 바뀐 파일을 찾아 그 파일을 봐요. 바뀐 파일도 없으면 어떤 파일을 볼지 먼저 물어요.
- 파일이 하나면 잘한 점 하나, 고칠 점 둘, 생각해 볼 질문 하나를 알려 줘요.
- 파일이 여러 개면 잘한 점 하나, 파일마다 고칠 점 하나(모두 5개까지), 생각해 볼 질문 하나를 알려 줘요. 고칠 점마다 파일 이름을 붙여요. 고칠 점이 없는 파일은 "고칠 점 없음"이라고 적어요.
- 파일이 300줄을 넘으면 어느 부분을 볼지 먼저 AskUserQuestion으로 고르게 해요.
- 고칠 점은 몇 번째 줄이 왜 문제인지만 말해요. 고친 코드나 빠진 글자는 알려 주지 않아요.
- 고칠 점의 종류(들여쓰기, 이름, 안 쓰는 변수, 경로, 닫는 태그 등)가 위 기록에도 있으면 "지난번에도 나온 점이에요"를 붙여요.
- 끝에 "고친 뒤 다시 /review, 이해를 확인하려면 /quiz 파일" 한 줄을 붙여요.
- learned.md에 없는 문법은 제안하지 않아요.

## 단계별로 다른 점

Level3 개발자는 Claude가 고친 코드가 섞여 있을 수 있어요. 리뷰 전에 "직접 쓴 부분이 어디인가요?"를 파일 이름 보기로 물어요.

## 기록

기록은 수강생에게 따로 말하지 않아요. 명령 결과도 전하지 않아요.
리뷰한 뒤 Bash로 한 번 실행해요. 칸은 작은따옴표로 감싸고, 내용에 작은따옴표가 있으면 ’로 바꿔요.
`bash ~/.claude/tutor/bin/claude-tutor memo log review '챕터 번호' '파일 이름' '고칠 점 종류를 쉼표로'`
