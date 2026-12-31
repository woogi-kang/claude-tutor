# 키트 관리

## 레포 구조

| 경로 | 내용 |
| --- | --- |
| `kit/CLAUDE.md` | 튜터 규칙(수업 폴더의 `.claude/CLAUDE.md`로 깔려요). 첫 줄 `<!-- claude-tutor -->`로 키트 파일인지 알아봐요 |
| `kit/hooks/` | `prompt_gate.sh`(요청 거르기), `bash_guard.sh`(명령 우회 막기), `version_check.sh`(시작 줄) |
| `kit/levels/` | `level-1.json`~`level-3.json`. `tools/gen_levels.py`가 만들어요 |
| `kit/skills/` | 학습 명령 7가지와 `/level`. 기록은 `claude-tutor memo`로만 남겨요 |
| `kit/bin/` | `claude-tutor` 명령, 상태줄 |
| `learned.md` | 배운 범위. `tools/build_learned.py`가 만들어요. 설치할 때 `CLAUDE.md` 맨 아래에 그대로 붙어요 |
| `taught.json` | 교안 챕터와 따로 수업에서 배운 것. 한 줄에 `name`과 `date`를 적어요. 여기에 넣은 주제가 `not_yet.json`에 있으면 거기서 빼요 |
| `errors.md` | 오류와 챕터 찾기표. 교안 챕터 README의 "문제 해결" 표 첫 칸에서 `tools/build_errors.py`가 만들어요. 고치는 방법은 넣지 않아요 |
| `progress.json` | `chapter`(진도), `seen`(교안에서 마지막으로 본 챕터), `auto_release`(새 챕터가 오면 릴리스까지 할지) |
| `not_yet.json` | 아직 안 배운 것 목록 |
| `tools/sync_progress.py` | 교안 `curriculum.json`을 보고 진도와 `learned.md`를 맞춰요. `sync.yml`이 매일 불러요 |
| `tools/test_kit.sh` | 가짜 HOME에 설치해서 시험해요 |

## 수강생 PC에 남는 파일

| 파일 | 담는 것 | 쓰는 쪽 | 업데이트 | 지우기 |
| --- | --- | --- | --- | --- |
| `tutor/memory/log.tsv` | 학습 기록. 시각, 종류, 챕터, 주제, 결과를 탭으로 한 줄씩 | 학습 명령이 `memo log`, 단계 바꾸기 | 그대로 둬요 | 오답노트나 복습 노트가 있으면 같이 옮겨요 |
| `tutor/memory/wrong.md` | 오답노트. 번호(W001), 문제, 내 답, 짚을 점 | `/quiz`가 `memo wrong add`, 지울 때 `memo wrong drop` | 그대로 둬요 | 물어서 `~/claude-tutor-notes-날짜/`로 옮겨요(`--yes`도 옮겨요) |
| `tutor/memory/recap/날짜.md` | 복습 노트. 같은 날 두 번이면 이어 붙여요 | `/wrapup`이 `memo recap` | 그대로 둬요 | 위와 같아요 |
| `tutor/memory/FORMAT`, `.gitignore` | 기록 형식 번호 1, Git 제외 `*` | 설치 | 없을 때만 만들어요 | 지워요 |
| `tutor/level`, `focus_until`, `VERSION`, `LATEST`, `project`, `created_files` | 단계, 집중 끝 시각, 버전, 폴더 설치 표시, 새로 만든 셸 파일 | 설치, 명령, 시작 hook | 단계는 유지 | 지워요 |
| `tutor/backup/` | 설치 전 설정, 단계를 바꿀 때마다 settings | 설치, `level` | 하나 더 쌓여요 | 되돌린 뒤 지워요 |
| `.claude/.gitignore` (폴더 설치만) | `*`. 연습 폴더에서 `git add .`를 쳐도 키트 설정이 커밋되지 않게 | 설치(없을 때만) | 그대로 | 설치가 만든 것만 지워요 |

