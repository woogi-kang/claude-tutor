# 시험 기준

키트를 고칠 때마다 아래 기준을 모두 통과해야 main에 합치고 릴리스해요. 시험은 맥, 윈도우, 리눅스 실제 머신(GitHub Actions `test.yml`)에서 같은 스크립트로 돌아요.

## 통과 기준

- 세 OS의 모든 시험이 실패 0이에요. 다시 돌려서 통과한 것은 통과로 치지 않아요.
- 지우기 뒤 `~/.claude`와 셸 설정 파일이 설치 전과 바이트까지 같아요. 짧은 명령 `claude-tutor`(`~/.local/bin`, PATH 줄)는 `tools/test_command.sh`에서만 만들고, 마지막 수업 폴더를 지우면 홈 폴더가 설치 전과 같아지는지 봐요. 다른 시험은 `CLAUDE_TUTOR_NO_COMMAND=1`로 돌려요.
- 상태줄 출력이 기준 파일(`tools/golden/`)과 색 코드까지 바이트로 같아요. 맥이나 윈도우에서 글자가 깨지면 여기서 걸려요.
- hook은 `settings.json`에 적힌 명령을 글자 그대로 실행해서 확인해요. 스크립트를 직접 부르는 시험만으로는 경로 문제를 못 잡아요.

## 시험하는 머신

| 머신 | 셸과 도구 | 왜 |
| --- | --- | --- |
| Linux (ubuntu-latest) | bash 5, GNU sed, grep | 기준 출력을 만드는 곳 |
| macOS (macos-latest) | `/bin/bash` 3.2, BSD sed, grep | 수강생 맥의 기본 bash. `$변수` 뒤 한글, `sed -E`, `\|` 같은 차이가 여기서 걸려요 |
| Windows (windows-latest) | Git Bash, `core.autocrlf=true`로 받은 파일 | 수강생 윈도우와 같은 조건. CRLF와 경로 차이가 여기서 걸려요 |
| Windows PowerShell 5.1 | `install.ps1` | BOM 없는 파일을 CP949로 읽는 옛 PowerShell |
| PowerShell 7 | `install.ps1` | 새 PowerShell |

## 기준표

| 번호 | 확인할 것 | 시험 | 머신 |
| --- | --- | --- | --- |
| A1 | 기본 설치는 지금 폴더: 홈에서는 막고, 하위 폴더 중복 설치를 막고, 전역 설정과 셸 설정은 그대로, 기본 모델 sonnet, 경로는 `~/폴더` 모양(띄어 쓴 HOME) | test_flow, test_ps1 | 세 OS |
| A2 | `--project` 폴더 설치와 시험용 `--global`: 파일 위치, settings가 Level1, 원래 파일 백업 | test_kit | 세 OS |
| A3 | 띄어쓰기와 한글이 든 HOME(`홍 길동`, `Kim 홍길동`)에 설치하고 지우기 | test_platform, test_ps1 | 세 OS, PowerShell 둘 |
| A4 | 한글 이름 폴더에 폴더 설치 | test_platform, test_ps1 | 세 OS, PowerShell 둘 |
| A5 | 띄어 쓴 폴더는 아무것도 만들지 않고 거부 | test_kit, test_ps1 | 세 OS, PowerShell 둘 |
| A6 | 묻는 창에서 답이 없으면 아무것도 바꾸지 않음 | test_flow | 세 OS |
| A7 | 릴리스 압축 파일과 체크섬, 압축 안에 단계 코드 없음 | test_flow | 세 OS |
| B1 | 지운 뒤 설치 전과 바이트까지 같음(전역, 처음부터 빈 HOME, 띄어 쓴 HOME) | test_flow, test_platform | 세 OS |
| B2 | 폴더 지우기는 다른 파일을 남기고 전역 설치를 건드리지 않음 | test_kit | 세 OS |
| C1 | 업데이트: 같은 폴더에서 같은 줄을 다시 실행, 단계와 공부 기록 유지, 시작 줄에 그 한 줄 안내, 폴더마다 따로인 단계 | test_flow | 세 OS |
| D1 | 단계: 코드 확인, 내리기는 코드 없이, `--skill`은 틀려도 0으로 끝남, settings 변조 감지 | test_kit, test_flow | 세 OS |
| E1 | hook 우회 108가지 | probe_hooks | 세 OS |
| E2 | 로케일이 C여도 같은 결과 | probe_hooks(LC_ALL=C), test_platform | 세 OS |
| E3 | 입력에 CRLF가 섞여도 같은 결과 | test_platform | 세 OS |
| E4 | settings.json 명령을 그대로 실행(Git Bash `bash -c`, PowerShell에서 Git Bash로) | test_platform, test_ps1 | 세 OS, PowerShell 둘 |
| F1 | 상태줄이 기준 파일과 바이트로 같음(기본, 주간 한도, 실제 2.1.334 입력, 빈 입력, 빨간색) | test_platform | 세 OS |
| F2 | 상태줄 한 줄, 비용 없음, 70% 넘으면 compact 안내 | test_kit | 세 OS |
| G1 | 스킬 머리말(시작과 끝, name이 폴더 이름, description) | test_platform | 세 OS |
| G2 | 단계별 입력 추천 설정, JSON 문법 | test_kit | 세 OS |
| H1 | 모든 스크립트 `bash -n` 문법 | test_platform | 세 OS |
| H2 | 키트 파일 줄 끝이 LF(윈도우에서 받아도) | test_platform, `.gitattributes` | 세 OS |
| H3 | `$변수` 바로 뒤에 한글이나 기호 없음(맥 bash 3.2 깨짐) | test_kit | 세 OS |
| H4 | install.ps1이 ASCII 전용이고 최신 | test_kit | 세 OS |
| I1 | install.ps1 한국어 안내가 깨지지 않음 | test_ps1 | PowerShell 둘 |
| J1 | 실제 Claude Code: 폴더를 믿는 창, `/level` 고르기, 상태줄, 차단 | tmux로 직접, `instructor/selftest.sh` | 리눅스. 맥과 윈도우 실기기는 강사용 점검 |
| J2 | 스킬의 `!명령`과 `allowed-tools`에 `$HOME` 같은 변수 없음(있으면 Claude Code가 "requires approval"로 막아요) | test_kit | 세 OS |
| L1 | 공부 기록: memo 쓰기와 읽기, 칸 자르기(LC_ALL=C 포함), 비밀값 가림, 90일 정리, 오답 번호, 복습 노트 이어 붙이기, 업데이트와 다시 설치에도 그대로, 지울 때 홈으로 옮기기 | test_kit | 세 OS |
| L2 | bash_guard: memo 정해진 모양만 통과, 키트 지우기·집중 끄기·기록 지우기·단계 올리기는 Claude가 못 함 | test_kit | 세 OS |
| L3 | 폴더 설치: 모든 학습 명령이 폴더 경로를 부름, `.claude/.gitignore`, 기록은 폴더 안에 남김 | test_kit | 세 OS |
| L4 | 실제 Claude Code: `/explain` `/error` 기록, `/quiz` 오답 적기, `/wrapup` Level1(작업 폴더 파일 없음)·Level3(사본 만듦) | `claude -p --continue`로 직접, selftest | 리눅스, 강사용 점검 |
| L5 | 그림 설명: `viz`가 화면 틀에 글만 넣음(HTML은 글자로), 최근 30개, 넘긴 날짜 세기와 시작 안내, bash_guard는 viz 정해진 모양만 통과 | test_kit | 세 OS |
| K1 | 강사용 점검이 실제 HOME에 설치했다가 바이트까지 되돌림 | `selftest.sh --no-live`, `selftest.ps1 -NoLive` | 세 OS, PowerShell 5.1 |

