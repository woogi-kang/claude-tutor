# claude-tutor

claude-tutor는 Claude Code를 정답을 대신 써 주는 도구가 아니라 **옆에서 가르치는 튜터**로 바꾸는 설정 키트입니다.
처음에는 Claude가 설명, 힌트, 코드 리뷰만 하고 코드는 학습자가 직접 작성합니다. 단계가 올라갈수록 Claude에게 맡길 수 있는 일이 늘어납니다.

| 항목 | 내용 |
| --- | --- |
| 지원 환경 | macOS 터미널, Windows Git Bash, Windows PowerShell (Windows는 Git 설치 필요) |
| 필요한 것 | Claude Code (없으면 설치 중에 함께 설치) |
| 바뀌는 곳 | 내 PC의 `~/.claude` 폴더 (원래 설정은 백업) |
| 외부로 보내는 정보 | 없음 (새 버전 확인만 함) |

## 목차

1. [설치](#설치)
2. [무엇이 달라지나](#무엇이-달라지나)
3. [학습 명령](#학습-명령)
4. [단계](#단계)
5. [터미널 명령](#터미널-명령)
6. [공부 기록](#공부-기록)
7. [문제 해결](#문제-해결)
8. [지우기](#지우기)

## 설치

macOS 터미널이나 Windows Git Bash에서 실행합니다.

```bash
curl -fsSL https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.sh | bash
```

Windows PowerShell에서는 아래 줄을 실행합니다. 실제 설치는 Git Bash가 하므로 Git이 먼저 설치되어 있어야 합니다.

```powershell
irm https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.ps1 | iex
```

Claude Code가 없으면 맥은 brew, 윈도우는 winget으로 설치할지 먼저 묻습니다. Enter를 누르면 설치합니다. 맥에 brew가 없다면 [Homebrew](https://brew.sh)를 먼저 설치합니다.

설치 중 메시지는 Windows 콘솔에서도 깨지지 않도록 영어로 나옵니다. `Continue? [y/N]`가 나오면 `y`를 입력합니다. 설치가 끝나면 새 터미널을 열고 `claude`를 실행합니다. Claude Code를 처음 설치했다면 화면 안내대로 로그인합니다. 맨 위에 다음 줄이 보이면 설치가 끝났습니다.

```
claude-tutor 0.1.0 · Level1 견습생
```

수업 전에는 업데이트합니다. 새 버전이 나오면 Claude를 실행할 때 알려 줍니다. 업데이트해도 단계는 그대로입니다.

```bash
claude-tutor update
```

## 무엇이 달라지나

| 상황 | 설치 전 | 설치 후 (Level1) |
| --- | --- | --- |
| "가운데 정렬하는 CSS 만들어줘" | 완성 코드를 바로 줌 | 직접 해 본 것, 기대한 결과, 실제 결과를 먼저 물음 |
| "margin이랑 padding 차이가 뭐예요?" | 긴 설명과 예제 코드 | 짧은 설명과 비유, 직접 해 볼 과제 하나 |
| 코드에 오류가 있을 때 | Claude가 파일을 고침 | 어디를 보면 되는지 힌트만 주고, 수정은 학습자가 함 |
| 커밋할 때 | Claude가 메시지를 쓰고 커밋함 | 메시지 작성과 커밋 모두 학습자가 함 |
| 아직 안 배운 문법 | 가리지 않고 씀 | 배운 문법으로만 예시를 듦 |

만들어 달라는 요청을 보내면 아래 양식이 나옵니다. 세 줄을 채워 다시 보내면 Claude가 그 내용을 보고 힌트를 줍니다.

```
직접 만들어 볼 수 있게 도와드릴게요. 아래 세 줄을 채워서 보내 주세요.
1) 내가 해 본 것: (코드나 명령을 붙여 넣기)
2) 기대한 결과:
3) 실제로 나온 결과나 오류:
어디서부터 시작할지 모르겠다면 /hint 로 힌트를 받아 보세요.
```

질문이 막연하면 보기 목록이 뜹니다. 방향키로 고르고 Enter를 누릅니다. 맞는 보기가 없으면 `Type something.`을 골라 직접 적습니다.

화면 아래 상태줄에는 단계, 모델, 브랜치, 대화 창을 쓴 비율(context), 남은 사용 한도가 나옵니다. context가 90%를 넘으면 `/compact 추천`이 붙습니다.

```
단계 Level1 견습생 │ Sonnet │ main │ context ━━━━━━━━━━ 32% │ 남은 주간 한도 ━━━━━━━━━━ 81%
```

## 학습 명령

Claude 입력창에 `/`로 시작하는 명령을 입력합니다. 모든 단계에서 쓸 수 있습니다.

| 명령 | 쓰는 때 | 결과 |
| --- | --- | --- |
| `/hint` | 막혔지만 정답은 보고 싶지 않을 때 | 힌트 한 개. `/hint 2`, `/hint 3`으로 다음 힌트 |
| `/explain 대상` | 코드나 개념이 이해되지 않을 때 | 비유 하나, 짧은 예시 하나, 직접 해 볼 과제 |
| `/error 오류` | 실행했더니 오류가 났을 때 | 꼭 읽을 한 줄, 원인으로 가는 질문, 같은 오류를 다룬 챕터 |
| `/review 파일` | 코드를 다 쓴 뒤나 제출하기 전 | 잘한 점, 고칠 점, 생각해 볼 질문 |
| `/quiz 파일` | 내 코드를 제대로 이해했는지 확인할 때 | 문제 3개를 하나씩. 틀린 문제는 오답노트에 저장 |
| `/commit-help` | 커밋 메시지를 어떻게 쓸지 모를 때 | 메시지를 직접 쓰도록 돕는 질문 3개 |
| `/wrapup` | 공부를 마칠 때 | 배운 것, 헷갈린 것, 다시 볼 챕터, 내일 할 일을 복습 노트로 저장 |

`/hint` 예시입니다. 답변은 실행할 때마다 조금씩 다릅니다.

```
/hint 글자 크기 18px이 적용이 안 돼요. style.css 보고 있어요
```

```
힌트 1 (관련 개념)

관련된 규칙은 60 챕터에서 배운 CSS 선언의 모양이에요. 선언 하나는 `속성: 값;` 으로
이루어지고, 세미콜론(;)이 선언 하나가 끝났다는 표시예요.

style.css의 선언을 한 줄씩 짚으면서 속성, :, 값, ; 네 가지가 모두 있는지 확인해 볼래요?
```

`/error`에는 오류 이름만이 아니라 터미널에 나온 빨간 글자 전체를 붙여 넣습니다.

## 단계

배운 만큼 Claude에게 맡길 수 있는 일이 늘어납니다. 단계를 올리는 날과 코드는 강사가 수업에서 알려 줍니다.

| | Level1 | Level2 | Level3 |
| --- | --- | --- | --- |
| 나는 | 견습생 | 주니어 | 개발자 |
| Claude는 | 선생님처럼 | 짝꿍처럼 | 조수처럼 |
| 코드 제안 | 비슷한 짧은 예시만 | 학습자가 설계를 먼저 설명하면 20줄 안팎 | 제한 없음 |
| 파일 만들기와 수정 | 안 함 | 학습자가 승인할 때마다 | 작업 폴더 안에서 자유롭게 |
| 커밋과 푸시 | 학습자가 직접 | 학습자가 직접 | 학습자가 직접 |

단계를 바꾸려면 Claude 입력창에 `/level`을 입력하고 목록에서 고릅니다. 올릴 때는 수업에서 받은 코드를 적습니다. `/level 2 코드`처럼 바로 적어도 되며, 내릴 때는 코드 없이 `/level 1`을 입력합니다. 바꾼 뒤에는 Claude를 `/exit`로 종료하고 다시 실행합니다.

## 터미널 명령

Claude 입력창이 아니라 터미널에서 실행합니다.

| 명령 | 하는 일 |
| --- | --- |
| `claude-tutor status` | 버전과 단계를 한 줄로 표시. 강사가 확인을 요청할 때 보여 줌 |
| `claude-tutor check` | 설치 상태를 자세히 확인 |
| `claude-tutor level 2 --code 코드` | 단계 올리기 |
| `claude-tutor level 1` | 단계 내리기 |
| `claude-tutor focus 15` | 15분 동안 Claude에게 질문을 보낼 수 없음. `focus 0`으로 끝냄 |
| `claude-tutor notes` | 오답노트 수와 최근 복습 노트 표시 |
| `claude-tutor update` | 최신 버전으로 업데이트 |
| `claude-tutor uninstall` | 원래 설정으로 되돌리고 키트 제거 |

## 공부 기록

`/quiz`에서 틀린 문제는 오답노트에, `/wrapup` 결과는 복습 노트에 날짜별로 남습니다. 기록은 내 PC의 `~/.claude/tutor/memory`에만 저장되고 어디로도 보내지 않습니다.

- 오답노트에는 정답 대신 다시 짚을 점만 적습니다.
- 기록을 보려면 터미널에서 `claude-tutor notes`를 실행하거나, VS Code로 `code ~/.claude/tutor/memory`를 엽니다.
- 업데이트해도 기록은 그대로 남습니다.

## 문제 해결

| 증상 | 해결 |
| --- | --- |
| `claude command not found` | 맥은 `brew install --cask claude-code`, 윈도우는 `winget install --id Anthropic.ClaudeCode -e`로 Claude Code를 설치하고 새 터미널에서 다시 실행합니다 |
| PowerShell에서 스크립트를 실행할 수 없다는 메시지가 나옴 | Git Bash에서 `curl` 명령으로 설치합니다 |
| `Git Bash not found` | `winget install --id Git.Git -e`로 Git을 설치하고 새 창에서 다시 실행합니다 |
| 설치 뒤 `claude-tutor: command not found` | 새 터미널을 엽니다. Git Bash에서는 `source ~/.bashrc`를 실행합니다 |
| 시작 줄이나 상태줄이 보이지 않음 | Claude를 `/exit`로 종료하고 다시 실행합니다 |
| 한글 글자 사이가 벌어져 보임 | 한글이 들어 있는 고정폭 글꼴(예: D2Coding)로 터미널 글꼴을 바꿉니다 |
| 평범한 질문인데 양식이 나옴 | 그 문장을 질문방에 알려 주십시오 |
| 그 밖의 문제 | `claude-tutor check` 결과를 질문방에 붙여 넣습니다 |

## 지우기

```bash
claude-tutor uninstall
```

`~/.claude`의 설정을 설치 전 상태로 되돌리고 키트를 지웁니다. 원래 쓰던 다른 스킬과 설정 파일은 건드리지 않습니다. 오답노트나 복습 노트가 있으면 남길지 먼저 묻고, 남기면 `~/claude-tutor-notes-날짜/`로 옮깁니다.

## 강사와 매니저용

키트 점검 방법, 폴더 하나에만 설치하기, 키트 구조와 동작 방식은 [instructor/README.md](instructor/README.md)에 있습니다. 키트 관리와 릴리스는 [docs/MAINTAINING.md](docs/MAINTAINING.md)를 참고하십시오.
