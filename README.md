# claude-tutor

claude-tutor는 Claude Code를 정답을 대신 써 주는 도구가 아니라 **옆에서 가르치는 튜터**로 바꾸는 설정 키트입니다.
처음에는 Claude가 설명, 힌트, 코드 리뷰만 하고 코드는 학습자가 직접 작성합니다. 단계가 올라갈수록 Claude에게 맡길 수 있는 일이 늘어납니다.

| 항목 | 내용 |
| --- | --- |
| 지원 환경 | macOS 터미널, Windows Git Bash, Windows PowerShell (Windows는 Git 설치 필요) |
| 설치 방법 | `npx claude-tutor@latest init` (Node.js 18 이상), 또는 `curl`과 `irm` 한 줄 |
| 필요한 것 | Claude Code (없으면 설치 중에 함께 설치) |
| 바뀌는 곳 | 설치 명령을 실행한 폴더의 `.claude` 폴더만. 전역 `~/.claude`와 셸 설정은 그대로 |
| 기본 모델 | Sonnet (그 폴더에서 켤 때) |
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

키트는 **설치 명령을 실행한 폴더**에만 설치됩니다. 이미 다른 폴더에서 Claude를 쓰고 있어도 그 설정은 바뀌지 않습니다. 그래서 반드시 수업 폴더로 먼저 이동한 뒤 설치합니다.

1. 수업 폴더로 이동합니다. 폴더가 없으면 만듭니다. 폴더 이름에는 띄어쓰기를 넣지 않습니다.

   ```bash
   mkdir -p ~/practice
   cd ~/practice
   ```

2. 그 자리에서 설치 명령을 실행합니다. Node.js가 있으면 macOS와 Windows 모두 같은 명령입니다(Windows는 Git Bash에서 실행).

   ```bash
   npx claude-tutor@latest init
   ```

   처음 실행하면 npx가 `Need to install the following packages: claude-tutor ... Ok to proceed? (y)`라고 묻습니다. `y`를 입력합니다. 설치가 끝나면 짧은 명령 `claude-tutor`를 넣을지 묻습니다(`Add the short command claude-tutor?`). Enter를 누르면 넣고, 그다음부터는 `npx claude-tutor@latest` 대신 `claude-tutor`만 입력하면 됩니다.

   Node.js가 없으면 macOS 터미널이나 Windows Git Bash에서 아래 줄을 실행합니다.

   ```bash
   curl -fsSL https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.sh | bash
   ```

   Windows PowerShell에서는 `mkdir ~\practice -Force; cd ~\practice`로 이동한 뒤 아래 줄을 실행합니다. 어느 방법이든 실제 설치는 Git Bash가 하므로 Windows는 Git이 먼저 설치되어 있어야 합니다.

   ```powershell
   irm https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.ps1 | iex
   ```

3. `Continue? [y/N]`가 나오면 `y`를 입력합니다. 설치 중 메시지는 Windows 콘솔에서도 깨지지 않도록 영어로 나옵니다.
4. 같은 폴더에서 `claude`를 실행합니다. 이 폴더를 신뢰하는지 묻는 창이 뜨면 **Yes**를 고릅니다. Claude Code를 처음 설치했다면 화면 안내대로 로그인합니다.
5. 맨 위에 다음 줄이 보이면 설치가 끝났습니다.

   ```
   claude-tutor 0.1.0 · Level1 견습생
   ```

