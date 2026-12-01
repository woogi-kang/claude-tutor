# 파일럿 점검표

리눅스에서 `bash tools/test_kit.sh --live`로 73개를 확인했어요. 아래는 실제 맥, 윈도우 PC와 Claude 화면에서만 볼 수 있는 것이에요. 맥 한 명, 윈도우 한 명은 꼭 넣어요.

## 설치

- [ ] 맥 터미널(zsh)에서 `curl … | bash` 한 줄 설치, 새 터미널에서 `claude-tutor status`
- [ ] 윈도우 Git Bash에서 같은 한 줄 설치, 새 Git Bash 창에서 `claude-tutor status`
- [ ] 윈도우 PowerShell에서 `irm … | iex`, 질문에 `y`를 친 뒤 설치가 끝까지 가는지
- [ ] 설치 전에 `~/.claude/settings.json`이 있던 PC에서 `claude-tutor uninstall` 뒤 원래 파일이 돌아오는지

## Claude 화면

- [ ] `claude`를 켜면 맨 위에 `claude-tutor 2026.12.1 · Level1` 한 줄이 보이는지
- [ ] 아래 상태줄에 `Level1 · 모델 · 브랜치 · ctx · 5h · 7d`가 보이는지(팀 요금제에서 5h, 7d 칸이 나오는지)
- [ ] "로그인 화면 만들어줘"가 막히고 세 줄 안내가 나오는지
- [ ] "margin이 왜 안 먹어요?"는 그대로 답하는지
- [ ] `/hint`, `/review 파일`, `/explain`, `/quiz 파일`, `/commit-help`가 목록에 보이고 동작하는지
- [ ] Claude에게 파일을 고쳐 달라고 하면 Level1에서 거부되는지
- [ ] Claude 안에서 `!git commit -m "..."`처럼 수강생이 직접 친 명령은 되는지(수강생 몫이라 되어야 해요)
- [ ] 윈도우에서 PowerShell 도구가 켜진 경우 `git commit`이 막히는지
- [ ] VS Code 확장에서도 같은 규칙이 적용되는지

## 단계

- [ ] 수업에서 알려 준 코드로 `claude-tutor level 2 --code 코드`, Claude를 다시 켠 뒤 시작 줄이 `Level2`인지
- [ ] Level2에서 파일을 고칠 때마다 승인 질문이 나오는지
- [ ] `claude-tutor level 1`로 내린 뒤 다시 Level1 규칙인지

## 막힌 문장 모으기

첫 2주 동안 잘못 막힌 문장과 막혔어야 하는 문장을 모아 `kit/hooks/prompt_gate.sh`의 단어를 다듬어요.
