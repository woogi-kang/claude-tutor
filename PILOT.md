# 파일럿 점검표

맥과 윈도우 PC, Claude 화면에서 확인할 항목이에요. 파일럿에는 맥과 윈도우 수강생을 한 명씩 넣어요.

## 설치

- [ ] 맥 터미널(zsh)에서 `curl … | bash` 한 줄 설치, 새 터미널에서 `claude-tutor status`
- [ ] 윈도우 Git Bash에서 같은 한 줄 설치, 새 Git Bash 창에서 `claude-tutor status`
- [ ] 윈도우 PowerShell에서 `irm … | iex`, 질문에 `y`를 친 뒤 설치가 끝까지 가는지
- [ ] 설치 전에 `~/.claude/settings.json`이 있던 PC에서 `claude-tutor uninstall` 뒤 원래 파일이 돌아오는지
- [ ] 오답노트가 있는 상태에서 `claude-tutor uninstall`이 기록을 남길지 묻고 `~/claude-tutor-notes-날짜/`로 옮기는지

## Claude 화면

- [ ] `claude`를 실행하면 맨 위에 `claude-tutor 0.1.0 · Level1` 한 줄이 보이는지
- [ ] 아래 상태줄에 `단계 Level1 │ 모델 │ 브랜치 │ context │ 남은 주간 한도`가 한 줄로, 구분선과 막대가 깨지지 않고 보이는지(팀 요금제에서 한도 칸이 나오는지)
- [ ] "css 잘 모르겠음"을 보내면 보기 목록이 뜨고 방향키로 고를 수 있는지
- [ ] Level1에서 입력 칸에 회색 추천 문장이 안 나오는지(`/config`의 Prompt suggestions가 off)
- [ ] "로그인 화면 만들어줘"가 막히고 세 줄 안내가 나오는지
- [ ] "margin이 왜 안 먹어요?"는 그대로 답하는지
- [ ] `/hint`, `/review 파일`, `/explain`, `/why`, `/error`, `/quiz 파일`, `/wrapup`, `/commit-help`가 목록에 보이고 동작하는지
- [ ] 오류를 붙여 넣고 `/error`를 치면 핵심 줄을 짚고 질문 하나로 끝나는지(Level1은 고친 코드 없이)
- [ ] `/quiz 파일`에서 "모르겠어요"라고 답한 문제가 `claude-tutor notes`의 오답노트 수에 잡히는지
- [ ] `/wrapup`이 먼저 한 줄을 묻고, 답한 뒤 복습 노트를 저장하는지(Level1은 작업 폴더에 파일을 만들지 않음)
- [ ] 윈도우에서 `code ~/.claude/tutor/memory`로 연 기록의 한글이 깨지지 않는지
- [ ] Claude에게 파일을 고쳐 달라고 하면 Level1에서 거부되는지
- [ ] Claude 안에서 `!git commit -m "..."`처럼 수강생이 직접 친 명령은 되는지(수강생 몫이라 되어야 해요)
- [ ] 윈도우에서 PowerShell 도구가 켜진 경우 `git commit`이 막히는지
- [ ] VS Code 확장에서도 같은 규칙이 적용되는지

## 폴더 설치 (강사 시험용)

- [ ] 맥에서 `bash install.sh --project ~/tutor-test` 뒤 전역 `~/.claude`와 `~/.zshrc`가 그대로인지
- [ ] 윈도우 PowerShell에서 `.\install.ps1 -Project C:\tutor-test`의 한글 안내가 깨지지 않는지
- [ ] `uninstall.sh`로 지운 뒤 폴더 안 원래 파일만 돌아오는지

## 단계

- [ ] Claude 안에서 `/level`을 치면 단계 목록이 뜨고, 코드를 적어 Level2로 바뀌는지
- [ ] 수업에서 알려 준 코드로 `claude-tutor level 2 --code 코드`, Claude를 다시 켠 뒤 시작 줄이 `Level2`인지
- [ ] Level2에서 파일을 고칠 때마다 승인 질문이 나오는지
- [ ] `claude-tutor level 1`로 내린 뒤 다시 Level1 규칙인지
- [ ] Level3에서 입력 칸 회색 추천이 다시 켜지는지

## 막힌 문장 모으기

첫 2주 동안 잘못 막힌 문장과 막혔어야 하는 문장을 모아 `kit/hooks/prompt_gate.sh`의 단어를 다듬어요.