홈 폴더(`~`)에서 바로 실행하면 설치하지 않고 수업 폴더로 이동하라는 안내만 나옵니다. Claude Code가 없으면 맥은 brew, 윈도우는 winget으로 설치할지 먼저 묻습니다. Enter를 누르면 설치합니다. 맥에 brew가 없다면 [Homebrew](https://brew.sh)를 먼저 설치합니다.

### 꼭 알아 둘 점

| 상황 | 내용 |
| --- | --- |
| 설치한 폴더 밖에서 `claude`를 켰을 때 | 튜터가 켜지지 않은 일반 Claude입니다. 설치한 폴더나 그 아래 폴더에서 켭니다 |
| `01_frontend` 같은 하위 폴더에서 켰을 때 | 설치할 때 아래 두 단계까지의 폴더에 같은 설정이 복사되어 튜터가 켜집니다. 설치한 뒤에 새로 만든 폴더는 수업 폴더나 연결된 폴더에서 `claude`를 켤 때마다 자동으로 연결됩니다. 연결되지 않은 새 폴더에서 바로 켜면 Claude가 연결 명령을 실행하고 `/exit` 후 다시 켜라고 안내하며, 직접 `bash .claude/tutor/bin/claude-tutor link`를 실행해도 됩니다. 복사본은 `.claude/.gitignore`로 커밋되지 않고, 단계를 바꾸거나 지우면 함께 바뀝니다. 이미 자기 `.claude/settings.json`이 있는 폴더는 건드리지 않습니다 |
| 폴더 신뢰 창에서 No를 골랐을 때 | 차단 규칙, 학습 명령, 상태줄이 제대로 동작하지 않습니다. `/exit`로 종료하고 다시 켜서 Yes를 고릅니다 |
| 원래 쓰던 전역 `~/.claude/CLAUDE.md`가 있을 때 | 그 내용도 함께 읽힙니다. 튜터 규칙과 섞일 수 있으니 이상한 답이 나오면 질문방에 알려 주십시오 |
| 모델 | 이 폴더에서는 Sonnet으로 시작합니다. 수업 중에 `/model`로 바꿀 수는 있지만, 다음에 켜면 다시 Sonnet으로 시작합니다 |
| 다른 수업 폴더도 쓰고 싶을 때 | 그 폴더로 이동해서 같은 설치 명령을 한 번 더 실행합니다. 단계와 공부 기록은 폴더마다 따로 남습니다 |
| `git add .`로 커밋할 때 | 키트 파일은 `.claude/.gitignore`로 빠지므로 커밋되지 않습니다 |

### 업데이트

수업 전에 업데이트합니다. 새 버전이 나오면 Claude를 켤 때 맨 위 줄에 알려 줍니다. Claude를 `/exit`로 종료하고 설치한 폴더에서 아래 명령을 실행합니다. 단계와 공부 기록은 그대로 남습니다.

```bash
cd ~/practice
claude-tutor update
```

`claude-tutor update`는 자기 자신도 먼저 최신으로 바꾼 뒤 키트를 업데이트합니다. 하위 폴더에서 실행해도 설치한 폴더를 찾아 업데이트합니다. 짧은 명령을 넣지 않았다면 `npx claude-tutor@latest update`를 입력합니다. 나중에 짧은 명령을 넣으려면 `npx claude-tutor@latest shortcut`을 한 번 실행합니다. Node.js가 없으면 설치 때와 같은 `curl` 줄이나 `irm` 줄을 설치한 폴더에서 다시 실행합니다. 어느 방법으로 설치했든 두 방법 모두 같은 파일로 업데이트됩니다.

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
| `/explain 대상` | 코드나 개념이 이해되지 않을 때 | 비유 하나, 짧은 예시 하나, 채팅 안 그림, 직접 해 볼 과제. `/explain 반복문 브라우저로`처럼 적으면 브라우저 그림도 띄움 |
| `/why 대상` | 왜 이렇게 쓰는지, 왜 파일을 나누는지 모를 때 | 안 쓰면 막히는 장면과 쓰면 풀리는 장면을 나란히, 비교 표, 안 써도 되는 때 |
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

### 명령을 몰라도 됩니다

명령을 치지 않고 평소처럼 물어도 Claude가 맞는 명령을 골라 씁니다. 오류를 붙여 넣으면 `/error`, "막혔어요"는 `/hint`, "이해가 안 돼요"는 `/explain`, "이거 왜 써요?"는 `/why`, "퀴즈 내 줘"는 `/quiz`, "제 코드 봐 주세요"는 `/review`, "오늘은 여기까지"는 `/wrapup`으로 답합니다. 답 첫 줄에 어떤 명령을 썼는지 알려 주니, 다음부터는 직접 쳐도 됩니다. 짧은 질문이나 인사는 명령 없이 바로 답합니다. `/level`과 `/commit-help`는 직접 쳐야 합니다.

### 그림으로 보기

Claude는 설명에 그림을 함께 씁니다. 기본은 채팅 안 그림이고, 더 자세히 보고 싶을 때만 브라우저 그림을 띄웁니다. 터미널과 VS Code 확장에서 똑같이 동작합니다.

| 그림 | 언제 나오나 | 모양 |
| --- | --- | --- |
| 채팅 그림 | Level1은 새 개념을 설명할 때마다, Level2·3은 필요할 때만 | 답 안에 상자와 화살표로 그린 글자 그림. 흐름이 있는 개념은 `1단계` `2단계`처럼 나눠 그림 |
| 브라우저 그림 | "브라우저로 보여 줘"라고 하거나, 아래 보기에서 고를 때만 | 새 브라우저 창에서 한 장씩 넘겨 보는 그림. 바뀐 곳은 초록색으로 표시 |

같은 내용을 다시 묻거나 "모르겠어요"라고 하면 "그림으로 한 번 더 볼까요?" 보기 목록이 뜹니다. `채팅에서 다른 그림으로`, `브라우저에서 더 자세히`, `괜찮아요, 넘어갈게요` 중에서 고릅니다. 같은 날 두 번 넘기면 그날은 더 묻지 않습니다.

브라우저 그림은 설치한 폴더의 `.claude/tutor/viz`에 HTML 파일로 저장되고, 최근 30개만 남습니다. 브라우저가 자동으로 열리지 않으면 Claude가 알려 주는 파일을 직접 엽니다. 화면에서는 `←` `→` 키나 Space로 넘깁니다.

사용량은 그림 내용만큼만 더 씁니다. 채팅 그림은 답변에 몇 줄이 더해지는 정도입니다. 브라우저 그림은 화면 틀이 키트에 들어 있어서 Claude가 장마다 들어갈 글만 보내며, 보통 설명 답변 하나 정도의 사용량입니다.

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

설치한 폴더나 그 아래 폴더에서 실행합니다. 맥 터미널이나 Git Bash에서 실행합니다. 짧은 명령을 넣지 않았다면 `claude-tutor` 자리에 `npx claude-tutor@latest`를 적습니다.

| 명령 | 하는 일 |
| --- | --- |
| `claude-tutor update` | 최신 버전으로 업데이트 |
| `claude-tutor level` | 지금 단계 표시. `claude-tutor level 2 코드`로 올리고 `level 1`로 내림 |
| `claude-tutor doctor` | Node.js, Git Bash, Claude Code, 설치 상태를 한 번에 점검 |
| `claude-tutor status` | 버전과 단계를 한 줄로 표시 |
| `claude-tutor uninstall` | 키트 제거 |

Node.js가 없으면 아래처럼 키트 안의 명령을 경로로 실행합니다. 하는 일은 같습니다.

| 명령 | 하는 일 |
| --- | --- |
| `bash .claude/tutor/bin/claude-tutor status` | 버전과 단계를 한 줄로 표시. 강사가 확인을 요청할 때 보여 줌 |
| `bash .claude/tutor/bin/claude-tutor check` | 설치 상태를 자세히 확인 |
| `bash .claude/tutor/bin/claude-tutor focus 15` | 15분 동안 Claude에게 질문을 보낼 수 없음. `focus 0`으로 끝냄 |
| `bash .claude/tutor/bin/claude-tutor notes` | 오답노트 수와 최근 복습 노트 표시 |
| `bash .claude/tutor/bin/claude-tutor link` | 새로 만든 하위 폴더에서도 튜터가 켜지게 설정 복사 |
| `bash .claude/tutor/uninstall.sh` | 키트 제거 |

단계는 Claude 안의 `/level`로 바꾸는 것이 기본입니다.

## 공부 기록

`/quiz`에서 틀린 문제는 오답노트에, `/wrapup` 결과는 복습 노트에 날짜별로 남습니다. 기록은 설치한 폴더의 `.claude/tutor/memory`에만 저장되고 어디로도 보내지 않습니다.

- 오답노트에는 정답 대신 다시 짚을 점만 적습니다.
- 기록은 VS Code에서 `.claude/tutor/memory` 폴더를 열어 봅니다.
- 업데이트해도 기록은 그대로 남습니다.

## 문제 해결

| 증상 | 해결 |
| --- | --- |
| `claude command not found` | 맥은 `brew install --cask claude-code`, 윈도우는 `winget install --id Anthropic.ClaudeCode -e`로 Claude Code를 설치하고 새 터미널에서 다시 실행합니다 |
| PowerShell에서 스크립트를 실행할 수 없다는 메시지가 나옴 | Git Bash에서 같은 명령을 실행합니다. `npx`는 PowerShell 대신 `npx.cmd`로 적어도 됩니다 |
| `npx: command not found` | Node.js를 설치합니다(맥 `brew install node`, 윈도우 `winget install -e --id OpenJS.NodeJS.LTS`). 또는 `curl` 줄로 설치합니다 |
| `claude-tutor: command not found` | 짧은 명령을 넣지 않은 것입니다. `npx claude-tutor@latest shortcut`을 실행하거나 `npx claude-tutor@latest update`처럼 적습니다 |
| `not installed in this folder or above it` | 설치한 수업 폴더로 이동해서 다시 실행합니다 |
| `Git Bash not found` | `winget install --id Git.Git -e`로 Git을 설치하고 새 창에서 다시 실행합니다 |
| `Install stopped: you are in your home folder` | 수업 폴더를 만들고 그 안으로 이동한 뒤 다시 실행합니다 |
| `the folder name must not contain spaces` | 띄어쓰기 없는 이름으로 폴더를 만들어 다시 설치합니다 |
| `already installed in ...` | 안내에 나온 폴더로 이동해서 다시 실행합니다 |
| 시작 줄이나 상태줄이 보이지 않음 | 설치한 폴더나 그 아래 폴더에서 켰는지 확인합니다(`pwd`). 설치 뒤에 만든 하위 폴더라면 수업 폴더에서 `bash .claude/tutor/bin/claude-tutor link`를 실행합니다. 맞다면 `/exit`로 종료하고 다시 켜서 폴더 신뢰 창에서 Yes를 고릅니다 |
| 한글 글자 사이가 벌어져 보임 | 한글이 들어 있는 고정폭 글꼴(예: D2Coding)로 터미널 글꼴을 바꿉니다 |
| 평범한 질문인데 양식이 나옴 | 그 문장을 질문방에 알려 주십시오 |
| 브라우저 그림이 열리지 않음 | Claude가 알려 준 `.claude/tutor/viz/viz-날짜-시각.html` 파일을 브라우저로 직접 엽니다. VS Code에서는 파일을 오른쪽 클릭해 `Reveal in Finder`(윈도우는 `Reveal in File Explorer`)로 찾습니다 |
| 그 밖의 문제 | 설치한 폴더에서 `claude-tutor doctor`(Node.js가 없으면 `bash .claude/tutor/bin/claude-tutor check`)를 실행하고 결과를 질문방에 붙여 넣습니다 |

## 지우기

설치한 폴더에서 맥 터미널이나 Git Bash로 실행합니다.

```bash
claude-tutor uninstall
```

짧은 명령까지 지우려면 이어서 `npm uninstall -g claude-tutor`를 실행합니다.

Node.js가 없으면 `bash .claude/tutor/uninstall.sh`를 실행합니다.

그 폴더의 `.claude` 안 키트 파일을 지우고, 설치 전에 있던 파일은 되돌립니다. 전역 `~/.claude`는 처음부터 건드리지 않았으므로 그대로입니다. 오답노트나 복습 노트가 있으면 그 폴더의 `claude-tutor-notes-날짜/`로 옮겨 남깁니다. `bash .claude/tutor/uninstall.sh`로 지우면 남길지 먼저 묻습니다.

## 강사와 매니저용

키트 점검 방법, 다른 폴더에 설치하기, 키트 구조와 동작 방식은 [instructor/README.md](instructor/README.md)에 있습니다. 키트 관리와 릴리스는 [docs/MAINTAINING.md](docs/MAINTAINING.md)를 참고하십시오.

## 라이선스

[MIT 라이선스](LICENSE)로 공개합니다. 저작권 표시와 라이선스 문구를 남기면 누구나 자유롭게 쓰고, 고치고, 다시 배포할 수 있습니다. © 2026 메모리즈(강태욱)
