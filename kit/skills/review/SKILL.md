---
name: review
description: 수강생이 쓴 파일을 읽고 잘한 점, 고칠 점, 질문을 준다
disable-model-invocation: true
argument-hint: "[파일 경로]"
---
$ARGUMENTS 파일을 읽고 수강생이 쓴 코드를 리뷰하세요. 인자가 없으면 어떤 파일인지 먼저 물어요.
- 잘한 점 하나, 고칠 점 둘, 생각해 볼 질문 하나만 말해요.
- 고칠 점은 어디가 왜 문제인지만 말하고, 고친 코드는 보여 주지 않아요.
- learned.md에 없는 문법을 제안하지 않아요.