## 돌리는 법

```bash
bash tools/probe_hooks.sh
bash tools/test_platform.sh
bash tools/test_kit.sh
bash tools/test_flow.sh
```

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\test_ps1.ps1
pwsh -NoProfile -File tools\test_ps1.ps1
```

상태줄 모양을 일부러 바꿨으면 리눅스에서 `bash tools/test_platform.sh --golden`으로 기준 파일을 다시 만들고 같이 커밋해요.

## 강사용 점검

강사가 실제 PC에서 위 시험 전체와 실제 Claude Code 확인을 한 번에 돌려요. 내 `~/.claude`에 깔았다가 원래대로 되돌려요. 명령과 순서는 [instructor/README.md](../instructor/README.md)에 있어요.

| 단계 | 하는 일 |
| --- | --- |
| 1 | 키트가 건드리는 파일만 백업(`~/.claude-tutor-selftest-backup-날짜`) |
| 2 | 가짜 홈에서 probe_hooks(두 번), test_platform, test_kit, test_flow. PowerShell에서 실행하면 test_ps1도 |
| 3 | 홈 아래 임시 수업 폴더에 실제 설치, settings.json의 hook과 상태줄 명령을 글자 그대로 실행, 같은 줄 다시 실행으로 업데이트, 그 폴더만 신뢰 기록을 더하고 Haiku로 claude -p 시험 |
| 4 | `claude -p`: 스킬 6개와 말투 설정을 읽는지, 만들어줘 차단, 셸로 파일 고치기 차단, 새 파일 차단, 커밋 차단, `/level 2 SELFTEST2`, 틀린 코드, `/level 1` |
| 5 | `--screen`이면 `instructor/checks.txt` 화면 점검 |
| 6 | 키트 제거, 백업 복원, 설치 전 해시와 비교. 같으면 백업과 받은 파일 삭제, 다르면 백업을 남기고 실패 |

시험용 단계 코드 `SELFTEST2`는 설치한 `gates.txt`에만 넣고 되돌릴 때 같이 사라져요.

## 시험으로 못 잡는 것

- 실제 맥과 윈도우의 Claude Code 화면(폴더를 믿는 창, 상태줄 글꼴, 고르기 창)은 CI에서 Claude Code에 로그인할 수 없어서 강사용 점검의 `--screen`이나 PILOT.md 순서대로 사람이 봐요.
- `irm ... | iex`로 받는 설치는 릴리스에 올라간 파일을 받아서, 릴리스 뒤에 한 번 직접 확인해요.
