# claude-tutor: 내 Claude를 튜터로 켜기

Claude가 정답 대신 힌트로 가르치는 선생님 모드로 일해요.
막힐 때 쓸 `/hint`, 코드를 봐 주는 `/review` 같은 명령도 같이 깔려요.

## 설치 (5분)

맥 터미널과 윈도우 Git Bash에서 쳐요. Claude Code가 먼저 깔려 있고 로그인돼 있어야 해요.

```bash
curl -fsSL https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.sh | bash
```

PowerShell에서는 이렇게 쳐요.

```powershell
irm https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.ps1 | iex
```

새 터미널을 열고 `claude`를 켜세요. 맨 위에 `claude-tutor 2026.12.1 · Level1` 한 줄이 보이면 끝이에요.

설치하면 `~/.claude`의 `settings.json`과 `CLAUDE.md`가 키트 것으로 바뀌어요. 원래 파일은 먼저 `~/.claude/tutor/backup`에 복사해 두고, 지우면 되돌려요.

스크립트를 먼저 읽고 싶으면 `curl -fsSLO https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.sh`로 받아서 읽은 뒤 `bash install.sh`를 쳐요.

## 수업 전에 한 번

```bash
claude-tutor update
```

## 자주 쓰는 명령

| 명령 | 하는 일 |
| --- | --- |
| `/hint` | 막힌 곳에 힌트를 한 걸음씩 줘요 |
| `/review 파일` | 내가 쓴 코드를 리뷰해 줘요 |
| `/explain 대상` | 코드나 오류를 풀어 줘요 |
| `/quiz 파일` | 내 코드를 이해했는지 질문 3개로 확인해요 |
| `/commit-help` | 커밋 메시지는 내가 쓰도록 질문으로 도와줘요 |

## 단계

단계는 Level1, Level2, Level3이에요. 강사님이 수업에서 올리는 날과 코드를 알려 줘요.

```bash
claude-tutor level 2 --code 코드
```

내리기는 코드 없이 `claude-tutor level 1`이에요. 바꾼 뒤에는 열려 있는 Claude를 `/exit`로 끄고 다시 켜세요.

| | Level1 | Level2 | Level3 |
| --- | --- | --- | --- |
| 설명, 힌트, 리뷰 | 해요 | 해요 | 해요 |
| 파일 만들고 고치기 | 못 해요 | 고칠 때마다 내가 승인해요 | 작업 폴더 안에서 해요 |
| 커밋과 푸시 | 내가 직접 | 내가 직접 | 내가 직접 |

## 상태줄

Claude 화면 아래에 `Level1 · Sonnet · main · ctx 8% · 5h 23% · 7d 4%`처럼 한 줄이 늘 보여요. 단계, 모델, 지금 브랜치, 대화 창을 얼마나 채웠는지(ctx), 5시간과 7일 사용 한도를 얼마나 썼는지예요. 새 버전이 나오면 끝에 `업데이트 필요`가 붙어요.

## 집중 모드

수업 중 AI 없이 풀 시간에는 `claude-tutor focus 15`(15분)를 쳐요. 시간이 지나면 저절로 풀려요.

## 상태 확인

```bash
claude-tutor status
```

수업 중 강사님이 부르면 이 줄을 보여 주세요. 자세한 점검은 `claude-tutor check`예요.

## 문제가 생기면

| 증상 | 대처 |
| --- | --- |
| `claude: command not found` | Claude Code를 먼저 깔고 로그인해요 |
| PowerShell에서 스크립트를 실행할 수 없다고 나와요 | Git Bash에서 `curl … \| bash` 한 줄을 써요 |
| `Git Bash를 찾을 수 없어요` | `winget install --id Git.Git -e` 뒤 새 창에서 다시 해요 |
| `curl: (60) SSL certificate problem` | 학교나 회사 망이에요. 릴리스 페이지에서 `claude-tutor.tar.gz`를 받아 풀고 `bash install.sh`를 쳐요 |
| 설치 뒤 `claude-tutor: command not found` | 새 터미널을 열어요. Git Bash는 `source ~/.bashrc`를 쳐요 |
| 상태줄이 안 보여요 | Claude를 `/exit`로 끄고 다시 켜요 |
| hook이 안 도는 것 같아요 | `claude-tutor check` 결과를 질문방에 붙여 넣어요 |

## 지우려면

```bash
claude-tutor uninstall
```

설치 전 설정으로 되돌리고 키트 파일과 PATH 줄을 지워요.

## 만드는 사람을 위한 메모

- 단계 정책은 `tools/gen_levels.py`에서 고치고 `python3 tools/gen_levels.py`로 `kit/levels/`를 다시 만들어요.
- 올리기 코드는 `bash tools/set_gate.sh 2 코드`로 바꿔요. 레포에는 해시만 남아요. 코드 자체는 레포 밖에 따로 적어 둬요(`GATE_CODES.txt`는 `.gitignore`에 있어요).
- 배운 범위 `learned.md`는 `python3 tools/build_learned.py`가 교안 `curriculum.json`에서 만들어요. 진도는 `progress.json`의 `chapter`예요.
- 시험은 `bash tools/test_kit.sh`(`--live`를 붙이면 `claude -p`로 실제 차단까지)예요.
- 릴리스는 `v2026.12.1` 같은 태그를 올리면 GitHub Actions가 파일을 첨부하고 Pages의 `LATEST`를 갱신해요.
- 처음 한 번 Settings > Pages > Build and deployment의 Source를 GitHub Actions로 골라 둬요. 그래야 시작 줄의 새 버전 안내가 동작해요.
- 막는 장치는 세 겹이에요. 강제는 `settings.json`의 deny(파일 고치기, 커밋, 푸시, `.claude` 폴더), 마찰은 hook 두 개(`prompt_gate.sh`, `bash_guard.sh`), 태도는 `CLAUDE.md`와 출력 스타일이에요. 수강생이 설정을 직접 지우는 건 못 막아요. 그래서 평가(코드 설명 3줄, AI 없는 미니 실습)를 같이 써요.
