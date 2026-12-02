# claude-tutor

내 PC의 Claude Code를 정답을 대신 써 주는 도구가 아니라 **옆에서 가르쳐 주는 튜터**로 바꿔 주는 설정이에요.
처음에는 Claude가 설명, 힌트, 코드 리뷰만 하고 코드는 직접 작성해요. 단계가 올라갈수록 Claude에게 맡길 수 있는 일이 늘어나요.

| 항목 | 내용 |
| --- | --- |
| 지원 환경 | macOS 터미널, Windows Git Bash, Windows PowerShell (Windows는 Git 설치 필요) |
| 필요한 것 | Claude Code 설치와 로그인 |
| 설치 시간 | 5분 |
| 바뀌는 곳 | 내 PC의 `~/.claude` 폴더 (원래 설정은 백업해요) |
| 외부로 보내는 정보 | 없음 (새 버전이 있는지만 확인해요) |

## 목차

1. [무엇이 달라지나요](#무엇이-달라지나요)
2. [설치](#설치)
3. [어떻게 동작하나요](#어떻게-동작하나요)
4. [학습 명령 5가지](#학습-명령-5가지)
5. [단계 (Level1, Level2, Level3)](#단계-level1-level2-level3)
6. [화면에 보이는 것](#화면에-보이는-것)
7. [터미널 명령](#터미널-명령)
8. [문제 해결](#문제-해결)
9. [지우기](#지우기)

## 무엇이 달라지나요

| 상황 | 설치 전 | 설치 후 (Level1) |
| --- | --- | --- |
| "가운데 정렬하는 CSS 만들어줘" | 완성 코드를 바로 줘요 | 직접 해 본 것, 기대한 결과, 실제 결과를 먼저 물어요 |
| "margin이랑 padding 차이가 뭐예요?" | 긴 설명과 예제 코드 | 짧은 설명과 비유, 직접 해 볼 과제 하나 |
| 코드에 오류가 있을 때 | Claude가 파일을 고쳐요 | 어디를 보면 되는지 힌트만 주고, 수정은 직접 해요 |
| 커밋할 때 | Claude가 메시지를 쓰고 커밋해요 | 메시지 작성과 커밋 모두 직접 해요. "커밋 메시지 써 줘"에는 `/commit-help`를 안내해요 |
| 아직 안 배운 문법 | 가리지 않고 써요 | 배운 문법으로만 예시를 들고, 필요하면 "아직 안 배운 문법"이라고 알려 줘요 |
| "CSS 잘 모르겠어요"처럼 막연할 때 | 긴 설명을 바로 시작해요 | 어디가 막혔는지 보기 목록을 띄워요. 방향키와 Enter로 바로 골라요 |
| 입력 칸의 회색 추천 문장 | 다음에 칠 말을 미리 보여 줘요 | Level1~2에서는 꺼요. 퀴즈 답이 미리 보이지 않게 해요 |

**만들어 달라는 요청** (Level1): `.card 를 가운데 정렬하는 CSS 만들어줘`

```
직접 만들어 볼 수 있게 도와드릴게요. 아래 세 줄을 채워서 보내 주세요.
1) 내가 해 본 것: (코드나 명령을 붙여 넣기)
2) 기대한 결과:
3) 실제로 나온 결과나 오류:
어디서부터 시작할지 모르겠다면 /hint 로 힌트를 받아 보세요.
```

**개념 질문**: `margin이랑 padding 차이가 뭐예요?`

```
둘 다 여백인데, 테두리(border)를 기준으로 어느 쪽이냐가 달라요.

- padding: 테두리 안쪽 여백이에요. 내용과 테두리 사이가 벌어져요. 박스의 배경색이 여기까지 칠해져요.
- margin: 테두리 바깥쪽 여백이에요. 이 박스와 옆 박스 사이가 벌어져요. 배경색이 칠해지지 않아요.

액자로 보면 사진과 액자 틀 사이가 padding, 액자와 옆 액자 사이가 margin이에요.

그 박스의 padding 값을 0으로 바꿨다가, 되돌린 뒤 이번엔 margin을 40px로 바꿔 보세요.
두 번 각각 화면에서 무엇이 달라졌나요?
```

**막연한 질문**: `css 잘 모르겠음`

```
CSS에서 지금 어디가 제일 막히나요?
❯ 1. 처음부터 모르겠어요
  2. 선택자(class 등)
  3. 박스 모델
  4. 배치(flex·grid)
  5. Type something.
```

방향키로 고르고 Enter를 누르면 돼요. 맞는 보기가 없으면 `Type something.`을 골라 직접 적어요. 보기를 띄울 수 없는 화면에서는 번호 목록으로 나오고, 번호만 보내도 이어 가요.

## 설치

### 1. 한 줄로 설치

macOS 터미널이나 Windows Git Bash에서 입력해요.

```bash
curl -fsSL https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.sh | bash
```

Windows PowerShell에서는 아래 줄을 입력해요. 설치는 Git Bash가 하니 Git이 먼저 깔려 있어야 해요.

```powershell
irm https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.ps1 | iex
```

`진행할까요? [y/N]`가 나오면 `y`를 입력해요.

### 2. 새 터미널에서 Claude 실행하기

```bash
claude
```

설치가 끝나면 맨 위에 이 줄이 보여요.

```
claude-tutor 0.1.0 · Level1 견습생
```

### 3. 수업 전에 업데이트하기

```bash
claude-tutor update
```

새 버전이 나오면 Claude를 실행할 때 알려 줘요. 업데이트해도 단계는 바뀌지 않아요.

### 설치되는 파일

```
~/.claude/
├── CLAUDE.md            튜터 규칙 (원래 파일은 백업)
├── settings.json        단계별 허용과 차단, 상태줄 (원래 파일은 백업)
├── output-styles/
│   └── tutor.md         짧게 설명하고 질문으로 끝내는 말투
├── skills/              학습 명령 5가지
│   ├── hint/  review/  explain/  quiz/  commit-help/
└── tutor/
    ├── bin/claude-tutor 터미널 명령
    ├── hooks/           요청을 거르는 스크립트
    ├── levels/          Level1~3 설정
    ├── learned.md       배운 범위
    └── backup/          설치 전 원래 파일
```

### 폴더 하나에서만 시험하기

전역 `~/.claude`를 건드리지 않고 연습 폴더 하나에만 설치해요. 강사가 미리 써 볼 때 좋아요. 받은 키트 폴더에서 입력해요.

```bash
bash install.sh --project ~/tutor-test
```

- 키트 파일은 `~/tutor-test/.claude/` 안에만 생겨요. 셸 설정(PATH)도 고치지 않아요.
- 그 폴더에서 `claude`를 처음 실행하면 폴더를 믿을지 묻는 창이 떠요. 믿는다고 골라야 hook과 상태줄이 켜져요.
- 전역 `~/.claude/CLAUDE.md`와 전역 설정도 같이 읽혀요. 튜터 규칙과 섞일 수 있어요.
- 키트 명령은 `bash ~/tutor-test/.claude/tutor/bin/claude-tutor status`처럼 경로를 적어 입력해요. `level`, `update`도 같은 방법으로 쓰고, 그 폴더 설정만 바뀌어요.
- 지울 때는 `bash ~/tutor-test/.claude/tutor/uninstall.sh`를 입력해요. 폴더 안 원래 파일은 되돌리고 전역 설치는 그대로 둬요.
- 폴더 경로에 띄어쓰기가 있으면 설치하지 않아요.

Windows PowerShell에서는 받은 키트 폴더에서 아래처럼 입력해요. 실제 설치는 Git Bash가 해요.

```powershell
.\install.ps1 -Project C:\tutor-test
```

키트 폴더 안에서 실행하면 그 폴더의 `install.sh`로 설치해요. 지울 때는 Git Bash에서 `bash /c/tutor-test/.claude/tutor/uninstall.sh`를 입력해요.

스크립트 내용을 먼저 확인하고 싶다면 내려받아 읽어 본 뒤 실행해요.

```bash
curl -fsSLO https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.sh
bash install.sh
```

### 강사용 점검 (깔아 보고 원래대로 되돌리기)

강사가 내 PC에서 키트 전체를 시험할 때 써요. 내 `~/.claude`에 실제로 설치해서 hook, 상태줄, 학습 명령, `/level`까지 확인한 뒤 설치 전 상태로 되돌리고, 받은 파일과 백업까지 지워요.

맥 터미널이나 Windows Git Bash:

```bash
curl -fsSL https://raw.githubusercontent.com/woogi-kang/claude-tutor/main/instructor/selftest.sh | bash
```

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/woogi-kang/claude-tutor/main/instructor/selftest.ps1 | iex
```

1. 키트가 건드리는 파일(`settings.json`, `CLAUDE.md`, 학습 명령 6개, 셸 설정)을 백업해요.
2. 가짜 홈에서 자동 시험을 돌려요. hook 우회 108가지, 맥과 윈도우 차이, 설치부터 제거까지예요. PowerShell에서는 `install.ps1` 시험도 더해요.
3. 내 PC에 설치하고 실제 Claude Code로 짧은 질문을 8번쯤 보내 차단과 `/level`을 확인해요. 사용량이 조금 들어요.
4. 원하면 실제 Claude 화면을 한 단계씩 같이 점검해요. `y`, `n`, `s`로 답해요.
5. 원래대로 되돌리고 설치 전과 바이트까지 같은지 확인해요. 결과는 홈 폴더의 `claude-tutor-selftest-날짜.txt`에 남아요.

- 시험하는 동안 다른 Claude Code 창은 꺼 두세요. 켜 둔 창에도 튜터 규칙이 적용돼요.
- 중간에 `Ctrl+C`로 멈춰도 원래대로 되돌려요.
- 이미 키트를 깔아 쓰고 있었다면 그 설치도 그대로 돌아와요.
- Claude Code가 없거나 로그인이 안 돼 있으면 알려 주고, 실제 Claude 확인만 빼고 나머지를 돌려요.
- 결과 파일에 "실패"가 있으면 그 파일을 Claude에게 보내 주세요.

## 어떻게 동작하나요

### 전체 구조

```mermaid
flowchart LR
    S["수강생"] -->|질문| G{"요청 거르기<br/>prompt_gate"}
    G -->|"대신 만들어 달라는 요청"| B["세 줄 양식 안내"]
    G -->|"질문, 설명 요청, 내 코드 첨부"| C["Claude"]
    R["튜터 규칙<br/>CLAUDE.md"] -.-> C
    L["배운 범위<br/>learned.md"] -.-> C
    C -->|"명령 실행"| P{"권한과 명령 검사<br/>settings.json, bash_guard"}
    P -->|"읽기, 실행"| OK["허용"]
    P -->|"파일 고치기, 커밋, 푸시"| NO["거부"]
    C -->|답| S
```

| 장치 | 파일 | 하는 일 |
| --- | --- | --- |
| 튜터 규칙 | `CLAUDE.md`, 말투 `tutor` | 정답 대신 힌트를 주고, 배운 범위 안에서 짧게 설명해요 |
| 요청 거르기 | `prompt_gate.sh` | "만들어줘", "고쳐 주세요", "전부 해 줘" 같은 요청에는 세 줄 양식을, "커밋 메시지 써 줘"에는 `/commit-help`를 안내해요 |
| 권한 | `settings.json`, `bash_guard.sh` | 단계에 따라 파일 수정을 막고, 커밋과 푸시는 모든 단계에서 막아요 |

### 질문을 보내면

```mermaid
flowchart TD
    A["질문 보내기"] --> F{"집중 모드인가요?"}
    F -->|예| X1["남은 시간 안내"]
    F -->|아니요| CM{"커밋 메시지를<br/>써 달라는 요청인가요?"}
    CM -->|예| X3["/commit-help 안내"]
    CM -->|아니요| L3{"Level3인가요?"}
    L3 -->|예| OK["Claude가 답해요"]
    L3 -->|아니요| SL{"/hint 같은<br/>학습 명령인가요?"}
    SL -->|예| OK
    SL -->|아니요| TRY{"직접 해 본 내용이나<br/>코드가 있나요?"}
    TRY -->|예| OK
    TRY -->|아니요| ASK{"대신 만들어 달라는<br/>요청인가요?"}
    ASK -->|예| X2["세 줄 양식 안내"]
    ASK -->|아니요| OK
```

양식이 나오면 세 줄을 채워 다시 보내요. 직접 작성한 코드가 있으면 Claude가 그 코드를 보고 힌트를 줘요.

```
1) 내가 해 본 것: .card { margin: 0 auto; } 를 넣었어요
2) 기대한 결과: 카드가 화면 가운데로 와요
3) 실제로 나온 결과나 오류: 카드가 여전히 왼쪽에 붙어 있어요
```

## 학습 명령 5가지

Claude 입력창에 `/`로 시작하는 명령을 입력해요. 모든 단계에서 쓸 수 있어요.

| 명령 | 언제 쓰나요 | 결과 |
| --- | --- | --- |
| `/hint` | 막혔지만 정답은 보고 싶지 않을 때 | 힌트 한 개 (세 번까지) |
| `/review 파일` | 코드를 다 쓴 뒤나 제출하기 전 | 잘한 점 1, 고칠 점 2(파일이 여러 개면 파일마다 1), 질문 1 |
| `/explain 대상` | 코드, 오류, 개념이 이해되지 않을 때 | 비유 하나, 짧은 예시 하나, 직접 해 볼 과제 |
| `/quiz 파일` | 내 코드를 제대로 이해했는지 확인할 때 | 문제 3개를 하나씩 |
| `/commit-help` | 커밋 메시지를 어떻게 쓸지 모를 때 | 메시지를 직접 쓰도록 돕는 질문 3개 |

아래 예시는 2번째 줄 끝에 `;`가 빠진 `style.css`로 받은 답변이에요. 답변은 실행할 때마다 조금씩 달라요.

```css
body {
  color: #333
  font-size: 18px;
}
.card {
  padding: 16px;
  margin: 0 auto;
}
```

### `/hint` 힌트 받기

정답 대신 힌트를 세 번에 나눠 하나씩 줘요. 직접 해 본 뒤에 다음 힌트를 받아요.

| 힌트 | 알려 주는 것 | 예 |
| --- | --- | --- |
| 1. 관련 개념 | 문제와 관련된 개념이나 규칙의 이름. 어디가 틀렸는지는 아직 말하지 않아요 | "CSS 선언은 `속성: 값;` 모양이에요" |
| 2. 의심할 곳 | 문제가 있는 줄과 글자. 고치는 방법은 말하지 않아요 | "2번째 줄 끝을 3번째 줄 끝과 비교해 보세요" |
| 3. 비슷한 예시 | 내 코드와 다른 짧은 예시로 올바른 모양 | `p { color: red; margin: 0; }` |

```
/hint 글자 크기 18px이 적용이 안 돼요. style.css 보고 있어요
```

```
힌트 1 (관련 개념)

관련된 규칙은 60 챕터에서 배운 CSS 선언의 모양이에요. 선언 하나는 `속성: 값;` 으로
이루어지고, 세미콜론(;)이 선언 하나가 끝났다는 표시예요. 브라우저는 이 표시를 보고
선언을 하나씩 끊어 읽어요.

style.css의 선언을 한 줄씩 짚으면서 속성, :, 값, ; 네 가지가 모두 있는지 확인해 볼래요?

직접 해 보고 결과를 알려 주세요.
```

다음 힌트가 필요하면 `/hint 2`, `/hint 3`처럼 번호를 붙여요. 번호를 붙이면 그 힌트를 바로 줘요. 해 본 결과를 같이 적으면 더 정확히 짚어 줘요.

### `/review 파일` 코드 리뷰

내가 쓴 파일을 읽고 잘한 점, 고칠 점, 생각해 볼 질문을 알려 줘요. 고칠 점은 어디가 왜 문제인지만 말하고, 고친 코드는 보여 주지 않아요.

파일 여러 개나 폴더(`/review .`)를 주면 파일마다 고칠 점을 하나씩 짚어요. 파일을 적지 않으면 `git status`에 나오는 바뀐 파일을 봐요. `/quiz`도 같아요.

```
/review style.css
```

```
잘한 점
- 5~8번째 줄에서 .card에 padding과 margin을 나눠 썼어요.

고칠 점
1. 2번째 줄 color: #333: 줄 끝에 선언이 끝났다는 표시가 없어요. 그래서 브라우저는
   2번째 줄과 3번째 줄을 한 문장으로 읽고, 글자 색과 글자 크기 둘 다 적용하지 않아요.
2. 7번째 줄 margin: 0 auto;: .card는 div라서 지금 가로로 화면을 꽉 채우고 있어요.
   남는 공간이 없으니 auto가 나눠 줄 여백도 없어요.

생각해 볼 질문
.card에 남는 공간이 생기려면 61 챕터에서 배운 속성 중 무엇이 더 있어야 할까요?
```

### `/explain 대상` 쉽게 설명 듣기

코드, 오류 메시지, 개념을 쉬운 말로 설명해요. 오류는 무슨 뜻인지, 어디를 보면 되는지까지만 알려 줘요.

```
/explain margin: 0 auto
```

```
margin: 0 auto는 61 챕터에서 배운 문법이에요. 박스를 화면 가로 가운데에 놓을 때 써요.

- 첫 번째 값 0: 위와 아래 바깥 여백이 0이에요.
- 두 번째 값 auto: 왼쪽과 오른쪽 바깥 여백을 브라우저가 알아서 똑같이 나눠요.

책장 한 칸에 책 한 권을 넣었는데 칸이 남는다고 생각해 보세요. 남은 공간을 왼쪽과
오른쪽에 똑같이 나누면 책이 한가운데에 와요.

    .card {
      max-width: 720px;
      margin: 0 auto;
    }

화면이 1000px이면 280px이 남고, 왼쪽과 오른쪽에 140px씩 들어가요.

위 예시에서 max-width: 720px; 줄을 지우고 F5로 새로 고치면 박스가 어떻게 보일까요?
먼저 예상해 보고, 직접 지워서 확인해 보세요.
```

### `/quiz 파일` 이해 확인

내 코드로 문제 3개를 하나씩 내요. 정답은 내가 답한 뒤에 알려 주고, 마지막에는 내 코드를 세 줄로 설명해 보게 해요.

```
/quiz style.css
```

```
1번 문제

body {
  color: #333
  font-size: 18px;
}

이 묶음을 브라우저가 읽으면 글자 색과 글자 크기가 각각 어떻게 적용될까요?
그렇게 생각한 이유도 한 줄로 적어 주세요.
```

### `/commit-help` 커밋 메시지 돕기

바뀐 내용(`git status`, `git diff`)을 보고, 메시지를 직접 쓰게 질문해요. 메시지를 대신 써 주지 않고, 커밋도 터미널에서 직접 해요.

```
/commit-help
```

```
지금 스테이징된 건 새 파일 두 개예요: index.html(프로필 뼈대)과 style.css(body 글자 스타일,
.card 여백). 아직 커밋이 하나도 없어서 이번이 첫 커밋이에요.

1. 무엇을 바꿨나요? (파일 이름 말고, 페이지에 무엇이 생겼는지)
2. 왜 바꿨나요?
3. 종류는 무엇인가요? (feat: 새 기능, fix: 오류 고침, docs: 문서)

세 질문의 답을 한 줄로 합치면 어떤 메시지가 되나요?
```

`update`처럼 무엇을 바꿨는지 알 수 없는 메시지를 쓰면 이유를 설명하고 다시 쓰게 해요.

## 단계 (Level1, Level2, Level3)

배운 만큼 Claude에게 맡길 수 있는 일이 늘어나요. 단계를 올리는 날과 코드는 강사님이 수업에서 알려 줘요.

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Level1: 설치
    Level1 --> Level2: 코드로 올리기
    Level2 --> Level3: 코드로 올리기
    Level2 --> Level1: 언제든 내리기
    Level3 --> Level1: 언제든 내리기
```

| | Level1 | Level2 | Level3 |
| --- | --- | --- | --- |
| 나는 | 견습생 | 주니어 | 개발자 |
| Claude는 | 선생님처럼 | 짝꿍처럼 | 조수처럼 |
| 언제 | 기초를 익힐 때 | 배운 것으로 기능을 만들 때 | 프로젝트를 할 때 |
| 설명, 힌트, 리뷰 | 해요 | 해요 | 해요 |
| 코드 제안 | 비슷한 짧은 예시만 | 내가 설계를 먼저 설명하면 20줄 안팎 | 제한 없음 |
| 파일 만들기와 수정 | 안 해요 | 내가 설계를 말한 뒤, 승인할 때마다 | 작업 폴더 안에서 자유롭게 |
| "만들어줘" 요청 | 세 줄 양식 안내 | "전부", "통째로" 같은 요청만 양식 안내 | 그대로 처리 |
| 입력 칸 회색 추천 | 꺼요 | 꺼요 | 켜요 |
| 커밋과 푸시 | 직접 해요 | 직접 해요 | 직접 해요 |

Claude 입력창에 `/level`을 치면 단계별 설명이 있는 목록이 떠요. 방향키로 단계를 고르고, 올릴 때는 다음 칸의 `Type something.`에 수업에서 받은 코드를 적어요.

```
어느 단계로 바꿀까요?
❯ 1. Level1 견습생 (지금)
     Claude가 선생님처럼 설명하고 힌트를 줘요. 코드는 내가 직접 쓰고 고쳐요.
  2. Level2 주니어
     Claude가 짝꿍처럼 같이 짜요. 내가 설계를 먼저 말하면 20줄 안팎으로 제안하고, 내가 승인할 때마다 파일을 고쳐요.
  3. Level3 개발자
     Claude가 조수처럼 맡은 일을 해요. 작업 폴더 안의 파일을 고치고, 무엇을 바꿨는지 알려 줘요.
```

`/level 2 코드`처럼 바로 적어도 되고, 내릴 때는 `/level 1`이에요. 터미널에서는 `claude-tutor level 2 --code 코드`로 바꿔요. 단계를 바꾼 뒤에는 열려 있는 Claude를 `/exit`로 종료하고 다시 실행해요. Claude가 스스로 단계를 바꾸지는 못해요.

## 화면에 보이는 것

| 위치 | 예시 | 뜻 |
| --- | --- | --- |
| 시작할 때 맨 위 | `claude-tutor 0.1.0 · Level1 견습생` | 키트 버전과 지금 단계 |
| 새 버전이 있을 때 | `… · 새 버전 0.1.1 이 나왔어요. 터미널에서 claude-tutor update 를 입력해 주세요.` | 수업 전에 업데이트해요 |
| 화면 아래 상태줄 | `단계 Level1 견습생 │ Sonnet │ main │ context ━━━━━━━━━━ 32% │ 남은 주간 한도 ━━━━━━━━━━ 81%` | 단계, 모델, 브랜치, 대화 창을 쓴 만큼(context), 남은 사용 한도. context는 70%부터 노랑, 90%부터 빨강이고 넘으면 `/compact 추천`이 붙어요. 한도는 남은 만큼 칠하고 30% 이하면 노랑, 10% 이하면 빨강이에요. 5시간 한도가 오면 그것을, 주간 한도는 5시간 한도가 없거나 30% 이하로 남았을 때 보여요 |
| 집중 모드일 때 상태줄 | `집중 12분 │ Sonnet │ main` | 남은 집중 시간 |

## 터미널 명령

Claude 입력창이 아니라 터미널에서 입력해요.

| 명령 | 하는 일 |
| --- | --- |
| `claude-tutor status` | 버전, 단계, 확인 코드를 한 줄로 보여 줘요. 강사님이 확인을 요청하면 보여 드려요 |
| `claude-tutor check` | 설치가 제대로 됐는지 자세히 확인해요 |
| `claude-tutor level` | 지금 단계를 보여 줘요 |
| `claude-tutor level 2 --code 코드` | 단계를 올려요. Claude 안에서는 `/level`로 골라요 |
| `claude-tutor level 1` | 단계를 내려요 |
| `claude-tutor focus 15` | 15분 동안 Claude에게 질문을 보낼 수 없어요. `focus 0`으로 끝내요 |
| `claude-tutor update` | 최신 버전으로 업데이트해요 |
| `claude-tutor uninstall` | 원래 설정으로 되돌리고 키트를 지워요 |

## 문제 해결

| 증상 | 해결 |
| --- | --- |
| `claude 명령을 못 찾았어요` | Claude Code를 먼저 설치하고 로그인해요 |
| PowerShell에서 스크립트를 실행할 수 없다고 나와요 | Git Bash에서 `curl` 명령으로 설치해요 |
| `Git Bash를 찾지 못했어요` | `winget install --id Git.Git -e`로 Git을 설치하고 새 창에서 다시 해요 |
| `curl: (60) SSL certificate problem` | 학교나 회사 네트워크가 연결을 막고 있어요. 릴리스 페이지에서 `claude-tutor.tar.gz`를 내려받아 압축을 풀고 `bash install.sh`를 입력해요 |
| 설치 뒤 `claude-tutor: command not found` | 새 터미널을 열어요. Git Bash에서는 `source ~/.bashrc`를 입력해요 |
| 시작 줄이나 상태줄이 안 보여요 | Claude를 `/exit`로 종료하고 다시 실행해요 |
| 상태줄에 context와 남은 한도가 안 보여요 | 첫 답이 온 뒤에 나와요. 남은 한도는 요금제에 따라 Claude Code가 보내지 않을 수 있어요 |
| 한글 글자 사이가 벌어져 보여요 | 터미널 글꼴에 한글이 없어서 그래요. 한글이 있는 고정폭 글꼴(예: D2Coding)로 바꿔요 |
| 폴더 설치 뒤 hook과 상태줄이 안 켜져요 | 그 폴더에서 처음 `claude`를 켤 때 폴더를 믿는다고 골라야 해요 |
| 안내 앞에 `UserPromptSubmit operation blocked by hook:` 영어 줄이 붙어요 | Claude Code가 붙이는 줄이에요. 그 아래 한국어 안내를 따라 하면 돼요 |
| 평범한 질문인데 양식이 나와요 | 그 문장을 질문방에 알려 주세요 |
| 그 밖의 문제 | `claude-tutor check` 결과를 질문방에 붙여 넣어요 |

## 지우기

```bash
claude-tutor uninstall
```

`~/.claude`의 `settings.json`, `CLAUDE.md`, 학습 명령을 설치 전 상태로 되돌리고, 키트 파일과 PATH 설정을 지워요. 원래 쓰던 다른 스킬과 설정 파일은 건드리지 않아요.

## 관련 문서

- [docs/MAINTAINING.md](docs/MAINTAINING.md): 키트 관리와 릴리스
- [PILOT.md](PILOT.md): 맥, 윈도우 실기기 점검표
- [docs/TESTING.md](docs/TESTING.md): 시험 기준과 강사용 점검
