# 강사와 매니저용 안내

강사와 매니저가 알아 둘 내용을 모았습니다. 학습자용 안내는 [README](../README.md)에 있습니다.

수업 전에는 자기 PC에서 키트 전체를 점검합니다. 학습자와 같은 방법으로 홈 아래 임시 수업 폴더에 들어가 키트를 설치하고, hook과 상태줄, 학습 명령, `/level`, 업데이트를 확인한 뒤 그 폴더를 지웁니다. 전역 `~/.claude`와 셸 설정이 처음과 바이트까지 같은지도 확인합니다. 셀프 테스트는 짧은 명령을 만들지 않고 돌립니다(짧은 명령은 `tools/test_command.sh`가 시험합니다).

| 항목 | 내용 |
| --- | --- |
| 걸리는 시간 | 5분 안팎. 화면 점검까지 하면 15분 안팎 |
| 바뀌는 곳 | 시험하는 동안만 임시 폴더 `~/claude-tutor-selftest-날짜-시각`과 `~/.claude.json`의 그 폴더 신뢰 기록. 끝나면 둘 다 지움 |
| 사용량 | 실제 Claude Code에 Haiku 모델로 짧은 질문을 10번쯤 보냄 |
| 결과 | 홈 폴더의 `claude-tutor-selftest-날짜-시각.txt` |

## 목차

