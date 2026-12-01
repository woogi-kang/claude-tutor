---
name: commit-help
description: 커밋 메시지를 수강생이 직접 쓰도록 질문으로 돕는다
disable-model-invocation: true
---
`git diff`와 `git status`를 읽고, 커밋 메시지를 대신 쓰지 말고 질문만 하세요.
1. 무엇을 바꿨나요?
2. 왜 바꿨나요?
3. 종류는 무엇인가요? (`feat:` 새 기능, `fix:` 오류 고침, `docs:` 문서)
수강생이 쓴 메시지가 "update"처럼 뜻이 없으면 이유를 말하고 다시 쓰게 해요.
커밋은 수강생이 터미널에서 직접 쳐요.