- 기록 쓰기는 `claude-tutor memo log|wrong|recap`, 읽기는 `memo show wrong|log 오늘|일수 [종류]|recap [날짜]|errors 단어`예요.
- 칸 길이: 주제 40자, 결과 80자, 문제와 답 200자, 복습 노트 4,000자. 비밀값처럼 보이는 글자는 `[가림]`으로 바꿔요.
- 학습 기록은 90일 또는 3,000줄을 넘으면 오래된 줄부터 지워요.
- `bash_guard.sh`는 `memo`를 정해진 모양(키트 명령으로 시작, 내용은 작은따옴표 안, 따옴표 밖에 `; & | < > $` 백틱 `\` 없음)일 때만 통과시켜요. `uninstall`, `focus`, `notes --clear`, `--skill` 없는 `level`은 Claude가 못 쳐요.

## 자주 하는 일

| 할 일 | 방법 |
| --- | --- |
| 단계 정책 바꾸기 | `tools/gen_levels.py`를 고치고 `python3 tools/gen_levels.py` |
| 올리기 코드 바꾸기 | `bash tools/set_gate.sh 2 코드`. 레포에는 해시만 남아요. 코드는 레포 밖에 적어 둬요(`GATE_CODES.txt`는 `.gitignore`에 있어요) |
| 진도 맞추기 | 저절로 돼요(아래 "진도와 릴리스 자동화"). 손으로 맞출 때는 Actions > sync > Run workflow에 챕터 번호를 적어요 |
| 막는 단어 다듬기 | `kit/hooks/prompt_gate.sh`의 `PAT`, `EN`을 고치고 `tools/probe_cases.txt`에 문장을 더해요 |
| 시험 | `bash tools/test_kit.sh`(설치와 hook, `--live`를 붙이면 `claude -p`로 실제 차단까지), `bash tools/probe_hooks.sh`(우회 시도, 입력은 `tools/probe_cases.txt`), `bash tools/test_flow.sh`(릴리스 압축으로 설치, 업데이트, 제거까지), `bash tools/test_platform.sh`(띄어 쓴 한글 HOME, settings 명령 그대로 실행, 상태줄 기준 파일). 맥, 윈도우, 리눅스에서 도는 `test.yml`이 모두 통과해야 해요. 기준은 [TESTING.md](TESTING.md) |

## 진도와 릴리스 자동화

버전은 `0.1.0`부터 시작하는 `주.부.수` 모양이에요. 진도만 바뀌는 자동 릴리스는 수(patch)를, 기능이 바뀌면 부(minor)를 올려요. 예전 날짜 태그(`v2026.12.1`, `v2026.12.1.2`)는 셈에서 빼요. 키트는 버전이 최신과 같은지만 봐서, 날짜 버전에서 `0.1.0`으로 넘어가도 새 버전 안내가 제대로 떠요.

`.github/workflows/sync.yml`이 매일 한국 시간 오전 6시에 돌아요.

1. 교안 main의 `curriculum.json`에서 가장 큰 챕터 번호를 읽어요.
2. 그 번호가 `progress.json`의 `seen`보다 크면 `chapter`와 `seen`을 올리고 `learned.md`를 다시 만들어 main에 커밋해요.
3. `auto_release`가 `true`면 patch 자리를 하나 올린 태그(`v0.1.0` 다음은 `v0.1.1`)를 달고 `release.yml`을 불러요.
4. `release.yml`이 압축 파일, 체크섬, 설치 스크립트, `LATEST`(버전 한 줄)를 릴리스에 붙여요. 수강생 키트는 `releases/latest/download/LATEST`를 읽어 새 버전을 알아요. 수강생은 다음에 Claude를 켤 때 새 버전 안내를 보고, 설치한 폴더에서 `claude-tutor update`(짧은 명령이 없으면 설치 한 줄)를 실행해요. `npx`는 안내하지 않아요. 안내 줄에 그 명령이 나와요.
5. 같은 `release.yml`의 `npm` 작업이 같은 번호로 npm에 `claude-tutor`를 올려요. `tools/release.sh`가 `VERSION`과 `package.json`의 버전을 함께 맞추고, `tools/test_npm.sh`를 통과해야 올려요. 이미 npm에 있는 번호면 건너뛰어요.

| 상황 | 하는 법 |
| --- | --- |
| 수업보다 먼저 올라온 챕터를 빼 두기 | Actions > sync > Run workflow의 chapter에 지금 진도(예: 61)를 적어요. `seen`은 그대로라서 다음 새 챕터가 올라오기 전까지 다시 올리지 않아요 |
| 진도는 그대로 두고 키트만 새로 내기 | Run workflow에서 release를 켜고 bump를 골라요. 문구나 오류 고침은 patch, 기능(스킬, 단계 규칙, 명령)이 바뀌면 minor예요 |
| 새 챕터가 오면 바로 릴리스하기 | `progress.json`의 `auto_release`를 `true`로 바꿔요. 지금은 `true`예요(2026-12-01) |

## npm 패키지

레포 맨 위가 그대로 npm 패키지 `claude-tutor`예요. `package.json`의 `files`에 적힌 것(`cli/`, `kit/`, `install.sh`, `VERSION`, `learned.md`, `errors.md` 등)만 들어가고 `tools/`, `instructor/`, `GATE_CODES.txt`는 빠져요. 명령 코드는 `cli/claude-tutor.js` 하나이고 의존 패키지는 없어요. 레포의 `package.json` 버전은 `VERSION`과 같게 두고(시험이 확인해요), 릴리스 때 CI가 태그 번호로 둘 다 바꿔요.

npm에 올리는 건 토큰 없이 신뢰할 수 있는 게시(trusted publishing, GitHub Actions OIDC)로 해요. 처음 한 번만 강사 PC에서 손으로 올리고, 그다음부터는 릴리스마다 CI가 올려요.

1. npmjs.com에 가입하고 2단계 인증을 켜요.
2. npm 명령이 들어간 뒤 첫 릴리스가 나오면(그 전에는 CI의 npm 작업이 안내만 남기고 건너뛰어요) 레포 폴더에서 `git pull origin main` 뒤 `bash tools/npm_first_publish.sh`를 실행해요. 최신 릴리스 태그의 파일로 `npm publish`를 한 번 해요(npm 로그인과 2단계 인증 코드를 물어요).
3. npmjs.com의 claude-tutor > Settings > Trusted Publisher에서 GitHub Actions를 고르고 두 개를 등록해요. Organization or user `woogi-kang`, Repository `claude-tutor`, Workflow filename은 하나는 `release.yml`, 하나는 `sync.yml`이에요(sync가 release를 불러 올릴 때는 부른 쪽 이름으로 확인해요). Environment는 비워요. `npm publish`도 허용하는 칸을 켜요.
4. 같은 Settings에서 Publishing access를 "Require two-factor authentication and disallow tokens"로 바꿔요.

등록이 틀리면 CI의 npm 작업이 `ENEEDAUTH`로 실패해요. 이때 GitHub 릴리스는 이미 나간 뒤라서, 등록을 고친 다음 Actions > release의 실패한 작업만 다시 돌려요.

처음 한 번 할 일과 알아 둘 것

- GitHub은 60일 동안 레포에 활동이 없으면 예약 실행을 멈춰요. 멈추면 Actions > sync에서 Enable workflow를 눌러요.

## 막는 장치와 한계

| 겹 | 장치 | 성격 |
| --- | --- | --- |
| 강제 | `settings.json` deny: 파일 고치기(Level1), `~/.claude`와 `.claude` 폴더, 커밋, 푸시 | Claude Code가 지켜요 |
| 마찰 | hook 두 개 | 글자 검사라 피해 갈 수 있어요 |
| 태도 | `CLAUDE.md`, 출력 스타일, 학습 명령 | 모델이 따르는 규칙이에요 |

수강생이 설정을 직접 지우거나 웹 채팅을 쓰는 건 못 막아요. `claude-tutor check`가 settings 변경을 알려 주고, 평가(코드 설명 3줄, AI 없는 미니 실습, 커밋 기록)로 보완해요.

## install.ps1 고치기

`install.ps1`은 직접 고치지 않아요. `tools/install.ps1.src`를 고친 뒤 `python3 tools/build_ps1.py`를 입력해요. 한글 문장은 `K"..."`로 적으면 Base64로 바뀌어 ASCII 전용 파일이 돼요. Windows PowerShell 5.1이 BOM 없는 파일을 CP949로 읽어 한글이 깨지는 것을 막으려는 거예요.

## 셸 스크립트 주의

- 맥 기본 bash는 3.2예요. `$변수` 바로 뒤에 한글이나 `│` 같은 글자를 붙이면 변수 이름으로 읽혀 글자가 깨져요. 늘 `${변수}`로 감싸요. `tools/test_kit.sh`가 이 모양을 찾아내요.
- sed는 맥(BSD)과 리눅스(GNU)에서 모두 도는 `-E` 문법만 써요. `\|`는 맥에서 안 돼요.

## 상태줄

- Claude Code가 넘기는 JSON에서 `context_window.used_percentage`와 `rate_limits.five_hour`, `rate_limits.seven_day`의 `used_percentage`를 읽어요. `context_window` 안에 `current_usage { }`가 한 겹 더 있어요.
- 요금제에 따라 `five_hour`나 `rate_limits` 전체가 빠져요. 빠진 칸은 그리지 않아요.
- 사용 한도는 `100 - used_percentage`로 남은 만큼 보여요.

## 입력 칸 추천

`promptSuggestionEnabled`를 Level1~2는 `false`, Level3은 `true`로 둬요. `tools/gen_levels.py`에서 정해요.

## 설치 스크립트 메시지

`install.sh`, `install.ps1`, `kit/uninstall.sh`, `instructor/selftest.ps1`은 메시지를 영어로 쓰고 파일 전체를 ASCII로 둬요. Windows PowerShell 5.1과 옛 콘솔은 한글을 깨뜨려요. `tools/test_kit.sh`가 ASCII인지 검사해요. 한글이 꼭 필요한 곳(폴더 설치에서 바꾸는 "전역 CLAUDE.md")은 `printf` 8진수 바이트로 적어요. `instructor/selftest.sh`는 Claude 답의 한글을 찾아야 해서 파일은 한글을 담지만, 화면과 결과 파일에 나오는 메시지는 영어예요. Claude 안의 답, 시작 줄, 상태줄, `claude-tutor` 터미널 명령은 한국어 그대로예요.