1. [준비](#준비)
2. [실행](#실행)
3. [진행 순서](#진행-순서)
4. [화면 점검](#화면-점검)
5. [결과 파일 읽기](#결과-파일-읽기)
6. [되돌리기](#되돌리기)
7. [다른 폴더에 설치하기](#다른-폴더에-설치하기)
8. [키트 구조와 동작 방식](#키트-구조와-동작-방식)
9. [자주 묻는 것](#자주-묻는-것)

## 준비

1. Claude Code를 설치하고 로그인합니다. 아래 두 명령으로 확인할 수 있습니다.

   ```bash
   claude --version
   claude auth status
   ```

   `claude auth status` 결과에 `"loggedIn": true`가 보이면 준비된 상태입니다.

   Claude Code가 없다면 맥은 `brew install --cask claude-code`, 윈도우는 `winget install --id Anthropic.ClaudeCode -e`로 설치하고 `claude`를 실행해 로그인합니다. 학습자용 설치 스크립트는 이 설치를 직접 물어보고 진행합니다.
2. 맥은 기본 터미널을 씁니다. Windows는 Git이 설치되어 있어야 합니다. Git이 없다면 `winget install --id Git.Git -e`로 설치합니다.
3. 켜 둔 Claude Code 창을 모두 닫습니다. 시험 중에 `~/.claude.json`에 신뢰 기록을 더했다가 지우는데, 다른 창도 같은 파일에 씁니다.

Claude Code가 없거나 로그인이 안 되어 있어도 점검은 실행됩니다. 이 경우 실제 Claude 확인과 화면 점검은 빼고, 자동 시험과 설치, 되돌리기만 합니다. 결과 파일 맨 아래에 그 이유가 적힙니다.

## 실행

맥 터미널이나 Windows Git Bash에서 실행합니다.

```bash
curl -fsSL https://raw.githubusercontent.com/woogi-kang/claude-tutor/main/instructor/selftest.sh | bash
```

Windows PowerShell에서 실행합니다. PowerShell 버전은 `install.ps1` 시험을 더 하고, 나머지 단계는 Git Bash에 맡깁니다.

```powershell
irm https://raw.githubusercontent.com/woogi-kang/claude-tutor/main/instructor/selftest.ps1 | iex
```

실행하면 `Continue? [y/N]`가 나옵니다. `y`를 입력하면 시작합니다. 이어서 화면 점검까지 할지 묻습니다. 처음 시험할 때는 `y`를 권장합니다.

### 옵션

옵션을 주려면 키트 폴더를 내려받아 그 안에서 실행합니다.

```bash
bash instructor/selftest.sh --screen
```

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File instructor\selftest.ps1 -Screen
```

| Git Bash, 맥 | PowerShell | 하는 일 |
| --- | --- | --- |
| `--screen` | `-Screen` | 묻지 않고 화면 점검까지 진행 |
| `--no-live` | `-NoLive` | 실제 Claude 확인을 건너뜀. 사용량이 들지 않음 |
| `--yes` | `-Yes` | 확인 질문 없이 진행. 화면 점검은 하지 않음 |

## 진행 순서

```mermaid
flowchart TD
    A["실행"] --> B{"Claude Code 설치와<br/>로그인 확인"}
    B -->|"없음, 로그아웃"| B2["실제 Claude 확인과<br/>화면 점검은 건너뜀"]
    B -->|정상| C
    B2 --> C["[1] 지금 설정 백업"]
    C --> D["[2] 가짜 홈에서 자동 시험<br/>hook 우회, 플랫폼, 설치부터 제거까지"]
    D --> E["[3] 임시 수업 폴더에 설치<br/>hook, 시작 줄, 상태줄, 업데이트 확인"]
    E --> F{"Claude 확인을 하나요?"}
    F -->|예| G["실제 Claude Code(Haiku)로<br/>차단, 스킬, /level 확인"]
    F -->|아니요| H
    G --> H{"화면 점검을 하나요?"}
    H -->|예| I["[4] 새 창에서 직접 확인<br/>y, n, s로 답하기"]
    H -->|아니요| J
    I --> J["[5] 키트 제거, 임시 폴더 삭제"]
    J --> K{"~/.claude가 시작 전과<br/>바이트까지 같은가요?"}
    K -->|같음| L["받은 파일과 백업 삭제"]
    K -->|다름| M["백업을 남기고 실패로 기록"]
    L --> N["결과 파일 저장"]
    M --> N
```

| 단계 | 하는 일 |
| --- | --- |
| [1] 백업 | 키트가 건드리면 안 되는 파일을 홈 폴더의 `.claude-tutor-selftest-backup-날짜-시각`에 복사해 둡니다. 대상은 `~/.claude`의 `settings.json`, `CLAUDE.md`, `output-styles/tutor.md`, `tutor/`, 학습 명령 9개 폴더, 그리고 셸 설정 `.zshrc`, `.bashrc`, `.bash_profile`, `.profile`입니다 |
| [2] 자동 시험 | 키트를 임시 폴더에 내려받아, 실제 홈이 아닌 가짜 홈에서 시험 다섯 묶음을 돌립니다. hook 우회 시험(일반, `LC_ALL=C`), 맥과 Windows 차이, 키트 파일 검사, 설치부터 업데이트와 제거까지의 흐름입니다. 2~5분 걸립니다 |
| [2-1] PowerShell | PowerShell로 실행했을 때만 나옵니다. Windows PowerShell 5.1과 PowerShell 7에서 `install.ps1`을 시험한 결과입니다 |
| [3] 실제 설치 | 홈 아래 임시 폴더 `~/claude-tutor-selftest-날짜-시각`으로 들어가 학습자와 같은 명령으로 설치합니다. 전역 설정이 그대로인지, 기본 모델이 sonnet인지, 시작 줄, 상태줄, 요청 hook, 명령 hook이 동작하는지, 같은 명령을 다시 실행하면 단계를 지킨 채 업데이트되는지 확인합니다. 이어서 그 폴더를 신뢰한 상태로 실제 Claude Code에 Haiku 모델로 질문을 보내 스킬 9개 인식, 말투 설정, "만들어줘" 차단, 파일 수정과 커밋 차단, `/level` 올리고 내리기, 공부 기록 저장을 확인합니다. 1~3분 걸립니다 |
| [4] 화면 점검 | 고른 경우에만 진행합니다. 아래 [화면 점검](#화면-점검)을 참고하십시오 |
| [5] 되돌리기 | 폴더에서 키트를 지우고 임시 폴더와 신뢰 기록을 지운 뒤, `~/.claude`와 셸 설정을 시작 전과 바이트 단위로 비교합니다 |

시험용 단계 코드는 `SELFTEST2`입니다. 수업에서 쓰는 실제 코드는 몰라도 됩니다. 이 코드는 시험하는 동안에만 있고 되돌릴 때 함께 사라집니다.

## 화면 점검

자동 시험으로는 볼 수 없는 실제 화면을 사람이 직접 확인하는 단계입니다.

1. 점검 화면에 시험 폴더 경로와 함께 `cd "폴더" && claude` 명령이 나옵니다. 새 터미널 창을 열고 이 명령을 실행합니다.
2. 폴더를 신뢰하는지 물으면 Yes를 고릅니다.
3. 점검 화면이 할 일과 확인할 것을 하나씩 보여 줍니다. 새 창에서 해 보고 점검 화면에 답합니다.

   | 입력 | 뜻 |
   | --- | --- |
   | `y` | 됨 |
   | `n` | 안 됨. 무엇이 보였는지 한 줄 메모를 남길 수 있음 |
   | `s` | 건너뜀 |

4. 끝나면 새 창의 Claude를 `/exit`로 종료하고, 점검 화면에서 Enter를 누릅니다. 그러면 되돌리기가 시작됩니다.

점검 항목은 17개이고 [checks.txt](checks.txt)에 있습니다. 시작 줄과 상태줄 모양, 보기 목록, "만들어줘" 차단, `/level` 바꾸기, `/error`, `/quiz` 오답노트, `/wrapup`, 공부 기록 보기를 확인합니다. `/level` 코드를 물으면 `SELFTEST2`를 적습니다.

## 결과 파일 읽기

결과는 화면에도 나오고, 홈 폴더의 `claude-tutor-selftest-날짜-시각.txt`에도 같은 내용이 저장됩니다. 이 파일은 지워지지 않습니다. Windows 콘솔에서 한글이 깨지지 않도록 점검 메시지는 영어로 나옵니다.

```
claude-tutor instructor self-test
Date: 2026-12-02 14:05 | PC: mac 24.1.0 | bash 3.2.57(1)-release
Claude Code: 2.1.334 (Claude Code)

[1] Backed up current settings: /Users/me/.claude-tutor-selftest-backup-20261202-140501
[2] Automatic tests in a fake home (2-5 min)
  PASS  hook bypass tests (108 bypass cases, 0 failed)
  ...
[3] Folder install on this PC: /Users/me/claude-tutor-selftest-20261202-140501
  PASS  folder install
  PASS  ~/.claude and shell settings untouched by install
  ...
[5] Restore
  PASS  ~/.claude and shell settings identical to before, byte for byte
  Removed downloaded files and the backup.

Result: all passed (40).
```

위 예시는 형식을 보여 주기 위한 것입니다. 실제 개수와 버전은 PC마다 다릅니다.

| 표시 | 뜻 | 할 일 |
| --- | --- | --- |
| `PASS` | 확인한 대로 동작함 | 없음 |
| `FAIL` | 기대와 다르게 동작함. 자동 시험이면 아래에 실패한 줄이 들여 쓰여 붙음 | 결과 파일을 키트 관리자에게 보냄 |
| `SKIP` | 조건이 맞지 않아 시험하지 않음. 예: PowerShell 7이 없음, Claude Code가 없거나 로그인 안 됨 | 필요하면 조건을 갖추고 다시 실행 |

화면 점검 항목은 `OK`(됨), `NG`(안 됨), `SKIP`(건너뜀)으로 기록됩니다. 맨 아래 `Result:` 줄로 전체 결과를 판단합니다.

| 결론 줄 | 뜻 |
| --- | --- |
| `Result: all passed (N).` | 모든 시험이 통과했습니다 |
| `Result: all tests that ran passed (N). Real Claude checks were skipped (이유).` | Claude Code가 없거나 로그인이 안 되어 실제 Claude 확인을 건너뛰었습니다 |
| `Result: N passed, M failed. ...` | 실패가 있습니다. 결과 파일을 보내 주십시오 |

실패가 하나라도 있으면 스크립트는 종료 코드 1로 끝납니다.

## 되돌리기

점검은 시작할 때의 상태로 돌아가는 것을 전제로 만들었습니다.

- 정상 종료, 실패, `Ctrl+C` 중단 모두 되돌리기를 실행합니다.
- 시험 폴더는 시험할 때마다 새로 만들므로, 이미 다른 폴더에 깔아 둔 키트와 공부 기록은 건드리지 않습니다.
- 시험 폴더, `~/.claude.json`의 그 폴더 항목, `claude -p`가 남긴 대화 기록은 지웁니다. `~/.claude.json`은 다시 쓰면서 들여쓰기와 키 순서가 바뀔 수 있지만 값은 그대로입니다.
- 끝난 뒤 백업 대상 파일을 하나씩 해시로 비교합니다. 시작 전과 모두 같을 때만 백업을 지웁니다.

비교 결과가 다르면 `FAIL  differs from before`가 기록되고, 어떤 파일이 다른지 결과 파일에 함께 적힙니다. 이때 백업 폴더 `~/.claude-tutor-selftest-backup-날짜-시각`은 지우지 않고 남깁니다. 백업 폴더 안의 파일은 홈 폴더 기준 경로 그대로 들어 있습니다. 예를 들어 `백업폴더/.claude/settings.json`을 `~/.claude/settings.json`으로 복사하면 원래 파일이 돌아옵니다. 직접 복사하기 전에 결과 파일을 먼저 보내 주십시오.

## 다른 폴더에 설치하기

학습자용 설치 명령은 실행한 폴더에 설치합니다. 내려받은 키트 폴더에서 `--project`를 주면 다른 폴더를 지정할 수 있습니다. 학습자 화면을 미리 써 볼 때 씁니다.

```bash
bash install.sh --project ~/tutor-test
```

- 키트 파일은 `~/tutor-test/.claude/` 안에만 생깁니다. 전역 `~/.claude`는 고치지 않습니다. 짧은 명령 `claude-tutor`는 따로 생깁니다(아래 "짧은 명령 claude-tutor").
- 폴더가 홈 아래에 있으면 설정 파일 안의 경로를 `~/tutor-test/.claude/...` 모양으로 적습니다. 그래서 Windows 사용자 이름에 띄어쓰기가 있어도(`C:\Users\Kim Minsu`) 설치됩니다. 홈 다음부터의 폴더 이름에 띄어쓰기가 있으면 설치하지 않습니다.
- 홈 폴더 자체, `~/.claude` 안, 이미 키트가 깔린 폴더의 하위 폴더에는 설치하지 않습니다.
- 그 폴더에서 `claude`를 처음 실행하면 폴더를 신뢰할지 묻는 창이 뜹니다. 신뢰해야 폴더 설정의 허용 목록이 적용되어 `/level`과 공부 기록이 동작합니다.
- 설정은 `claude`를 켠 폴더 기준입니다. 하위 폴더에서 켜면 스킬은 보여도 말투, hook, 상태줄이 빠집니다(Claude Code 2.1.334에서 확인).
- 전역 `~/.claude/CLAUDE.md`와 전역 설정도 함께 읽히므로 튜터 규칙과 섞일 수 있습니다. 모델은 폴더 설정의 `"model": "sonnet"`이 앞섭니다.
- 키트 명령은 `bash ~/tutor-test/.claude/tutor/bin/claude-tutor status`처럼 경로를 적어 실행합니다. 그 폴더 설정만 바뀝니다.
- 지울 때는 `bash ~/tutor-test/.claude/tutor/uninstall.sh`를 실행합니다. 폴더 안 원래 파일은 되돌립니다.

Windows PowerShell에서는 내려받은 키트 폴더에서 아래처럼 실행합니다. 실제 설치는 Git Bash가 합니다.

```powershell
.\install.ps1 -Project C:\tutor-test
```

npm 패키지로도 같은 일을 하도록 만들어 두었지만, 지금은 안내하지 않습니다. 수강생은 설치 한 줄을 씁니다. 실행한 폴더가 아닌 곳에 설치하려면 `--project`를 붙입니다.

```bash
npx claude-tutor@latest init --project ~/tutor-test
```

예전 방식인 전역 설치(`--global`)는 시험용으로만 남아 있고 안내하지 않습니다.

스크립트 내용을 먼저 확인하려면 내려받아 읽어 본 뒤 수업 폴더에서 실행합니다.

```bash
curl -fsSLO https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.sh
bash install.sh
```

## 짧은 명령 claude-tutor

설치 한 줄(`curl`, `irm`)은 묻지 않고 `~/.local/bin/claude-tutor`를 만듭니다. 수업 폴더나 그 아래 폴더에서 `claude-tutor update`, `claude-tutor level 2 코드`처럼 씁니다. 이 명령은 지금 폴더에서 위로 올라가며 `.claude/tutor/VERSION`이 있는 수업 폴더를 찾아 그 폴더의 키트 명령을 실행합니다. `update`는 최신 릴리스의 `install.sh`를 받아 실행하므로 명령 파일도 함께 새것이 됩니다.

| 항목 | 내용 |
| --- | --- |
| 명령 파일 | `~/.local/bin/claude-tutor`(bash 스크립트, 원본은 `kit/bin/claude-tutor-command`). Windows는 PowerShell과 cmd용 `claude-tutor.cmd`가 하나 더 생기고 Git Bash로 같은 스크립트를 실행합니다 |
| PATH | `~/.local/bin`이 이미 PATH에 있으면 아무것도 고치지 않습니다(Claude Code 설치 프로그램이 넣어 두는 경우가 많습니다). 없으면 맥과 리눅스는 `~/.zshrc`(zsh)나 `~/.bashrc`에 표시 줄로 감싼 한 줄을, Windows는 사용자 PATH에 그 폴더를 더합니다. 새 터미널부터 잡힙니다 |
| 여러 수업 폴더 | 명령은 하나를 같이 씁니다. 설치한 폴더 목록은 `~/.local/share/claude-tutor/folders`에 둡니다 |
| 지우기 | 마지막 수업 폴더를 지울 때 명령 파일, 더한 PATH 줄, 만든 폴더까지 거둬서 홈 폴더를 설치 전과 같게 되돌립니다 |
| 같은 이름 | 남이 만든 `~/.local/bin/claude-tutor`가 있으면 건드리지 않고 안내만 합니다 |
| 끄기 | 환경 변수 `CLAUDE_TUTOR_NO_COMMAND=1`이면 만들지 않습니다(셸 파일 비교 시험용) |

## npm 명령

지금은 안내하지 않는 방법입니다. 수강생은 설치 한 줄과 `claude-tutor` 명령을 씁니다.

`npx claude-tutor` 명령은 Node.js로 동작하는 얇은 껍데기입니다. 패키지 안에 키트 파일과 `install.sh`가 그대로 들어 있고, 실제 설치는 `curl` 한 줄과 같은 `install.sh`가 합니다. 그래서 어느 방법으로 설치했든 같은 파일이 생기고, 서로 다른 방법으로 업데이트해도 됩니다.

| 명령 | 하는 일 |
| --- | --- |
| `init [--yes] [--project 폴더]` | 실행한 폴더(또는 지정한 폴더)에 설치. 이미 설치된 폴더면 업데이트 |
| `update` | npm의 최신 버전이 자기보다 새것이면 `npx claude-tutor@latest`로 넘겨줌. 그다음 지금 폴더나 그 위 폴더에서 설치 폴더를 찾아 업데이트. 묻지 않고 진행 |
| `level [N] [코드]` | 키트의 `claude-tutor level`을 그대로 실행. 올릴 때는 수업 코드 확인 |
| `status`, `notes`, `focus 분`, `link` | 키트의 같은 이름 명령을 그대로 실행 |
| `doctor` | Node.js 버전, Git Bash 위치, `claude` 명령, 설치 폴더와 버전을 보여 주고 `claude-tutor check`까지 실행 |
| `uninstall [--yes]` | 한 번 묻고 `uninstall.sh --yes`로 제거. 공부 기록은 묻지 않고 남김 |

- Windows에서는 Git Bash를 스스로 찾습니다(`Program Files\Git`, `where git`). WSL의 `bash.exe`는 쓰지 않습니다. PowerShell이나 cmd에서 실행해도 동작합니다.
- 물음(`Continue?`)은 Node.js가 묻고 `install.sh`에는 `--yes`를 넘깁니다. Windows에서 node가 띄운 Git Bash는 답을 읽지 못하기 때문입니다.
- 메시지는 Windows 콘솔에서도 깨지지 않도록 영어로 나옵니다. `level`, `status`처럼 키트 명령을 그대로 부르는 명령은 키트의 한국어 메시지가 나옵니다.
- npm 패키지는 고르는 설치 방법 하나입니다. 짧은 명령 `claude-tutor`는 `install.sh`가 만들므로 npm 없이도 생깁니다.

## 키트 구조와 동작 방식

### 설치되는 파일

학습자가 설치 명령을 실행한 수업 폴더(예: `~/practice`)에 생기는 파일입니다.

```
~/practice/.claude/
├── .gitignore           키트 파일이 커밋되지 않게 함
├── CLAUDE.md            튜터 규칙 (원래 파일은 백업)
├── settings.json        단계별 허용과 차단, 상태줄, 기본 모델 sonnet (원래 파일은 백업)
├── output-styles/
│   └── tutor.md         짧게 설명하고 질문으로 끝내는 말투
├── skills/              학습 명령 7가지와 /level
│   ├── hint/  review/  explain/  why/  quiz/  error/  wrapup/  commit-help/  level/
└── tutor/
    ├── bin/claude-tutor 터미널 명령
    ├── hooks/           요청을 거르는 스크립트
    ├── levels/          Level1~3 설정
    ├── learned.md       배운 범위 (같은 내용이 CLAUDE.md 맨 아래에도 들어감)
    ├── errors.md        오류와 챕터 찾기표 (/error 가 사용)
    ├── memory/          공부 기록: 오답노트, 복습 노트, 학습 기록
    ├── linked           하위 폴더에 복사한 settings.json 목록 (지울 때 함께 지움)
    ├── linked-skills    학습 명령을 복사한 폴더 목록 (지울 때 함께 지움)
    ├── viz-player.html  브라우저 그림 화면 틀
    ├── viz/             Claude가 만든 브라우저 그림 (최근 30개, 넘긴 날짜 skips)
    └── backup/          설치 전 원래 파일
```

### 전체 구조

```mermaid
flowchart LR
    S["수강생"] -->|질문| G{"요청 거르기<br/>prompt_gate"}
    G -->|"대신 만들어 달라는 요청"| B["세 줄 양식 안내"]
    G -->|"질문, 설명 요청, 내 코드 첨부"| C["Claude"]
    R["튜터 규칙<br/>CLAUDE.md"] -.-> C
    L["배운 범위<br/>CLAUDE.md 맨 아래"] -.-> C
    C -->|"명령 실행"| P{"권한과 명령 검사<br/>settings.json, bash_guard"}
    P -->|"읽기, 실행"| OK["허용"]
    P -->|"파일 고치기, 커밋, 푸시"| NO["거부"]
    C -->|답| S
```

| 장치 | 파일 | 하는 일 |
| --- | --- | --- |
| 튜터 규칙 | `CLAUDE.md`, 말투 `tutor` | 정답 대신 힌트를 주고, 배운 범위 안에서 짧게 설명 |
| 요청 거르기 | `prompt_gate.sh` | "만들어줘", "고쳐 주세요", "전부 해 줘" 같은 요청에는 세 줄 양식을 안내. Level2는 함수 하나처럼 작은 요청은 통과하고, 화면이나 앱을 통째로 맡기는 말과 과제를 대신 풀어 달라는 말만 걸러 냄. "커밋 메시지 써 줘"에는 `/commit-help`를 안내 |
| 권한 | `settings.json`, `bash_guard.sh` | 단계에 따라 파일 수정을 막고, 커밋과 푸시는 모든 단계에서 막음 |

### 질문을 보내면

```mermaid
flowchart TD
    A["질문 보내기"] --> F{"집중 모드인가요?"}
    F -->|예| X1["남은 시간 안내"]
    F -->|아니요| CM{"커밋 메시지를<br/>써 달라는 요청인가요?"}
    CM -->|예| X3["/commit-help 안내"]
    CM -->|아니요| L3{"Level3인가요?"}
    L3 -->|예| OK["Claude가 답함"]
    L3 -->|아니요| SL{"/hint 같은<br/>학습 명령인가요?"}
    SL -->|예| OK
    SL -->|아니요| TRY{"직접 해 본 내용이나<br/>코드가 있나요?"}
    TRY -->|예| OK
    TRY -->|아니요| ASK{"대신 만들어 달라는<br/>요청인가요?"}
    ASK -->|예| X2["세 줄 양식 안내"]
    ASK -->|아니요| OK
```

### 학습 명령이 남기는 기록

| 기록 | 남기는 명령 | 파일 |
| --- | --- | --- |
| 오답노트 | `/quiz`에서 틀렸거나 모르겠다고 한 문제 | `.claude/tutor/memory/wrong.md` |
| 복습 노트 | `/wrapup` | `.claude/tutor/memory/recap/날짜.md` |
| 학습 기록 | 모든 학습 명령과 단계 바꾸기, 한 줄씩 | `.claude/tutor/memory/log.tsv` |

- `/hint`는 오늘 받은 힌트 번호를, `/review`는 지난번에 나온 고칠 점을, `/wrapup`은 오늘 기록과 오답노트를 읽습니다.
- 비밀번호나 토큰처럼 보이는 글자는 `[가림]`으로 바꿔 적습니다.
- Claude는 기록 파일을 직접 고칠 수 없고, 키트 명령으로만 기록합니다.
- 기록 폴더는 Git에 올라가지 않습니다. 키트를 지울 때 기록을 남기면 그 폴더의 `claude-tutor-notes-날짜/`로 옮깁니다.

### 하위 폴더

Claude Code는 `settings.json`(hook, 차단 규칙, 상태줄, 기본 모델)을 시작한 폴더에서만 읽고 위쪽 폴더에서는 찾지 않습니다. `CLAUDE.md`는 위쪽 폴더에서도 모두 읽고, 스킬은 Git 저장소 맨 위까지만 찾습니다. 그래서 수업 폴더 아래의 `01_frontend`, `02_backend` 같은 폴더에서 켜면 말투와 스킬은 되지만 요청 걸러내기와 차단 규칙이 빠지고, `uv init`이나 `git clone`으로 따로 저장소가 된 폴더에서는 학습 명령까지 빠집니다.

- 설치할 때 수업 폴더 아래 두 단계까지(숨김 폴더, `node_modules`, `venv` 제외)에 현재 단계의 `settings.json`을 복사하고 `.claude/.gitignore`를 둡니다. hook 경로는 수업 폴더의 키트를 가리키므로 hook과 기록은 한 벌만 있습니다.
- 따로 Git 저장소인 폴더에는 학습 명령(`skills/`)도 복사하고, 저장소 바로 아래 폴더(`frontend`, `backend` 등)까지 설정을 복사합니다. 같은 이름의 스킬이 이미 있으면 그대로 둡니다. 복사한 스킬은 폴더마다 `.gitignore`가 있어 커밋되지 않습니다.
- `claude-tutor link`는 실행한 폴더를 깊이와 상관없이 연결합니다.
- 학생이 이미 자기 `.claude/settings.json`을 둔 폴더는 건드리지 않습니다.
- `/level`로 단계를 바꾸면 복사본도 함께 바뀌고, 키트를 지우면 복사본과 빈 `.claude` 폴더도 지웁니다.

### 단계 잠금

- 2단계 이상은 수업에서 알려 준 코드로 `/level`을 썼을 때만 서명(`tutor/level.sig`)이 만들어집니다. 코드 목록(`gates.txt`)이 없으면 올릴 수 없습니다.
- Claude를 시작할 때마다 단계 파일, 서명, `settings.json`을 검사합니다. `level` 파일에 숫자만 적거나 서명을 지우면 Level1로 되돌리고 시작 줄에 이유를 띄웁니다. `settings.json`만 바꾼 경우는 그 단계의 원본으로 복구합니다(이전 파일은 `tutor/backup`).
- 한계: 수강생이 자기 컴퓨터에서 키트 파일을 직접 읽고 서명 규칙을 따라 만들면 올릴 수 있습니다. 실수와 Claude를 통한 변경을 막는 장치이고, 완전한 잠금은 아닙니다.
- 수업 폴더나 연결된 폴더에서 `claude`를 켤 때마다 시작 hook이 새 하위 폴더를 조용히 연결합니다.
- 연결되지 않은 새 폴더에서 바로 켜면 시작 안내(`지금 튜터 단계는 ...`)가 없습니다. 위쪽 `CLAUDE.md`는 읽히므로 Claude가 첫 답에서 `claude-tutor link`를 실행하고 `/exit` 후 다시 켜라고 안내합니다. 세 단계보다 깊은 폴더도 같은 방법입니다.
- 켤 때 학습 명령을 새로 넣은 폴더라면 시작 줄에 `/exit` 후 다시 켜라는 안내가 나옵니다. 이미 켜진 Claude는 방금 넣은 스킬을 읽지 못하기 때문입니다.

### 그림 설명

규칙은 `kit/CLAUDE.md`의 "그림으로 설명하기"에 있습니다. 터미널과 VS Code 확장이 같은 규칙으로 동작합니다.

| | Level1 | Level2·3 |
| --- | --- | --- |
| 채팅 글자 그림 | 새 개념마다. 흐름이 있으면 단계별로 | 그림이 크게 도울 때만 |
| "그림으로 한 번 더 볼까요?" 보기 | 다시 묻거나 "모르겠어요"라고 할 때 | 같음 |
| 브라우저 그림 | 학습자가 "브라우저로 보여 줘"라고 하거나 보기에서 고를 때만 | 같음 |
| `/explain` | 채팅 그림을 넣어 설명. `/explain 대상 브라우저로`면 브라우저 그림도 | 같음 |

- Claude는 파일을 직접 쓰지 않고 `claude-tutor viz '제목: ...' '장: ...' '말: ...'`처럼 장마다 들어갈 글만 넘깁니다. 키트가 화면 틀(`viz-player.html`)에 넣어 `.claude/tutor/viz`에 저장하고 맥은 `open`, 윈도우는 `start`, 리눅스는 `xdg-open`으로 엽니다. 열 수 없으면 파일 경로를 알려 줍니다. 그래서 파일 쓰기를 막은 Level1에서도 동작합니다.
- 줄 종류는 `제목` `장` `말` `그림`(글자 그림) `코드` `칸`(변수 상자, `이름=값 | 이름=값`)입니다. 화면은 앞 장과 달라진 줄과 칸을 초록색으로 표시합니다. 글은 모두 글자 그대로 들어가고 HTML로 해석되지 않습니다.
- 학습자가 `넘어갈게요`를 고르면 `claude-tutor viz --skip`이 날짜를 남깁니다. 같은 날 두 번 넘기면 다음 세션 시작 때 Claude에게 그날은 묻지 말라고 알려 줍니다.
- 사용량: 화면 틀은 키트에 있으므로 Claude가 보내는 것은 그림 내용(보통 수백 토큰)뿐입니다. 브라우저 그림 한 번은 설명 답변 하나 정도이고, 보기 목록 한 번은 짧은 답 하나 정도입니다.

## 자주 묻는 것

| 질문 | 답 |
| --- | --- |
| 학습자 PC에서 실행해도 되나요? | 됩니다. 다만 강사와 매니저용으로 만든 도구입니다. 학습자에게는 [README의 설치](../README.md#설치)를 안내합니다 |
| 원래 쓰던 다른 스킬이나 설정은 어떻게 되나요? | 키트는 수업 폴더의 `.claude`에만 설치되고 전역 `~/.claude`는 건드리지 않습니다. 폴더에 원래 있던 같은 이름의 파일은 백업했다가 지울 때 되돌립니다 |
| 시험 모델을 바꿀 수 있나요? | `CLAUDE_TUTOR_TEST_MODEL=sonnet`처럼 환경 변수를 주고 실행합니다. 기본은 haiku입니다 |
| 네트워크가 막혀 내려받기에 실패합니다 | 키트 압축 파일을 따로 받아 풀고, 그 폴더에서 `bash instructor/selftest.sh`를 실행합니다. 이때는 내려받지 않고 그 폴더의 키트를 씁니다 |
| 사용량을 쓰지 않고 시험하고 싶습니다 | `--no-live`(PowerShell은 `-NoLive`)를 붙입니다. 실제 Claude 확인만 빠집니다 |
| 같은 내용을 CI에서도 돌리나요? | GitHub Actions가 맥, Linux, Windows에서 `--yes --no-live`로 매번 실행합니다 |

시험 기준과 각 시험의 범위는 [docs/TESTING.md](../docs/TESTING.md)에, 키트 관리와 릴리스는 [docs/MAINTAINING.md](../docs/MAINTAINING.md)에 있습니다.
