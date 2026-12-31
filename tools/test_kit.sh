#!/usr/bin/env bash
# 키트 시험: 가짜 HOME에 설치해서 설치, 단계, 집중 모드, hook, 제거를 확인한다.
# 사용: bash tools/test_kit.sh        (--live 를 붙이면 claude -p 로 실제 차단도 시험해요)
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/tools/testlib.sh"
W="$(mktemp -d)"; cp -R "$ROOT" "$W/src"
bash "$W/src/tools/set_gate.sh" 2 TEST2 >/dev/null; bash "$W/src/tools/set_gate.sh" 3 TEST3 >/dev/null
export HOME="$W/home"; mkdir -p "$HOME"
export SHELL=/bin/bash
CT="$HOME/.claude/tutor/bin/claude-tutor"
P=0; F=0
t() { local name="$1"; shift; if "$@" >/dev/null 2>&1; then P=$((P+1)); echo "통과  $name"; else F=$((F+1)); echo "실패  $name"; fi; }
no() { ! "$@"; }
gate() { printf '{"prompt":"%s"}' "$1" | bash "$HOME/.claude/tutor/hooks/prompt_gate.sh" >/dev/null 2>&1; echo $?; }
guard() { printf '{"tool_input":{"command":"%s"}}' "$1" | bash "$HOME/.claude/tutor/hooks/bash_guard.sh" >/dev/null 2>&1; echo $?; }
eq() { [ "$1" = "$2" ]; }

# 처음부터 있던 사용자 파일: 백업과 복원 시험용
mkdir -p "$HOME/.claude"
echo '{"theme":"dark"}' > "$HOME/.claude/settings.json"
echo "내 규칙" > "$HOME/.claude/CLAUDE.md"

bash "$W/src/install.sh" --global --yes >/dev/null 2>&1
t "설치 뒤 level 파일이 1" eq "$(cat $HOME/.claude/tutor/level)" 1
t "settings 가 level-1 프로필" cmp -s "$HOME/.claude/settings.json" "$HOME/.claude/tutor/levels/level-1.json"
t "원래 settings 백업" grep -rq '"theme":"dark"' "$HOME/.claude/tutor/backup"
t "원래 CLAUDE.md 백업" grep -rq '내 규칙' "$HOME/.claude/tutor/backup"
t "CLAUDE.md 가 튜터 규칙" grep -q 'claude-tutor' "$HOME/.claude/CLAUDE.md"
t "skills 9개" eq "$(ls $HOME/.claude/skills | wc -l | tr -d ' ')" 9
t "PATH 줄이 .bashrc 에" grep -q 'claude-tutor begin' "$HOME/.bashrc"
t "status 에 Level1" bash -c "bash $CT status | grep -q 'Level1'"
t "check 통과" bash "$CT" check

# 단계 올리기와 내리기
t "코드 없이 올리면 거부" no bash "$CT" level 2
t "틀린 코드는 거부" no bash "$CT" level 2 --code WRONG
t "맞는 코드로 Level2" bash "$CT" level 2 --code TEST2
bash "$CT" level 1 >/dev/null
t "--code 없이 코드만 적어도 Level2" bash "$CT" level 2 TEST2
t "틀린 코드만 적으면 거부" no bash "$CT" level 3 WRONG
t "스킬용 --skill 은 틀려도 0으로 끝나고 단계 유지" bash -c "bash $CT level --skill 3 WRONG | grep -q '맞지 않아요' && [ \"\$(cat $HOME/.claude/tutor/level)\" = 2 ]"
t "Level2 settings 적용" cmp -s "$HOME/.claude/settings.json" "$HOME/.claude/tutor/levels/level-2.json"
t "Level2 는 Edit 가 ask" grep -q '"ask"' "$HOME/.claude/settings.json"
t "내리기는 코드 없이" bash "$CT" level 1
t "Level1 settings 로 복귀" cmp -s "$HOME/.claude/settings.json" "$HOME/.claude/tutor/levels/level-1.json"
t "Level1 은 Edit deny" grep -q '"Edit(\*\*)"' "$HOME/.claude/settings.json"
t "한 번에 Level3" bash "$CT" level 3 --code TEST3
t "Level3 는 acceptEdits" grep -q acceptEdits "$HOME/.claude/settings.json"
t "다시 Level1" bash "$CT" level 1
# 학습 명령 안내: 질문 모양에 맞는 스킬을 귀띔해요
route() { printf '{"prompt":"%s"}' "$1" | bash "$HOME/.claude/tutor/hooks/skill_route.sh" 2>/dev/null | sed -n 's/.*이 질문은 \/\([a-z-]*\) 명령.*/\1/p'; }
t "안내: 오류 붙여 넣기는 error" eq "$(route "NameError: name 'x' is not defined")" error
t "안내: 오류가 났어요는 error" eq "$(route '실행하니까 오류가 났어요')" error
t "안내: 오늘은 여기까지는 wrapup" eq "$(route '오늘은 여기까지 할게요')" wrapup
t "안내: 퀴즈 내줘는 quiz" eq "$(route 'main.py로 퀴즈 내줘')" quiz
t "안내: 제 코드 봐 주세요는 review" eq "$(route '제 코드 좀 봐 주세요')" review
t "안내: 막혔어요는 hint" eq "$(route '과제에서 막혔어요')" hint
t "안내: 이해가 안 돼요는 explain" eq "$(route 'for문이 이해가 안 돼요')" explain
t "안내: 왜 필요해요는 why" eq "$(route '이거 왜 필요해요?')" why
t "안내: 왜 파일을 나눠요는 why" eq "$(route 'html이랑 js는 왜 파일을 나눠요?')" why
t "안내: 필요한지 모르겠어요는 why" eq "$(route '함수가 왜 필요한지 모르겠어요')" why
t "안내: 왜 그런지 모르면 explain" eq "$(route '결과가 왜 그런지 모르겠어요')" explain
t "안내: 왜 이렇게 써요는 why" eq "$(route '왜 이렇게 써야 해요?')" why
t "안내: 왜 이렇게 나와요는 why 아님" eq "$(route '결과가 왜 이렇게 나와요?')" ""
t "안내: 왜 안 돼요는 why 아님" eq "$(route 'CSS가 왜 안 먹혀요?')" ""
t "안내: 스킬 호출 허용에 why" grep -q '"Skill(why)"' "$HOME/.claude/settings.json"
t "안내: 짧은 개념 질문은 없음" eq "$(route 'padding이 뭐예요?')" ""
t "안내: 인사는 없음" eq "$(route '안녕하세요')" ""
t "안내: 오류 처리 질문은 없음" eq "$(route '오류 처리는 언제 배워요?')" ""
t "안내: 슬래시 명령은 그대로" eq "$(route '/hint 2')" ""
t "안내: 출력은 올바른 JSON" bash -c "printf '{\"prompt\":\"막혔어요\"}' | bash $HOME/.claude/tutor/hooks/skill_route.sh | python3 -m json.tool"
t "안내: 스킬 호출 허용 목록" grep -q '"Skill(hint)"' "$HOME/.claude/settings.json"
t "안내: /level 은 Claude가 못 부름" grep -q 'disable-model-invocation: true' "$HOME/.claude/skills/level/SKILL.md"
# 단계 잠금: 파일에 숫자만 적어서는 못 올려요
t "잠금: 정상 Level1 은 검사가 조용함" eq "$(bash "$CT" verify)" ""
echo 3 > "$HOME/.claude/tutor/level"
t "잠금: level 파일에 3만 적으면 되돌림 안내" bash -c "bash $CT verify | grep -q 'Level1'"
t "잠금: 되돌린 뒤 level 1" eq "$(cat $HOME/.claude/tutor/level)" 1
t "잠금: 되돌린 뒤 settings 도 Level1" cmp -s "$HOME/.claude/settings.json" "$HOME/.claude/tutor/levels/level-1.json"
bash "$CT" level 2 --code TEST2 >/dev/null
t "잠금: 코드로 올린 Level2 는 검사 통과" eq "$(bash "$CT" verify)" ""
t "잠금: Level2 가 그대로 유지" eq "$(cat $HOME/.claude/tutor/level)" 2
cp "$HOME/.claude/tutor/levels/level-3.json" "$HOME/.claude/settings.json"
t "잠금: settings 만 Level3 로 바꾸면 원본으로 복구" bash -c "bash $CT verify | grep -q 'Level2'"
t "잠금: 복구 뒤 settings 는 Level2" cmp -s "$HOME/.claude/settings.json" "$HOME/.claude/tutor/levels/level-2.json"
echo 3 > "$HOME/.claude/tutor/level"; rm -f "$HOME/.claude/tutor/level.sig"
bash "$W/src/install.sh" --global --yes >/dev/null 2>&1
t "잠금: 서명 없이 3 으로 고친 뒤 재설치해도 Level1" eq "$(cat $HOME/.claude/tutor/level)" 1
mv "$HOME/.claude/tutor/gates.txt" "$HOME/.claude/tutor/gates.bak"
t "잠금: 코드 목록이 없으면 올리기 거부" no bash "$CT" level 2 --code TEST2
mv "$HOME/.claude/tutor/gates.bak" "$HOME/.claude/tutor/gates.txt"
echo 1 > "$HOME/.claude/tutor/level"

# hook 표
t "L1 만들어줘 차단" eq "$(gate '프로필 페이지 만들어줘')" 2
t "L1 전부 다 해줘 차단" eq "$(gate '카드 전부 다 해줘')" 2
t "L1 설명해줘 통과" eq "$(gate 'p 태그 설명해줘')" 0
t "L1 슬래시 통과" eq "$(gate '/hint 2')" 0
t "L1 내가 해 본 것 통과" eq "$(gate '내가 해 본 것: 이거. 완성해줘')" 0
t "git -C commit 차단" eq "$(guard 'git -C . commit -m x')" 2
t "git push 차단" eq "$(guard 'git push origin main')" 2
t "python -c 차단(L1)" eq "$(guard "python3 -c 'print(1)'")" 2
t "L1 만들어주세요 차단" eq "$(gate '회원가입 폼 만들어주세요')" 2
t "L1 고쳐 주실 수 있나요 차단" eq "$(gate '이 코드 고쳐 주실 수 있나요?')" 2
t "L1 설명을 붙여도 만들어줘는 차단" eq "$(gate '로그인 화면 만들어 주고 설명해줘')" 2
t "L1 영어 write me 차단" eq "$(gate 'write me a login page')" 2
t "L1 왜 안 돼요 통과" eq "$(gate 'margin이 왜 안 먹어요?')" 0
t "L1 설명해 주세요 통과" eq "$(gate 'padding 설명해 주세요')" 0
t "L1 오류 뜻 질문 통과" eq "$(gate '이 오류가 무슨 뜻인지 알려줘')" 0
t "L1 how do I 질문 통과" eq "$(gate 'how do I fix this error')" 0
t "L1 fix this 차단" eq "$(gate 'fix this for me')" 2
t "L1 예시 코드 줘 통과" eq "$(gate 'flex 예시 코드 줘')" 0
t "L1 예시 보여 주세요 통과" eq "$(gate 'flex 예시 코드 하나만 보여 주세요')" 0
t "L1 예시라도 과제 완성은 차단" eq "$(gate '예시처럼 과제 완성해줘')" 2
t "L1 커밋 메시지 써 줘 차단" eq "$(gate '깃 커밋 메시지 써 줘')" 2
t "L1 커밋 메시지 형식 질문 통과" eq "$(gate '커밋 메시지 형식이 뭐예요?')" 0
t "L1 영어 commit message 차단" eq "$(gate 'write a commit message')" 2
echo 3 > "$HOME/.claude/tutor/level"
t "L3 도 커밋 메시지 써 줘는 차단" eq "$(gate '커밋 메시지 써 줘')" 2
t "L3 만들어줘는 통과" eq "$(gate '프로필 페이지 만들어줘')" 0
echo 1 > "$HOME/.claude/tutor/level"
t "폴더 이름에 완성이 있어도 통과" eq "$(printf '{"cwd":"/Users/a/완성","prompt":"flex 설명해줘"}' | bash "$HOME/.claude/tutor/hooks/prompt_gate.sh" >/dev/null 2>&1; echo $?)" 0
t "설명 칸의 git commit 글자는 통과" eq "$(printf '{"tool_input":{"command":"git log --oneline","description":"git commit 기록 보기"}}' | bash "$HOME/.claude/tutor/hooks/bash_guard.sh" >/dev/null 2>&1; echo $?)" 0
t "git.exe commit 차단" eq "$(guard 'git.exe commit -m x')" 2
t "py -c 차단(L1)" eq "$(guard "py -c 'print(1)'")" 2
t "disableAllHooks 차단" eq "$(guard "echo disableAllHooks")" 2
t ".claude 고치기 차단" eq "$(guard "sed -i s/a/b/ .claude/settings.local.json")" 2
t ".claude 읽기는 통과" eq "$(guard "ls .claude/")" 0
t "uv run 통과" eq "$(guard 'uv run main.py')" 0
t "ls 통과" eq "$(guard 'ls -la')" 0
t "git status 통과" eq "$(guard 'git status -s')" 0

# 집중 모드
bash "$CT" focus 15 >/dev/null
t "집중 중에는 설명 질문도 차단" eq "$(gate 'p 태그 설명해줘')" 2
t "상태줄에 집중 표시" bash -c "echo '{\"model\":{\"display_name\":\"Sonnet\"}}' | bash $HOME/.claude/tutor/bin/statusline.sh | grep -q '집중'"
bash "$CT" focus 0 >/dev/null
t "집중 끝나면 통과" eq "$(gate 'p 태그 설명해줘')" 0

# 상태줄과 시작 안내
SL="$(echo '{"model":{"display_name":"Sonnet"},"workspace":{"current_dir":"'"$W"'/src"},"cost":{"total_cost_usd":0.5},"context_window":{"used_percentage":8},"rate_limits":{"five_hour":{"used_percentage":23.4}}}' | bash "$HOME/.claude/tutor/bin/statusline.sh")"
SLP="$(printf '%s' "$SL" | strip_ansi)"
t "상태줄 단계 Level1 견습생으로 시작" bash -c "echo '$SLP' | grep -q '^단계 Level1 견습생 │ Sonnet'"
t "상태줄 한 줄" eq "$(printf '%s\n' "$SL" | wc -l | tr -d ' ')" 1
t "상태줄 context 8%" bash -c "echo '$SLP' | grep -q 'context ━━━━━━━━━━ 8%'"
t "상태줄 남은 5시간 한도 77%" bash -c "echo '$SLP' | grep -q '남은 5시간 한도 ━━━━━━━━━━ 77%'"
t "상태줄에 비용 없음" no bash -c "echo '$SL' | grep -q '\\\$'"
SL7="$(echo '{"model":{"display_name":"Opus"},"rate_limits":{"five_hour":{"used_percentage":1},"seven_day":{"used_percentage":4.2}}}' | bash "$HOME/.claude/tutor/bin/statusline.sh")"
t "상태줄 5시간이 있으면 주간 96% 남음은 숨김" no bash -c "echo '$SL7' | grep -q '주간'"
SL8="$(echo '{"model":{"display_name":"Opus"},"context_window":{"used_percentage":85},"rate_limits":{"seven_day":{"used_percentage":76}}}' | bash "$HOME/.claude/tutor/bin/statusline.sh" | strip_ansi)"
t "상태줄 주간 24% 남으면 보임" bash -c "echo '$SL8' | grep -q '남은 주간 한도 ━━━━━━━━━━ 24%'"
t "상태줄 대화 70% 넘으면 compact 안내" bash -c "echo '$SL8' | grep -q '/compact 추천'"
# 실제 Claude Code 2.1.334 모양: context_window 안에 current_usage { } 가 한 겹 더 있고, 5시간 한도 없이 7일만 와요.
SLR="$(echo '{"model":{"display_name":"Fable 5.2"},"context_window":{"total_input_tokens":45098,"current_usage":{"input_tokens":2,"output_tokens":9},"used_percentage":5,"remaining_percentage":95},"rate_limits":{"seven_day":{"used_percentage":19,"resets_at":1796637600}}}' | bash "$HOME/.claude/tutor/bin/statusline.sh" | strip_ansi)"
t "상태줄 겹친 칸에서도 context 5%" bash -c "echo '$SLR' | grep -q 'context ━━━━━━━━━━ 5%'"
t "상태줄 5시간 한도가 없으면 남은 주간 81% 보임" bash -c "echo '$SLR' | grep -q '남은 주간 한도 ━━━━━━━━━━ 81%'"
echo "9.9.9" > "$W/LATEST"
VC="$(TUTOR_LATEST_URL="$(fileurl "$W/LATEST")" bash "$HOME/.claude/tutor/hooks/version_check.sh")"
t "시작 안내에 Level1" bash -c "echo '$VC' | grep -q 'Level1'"
t "낮은 버전이면 업데이트 안내" bash -c "echo '$VC' | grep -q 'Update available: claude-tutor .* -> 9.9.9'"
cp "$HOME/.claude/tutor/VERSION" "$W/VER.bak"; echo "2026.12.1.2" > "$HOME/.claude/tutor/VERSION"; echo "0.1.0" > "$W/LATEST"
VCD="$(TUTOR_LATEST_URL="$(fileurl "$W/LATEST")" bash "$HOME/.claude/tutor/hooks/version_check.sh")"
t "날짜 버전에서 0.1.0 으로도 업데이트 안내" bash -c "echo '$VCD' | grep -q -- '-> 0.1.0'"
cp "$W/VER.bak" "$HOME/.claude/tutor/VERSION"
VC2="$(TUTOR_LATEST_URL="http://127.0.0.1:9/x" bash "$HOME/.claude/tutor/hooks/version_check.sh")"
t "오프라인이어도 한 줄은 나옴" bash -c "echo '$VC2' | grep -q 'claude-tutor'"
t "시작 안내에 진도 숫자 없음" no bash -c "echo '$VC2' | grep -q '진도'"
t "시작 안내 JSON 문법" json_str_ok "$VC2"
t "Claude에게 단계 알림" bash -c "echo '$VC2' | grep -q 'additionalContext.*Level1'"

# 재설치와 settings 변조 감지
bash "$CT" level 2 --code TEST2 >/dev/null
bash "$W/src/install.sh" --global --yes >/dev/null 2>&1
t "재설치해도 단계 유지" eq "$(cat $HOME/.claude/tutor/level)" 2
echo '{}' > "$HOME/.claude/settings.json"
t "settings 변조를 check 가 잡음" no bash "$CT" check
bash "$CT" level 1 >/dev/null

# 제거: 원래 파일 복원
bash "$CT" uninstall --yes >/dev/null 2>&1
t "제거 뒤 settings 복원" grep -q '"theme":"dark"' "$HOME/.claude/settings.json"
t "제거 뒤 CLAUDE.md 복원" grep -q '내 규칙' "$HOME/.claude/CLAUDE.md"
t "제거 뒤 tutor 폴더 없음" no test -d "$HOME/.claude/tutor"
t "제거 뒤 skills 없음" no test -d "$HOME/.claude/skills/hint"
t "제거 뒤 level 스킬 없음" no test -d "$HOME/.claude/skills/level"
t "제거 뒤 PATH 줄 없음" no grep -q 'claude-tutor begin' "$HOME/.bashrc"

# 폴더 설치(--project): 전역 ~/.claude 와 셸 설정은 그대로, 폴더 안에서만 동작
bash "$W/src/install.sh" --global --yes >/dev/null 2>&1
cp "$HOME/.claude/settings.json" "$W/global-settings.json"; cp "$HOME/.bashrc" "$W/global-bashrc"
PJ="$W/proj-scope"; mkdir -p "$PJ/.claude"; echo '{"mine":1}' > "$PJ/.claude/settings.json"; echo keep > "$PJ/a.txt"
mkdir -p "$PJ/05_uv/.git" "$PJ/06_team/repo/.git" "$PJ/06_team/repo/backend/app" "$PJ/06_team/repo/.claude/skills/review" "$PJ/06_team/repo/.claude/skills/ours" "$PJ/07_a/b/c/d"
echo "팀 리뷰" > "$PJ/06_team/repo/.claude/skills/review/SKILL.md"; echo "팀 스킬" > "$PJ/06_team/repo/.claude/skills/ours/SKILL.md"
mkdir -p "$PJ/01_front" "$PJ/02_back/api" "$PJ/.hid" "$PJ/03_own/.claude"; echo '{"own":1}' > "$PJ/03_own/.claude/settings.json"
bash "$W/src/install.sh" --yes --project "$PJ" >/dev/null 2>&1
PT="$PJ/.claude/tutor"
t "폴더: settings 가 폴더 level-1" cmp -s "$PJ/.claude/settings.json" "$PT/levels/level-1.json"
t "폴더: hook 경로가 폴더를 가리킴" grep -q "$PT/hooks/prompt_gate.sh" "$PJ/.claude/settings.json"
t "폴더: settings 에 ~/.claude 경로 없음" no grep -q -E '(HOME|~)/\.claude' "$PJ/.claude/settings.json"
t "폴더: /level 스킬이 폴더 명령을 부름" grep -q "$PT/bin/claude-tutor" "$PJ/.claude/skills/level/SKILL.md"
t "폴더: CLAUDE.md 안에 배운 범위가 통째로 들어 있음" bash -c 'tail -n "$(wc -l < "$1" | tr -d " ")" "$2" | cmp -s - "$1"' _ "$PT/learned.md" "$PJ/.claude/CLAUDE.md"
t "폴더: CLAUDE.md 에 파일 불러오기(@) 없음" no perl -ne 's/`[^`]*`//g; if (/(^|\s)@\S/) { print; $f=1 } END { exit($f ? 0 : 1) }' "$PJ/.claude/CLAUDE.md"
t "폴더: 전역 settings 그대로" cmp -s "$HOME/.claude/settings.json" "$W/global-settings.json"
t "폴더: 셸 설정 그대로" cmp -s "$HOME/.bashrc" "$W/global-bashrc"
t "폴더: check 통과" bash "$PT/bin/claude-tutor" check
t "폴더: hook 이 폴더 단계를 읽음" eq "$(printf '{"prompt":"로그인 화면 만들어줘"}' | bash "$PT/hooks/prompt_gate.sh" >/dev/null 2>&1; echo $?)" 2
bash "$PT/bin/claude-tutor" level 2 --code TEST2 >/dev/null
t "폴더: 단계 바꾸기는 폴더만" eq "$(cat $PT/level):$(cat $HOME/.claude/tutor/level)" 2:1
t "폴더: .claude/.gitignore 로 키트 설정이 커밋되지 않음" eq "$(cat "$PJ/.claude/.gitignore")" '*'
t "폴더: 모든 학습 명령이 폴더 기록 명령을 부름" no grep -l -E '~/\.claude|\$HOME/\.claude' "$PJ"/.claude/skills/*/SKILL.md
t "폴더: /wrapup 이 폴더 memo 를 부름" grep -q "bash $PT/bin/claude-tutor memo" "$PJ/.claude/skills/wrapup/SKILL.md"
bash "$PT/bin/claude-tutor" memo recap '폴더 기록' >/dev/null
# 하위 폴더: settings.json 은 위쪽 폴더에서 찾아 주지 않아서 복사해 둬요. 자기 settings 는 그대로, 단계가 바뀌면 같이 바뀌어요.
t "하위: 한 단계 아래 폴더에 설정 복사" cmp -s "$PJ/01_front/.claude/settings.json" "$PJ/.claude/settings.json"
t "하위: 두 단계 아래 폴더에도" test -f "$PJ/02_back/api/.claude/settings.json"
t "하위: 숨김 폴더는 건너뜀" no test -e "$PJ/.hid/.claude"
t "하위: 학생이 쓰던 settings 는 그대로" eq "$(cat "$PJ/03_own/.claude/settings.json")" '{"own":1}'
t "하위: 복사본의 hook 이 수업 폴더 키트를 가리킴" grep -q "$PT/hooks/prompt_gate.sh" "$PJ/01_front/.claude/settings.json"
t "하위: .gitignore 로 커밋되지 않음" eq "$(cat "$PJ/01_front/.claude/.gitignore")" '*'
t "하위: 단계가 바뀌면 복사본도 바뀜" cmp -s "$PJ/02_back/api/.claude/settings.json" "$PJ/.claude/settings.json"
mkdir -p "$PJ/04_new"; bash "$PT/bin/claude-tutor" link >/dev/null
t "하위: link 로 새 폴더 추가" test -f "$PJ/04_new/.claude/settings.json"
# 따로 Git 저장소인 하위 폴더: 스킬은 저장소 맨 위까지만 찾아서, 저장소마다 스킬도 복사해요.
nskill() { ls "$1/.claude/skills" 2>/dev/null | wc -l | tr -d ' '; }
t "저장소: 하위 저장소에 스킬 9개" eq "$(nskill "$PJ/05_uv")" 9
t "저장소: 스킬이 수업 폴더 기록 명령을 부름" grep -q "bash $PT/bin/claude-tutor memo" "$PJ/05_uv/.claude/skills/wrapup/SKILL.md"
t "저장소: 저장소가 아닌 하위 폴더에는 스킬을 넣지 않음" no test -e "$PJ/01_front/.claude/skills"
t "저장소: 팀이 만든 같은 이름 스킬은 그대로" eq "$(cat "$PJ/06_team/repo/.claude/skills/review/SKILL.md")" "팀 리뷰"
t "저장소: 팀 저장소에 나머지 스킬" eq "$(nskill "$PJ/06_team/repo")" 10
t "저장소: 바로 아래 backend 에도 설정" cmp -s "$PJ/06_team/repo/backend/.claude/settings.json" "$PJ/.claude/settings.json"
t "저장소: 단계가 바뀌면 backend 설정도 바뀜" grep -q '"Edit(\*\*)"' "$PJ/06_team/repo/backend/.claude/settings.json"
rm -rf "$PJ/06_team/repo/.git"; ( cd "$PJ/06_team/repo" && git init -q . )
GS="$(cd "$PJ/06_team/repo" && git status --porcelain -uall 2>/dev/null)"
t "저장소: 키트가 넣은 파일은 Git 에 안 보이고 팀 스킬은 보임" eq "$GS" "$(printf '?? .claude/skills/ours/SKILL.md\n?? .claude/skills/review/SKILL.md')"
mkdir -p "$PJ/04_new/.git"
SS="$(cd "$PJ/04_new" && TUTOR_LATEST_URL=http://127.0.0.1:9/x bash "$PT/hooks/version_check.sh" < /dev/null)"
t "저장소: 켰을 때 스킬을 막 넣었으면 다시 켜라고 알려 줌" bash -c 'printf "%s" "$1" | grep -q "학습 명령을 넣었어요"' _ "$SS"
t "저장소: 그 시작 줄도 올바른 JSON" json_str_ok "$SS"
SS="$(cd "$PJ/04_new" && TUTOR_LATEST_URL=http://127.0.0.1:9/x bash "$PT/hooks/version_check.sh" < /dev/null)"
t "저장소: 다시 켜면 그 안내 없음" no bash -c 'printf "%s" "$1" | grep -q "학습 명령을 넣었어요"' _ "$SS"
t "저장소: 나중에 저장소가 되면 다음 연결 때 스킬이 들어감" eq "$(nskill "$PJ/04_new")" 9
echo "옛 내용" > "$PJ/05_uv/.claude/skills/hint/SKILL.md"; printf '# claude-tutor 0.0.1\n*\n' > "$PJ/05_uv/.claude/skills/hint/.gitignore"
bash "$PT/bin/claude-tutor" link --quiet >/dev/null
t "저장소: 옛 버전 스킬은 새것으로" cmp -s "$PJ/05_uv/.claude/skills/hint/SKILL.md" "$PJ/.claude/skills/hint/SKILL.md"
# 깊은 폴더: 자동 연결은 두 단계까지이고, link 는 실행한 폴더를 깊이와 상관없이 연결해요.
t "깊은 폴더: 자동으로는 연결하지 않음" no test -e "$PJ/07_a/b/c/d/.claude"
( cd "$PJ/07_a/b/c/d" && bash "$PT/bin/claude-tutor" link >/dev/null )
t "깊은 폴더: 그 안에서 link 하면 연결" cmp -s "$PJ/07_a/b/c/d/.claude/settings.json" "$PJ/.claude/settings.json"
mkdir -p "$PJ/08_x/y/team/.git" "$PJ/08_x/y/team/backend/app" "$PJ/08_x/y/team/frontend"
( cd "$PJ/08_x/y/team/backend/app" && bash "$PT/bin/claude-tutor" link >/dev/null )
t "깊은 저장소: 실행한 폴더, 저장소 맨 위, frontend 모두 연결" bash -c 'test -f "$1/backend/app/.claude/settings.json" && test -f "$1/.claude/settings.json" && test -f "$1/frontend/.claude/settings.json"' _ "$PJ/08_x/y/team"
t "깊은 저장소: 스킬은 저장소 맨 위에만" eq "$(nskill "$PJ/08_x/y/team"):$(nskill "$PJ/08_x/y/team/backend/app")" 9:0
( cd "$PJ/.hid" && bash "$PT/bin/claude-tutor" link >/dev/null ); t "숨김 폴더 안에서는 연결하지 않음" no test -e "$PJ/.hid/.claude"
( cd "$W" && bash "$PT/bin/claude-tutor" link >/dev/null ); t "수업 폴더 밖에서는 그 폴더를 건드리지 않음" no test -e "$W/.claude"
LN="$(wc -l < "$PT/linked")"; bash "$PT/bin/claude-tutor" link --quiet >/dev/null
t "다시 연결해도 목록이 늘지 않음" eq "$(wc -l < "$PT/linked"):$(sort "$PT/linked" | uniq -d | wc -l | tr -d ' ')" "$LN:0"
t "폴더: 띄어 쓴 경로는 거부" no bash "$W/src/install.sh" --yes --project "$W/a b"
bash "$PT/uninstall.sh" --yes >/dev/null 2>&1
t "폴더 제거: 원래 settings 복원" grep -q '"mine":1' "$PJ/.claude/settings.json"
t "폴더 제거: tutor 폴더 없음" no test -d "$PT"
t "폴더 제거: 다른 파일은 그대로" eq "$(cat $PJ/a.txt)" keep
t "하위 제거: 복사본과 빈 .claude 폴더 없음" no bash -c 'test -e "$1/01_front/.claude" || test -e "$1/02_back/api/.claude" || test -e "$1/04_new/.claude"' _ "$PJ"
t "하위 제거: 학생이 쓰던 settings 는 그대로" eq "$(cat "$PJ/03_own/.claude/settings.json")" '{"own":1}'
t "저장소 제거: 넣은 스킬과 빈 .claude 없음" no bash -c 'test -e "$1/05_uv/.claude" || test -e "$1/04_new/.claude" || test -e "$1/08_x/y/team/.claude" || test -e "$1/07_a/b/c/d/.claude"' _ "$PJ"
t "저장소 제거: 팀 스킬 두 개만 남음" eq "$(cd "$PJ/06_team/repo/.claude" && find . -type f | sort | tr '\n' ' ')" "./skills/ours/SKILL.md ./skills/review/SKILL.md "
t "폴더 제거: .gitignore 도 지움" no test -e "$PJ/.claude/.gitignore"
t "폴더 제거: 기록은 폴더 안 claude-tutor-notes 로 남김" bash -c 'grep -q "폴더 기록" "$1"/claude-tutor-notes-*/recap/*.md' _ "$PJ"
t "폴더 제거: 홈에는 기록 폴더를 만들지 않음" no bash -c 'ls -d "$1"/claude-tutor-notes-* 2>/dev/null | grep -q .' _ "$HOME"
t "폴더 제거: 전역 PATH 줄 남음" grep -q 'claude-tutor begin' "$HOME/.bashrc"
t "폴더 제거: 전역 설치 그대로" cmp -s "$HOME/.claude/settings.json" "$W/global-settings.json"
bash "$CT" uninstall --yes >/dev/null 2>&1

# 공부 기록: memo 로만 쓰고, 업데이트는 건드리지 않고, 지울 때는 남겨요.
bash "$W/src/install.sh" --global --yes >/dev/null 2>&1
MEM="$HOME/.claude/tutor/memory"
t "기록: 설치하면 memory 폴더와 FORMAT 1" eq "$(cat "$MEM/FORMAT")" 1
t "기록: memory/.gitignore 는 *" eq "$(cat "$MEM/.gitignore")" '*'
t "기록: errors.md 설치" test -s "$HOME/.claude/tutor/errors.md"
bash "$CT" memo log quiz 15 '딕셔너리	get' 'password=abc123 3문제 중 2개' >/dev/null
t "기록: log 한 줄, 칸은 탭 다섯 개" eq "$(awk -F'\t' '{print NF}' "$MEM/log.tsv")" 5
t "기록: 비밀값은 [가림]" bash -c 'grep -q "password=\[가림\]" "$1" && ! grep -q abc123 "$1"' _ "$MEM/log.tsv"
t "기록: 칸 안의 탭은 띄어쓰기" grep -q '딕셔너리 get' "$MEM/log.tsv"
LONG="$(printf '가%.0s' $(seq 1 60))"
LC_ALL=C bash "$CT" memo log x 1 "$LONG" r >/dev/null
t "기록: 주제는 40자에서 자름(LC_ALL=C 여도 글자 단위)" eq "$(tail -1 "$MEM/log.tsv" | cut -f4)" "$(printf '가%.0s' $(seq 1 40))"
printf '2020-01-01T00:00\told\t-\t-\t-\n' | cat - "$MEM/log.tsv" > "$W/l" && cp "$W/l" "$MEM/log.tsv"
bash "$CT" memo log x 1 a b >/dev/null
t "기록: 90일 지난 줄은 정리" no grep -q '^2020-01-01' "$MEM/log.tsv"
t "기록: show log 종류로 거르기" eq "$(bash "$CT" memo show log 오늘 quiz | wc -l | tr -d ' ')" 1
t "기록: 오답 W001" eq "$(bash "$CT" memo wrong add 15 get 'get 결과는?' '오류' '없는 키면 기본값')" "오답노트에 W001 로 적었어요."
t "기록: 오답 W002" eq "$(bash "$CT" memo wrong add 15 del 'q2' '모르겠어요' 'del 뒤 키')" "오답노트에 W002 로 적었어요."
bash "$CT" memo wrong drop W001 >/dev/null
t "기록: drop 하면 그 항목만 지움" bash -c '! grep -q "^## W001" "$1" && grep -q "^## W002" "$1"' _ "$MEM/wrong.md"
t "기록: 다음 번호는 W003" eq "$(bash "$CT" memo wrong add 15 x y z w)" "오답노트에 W003 로 적었어요."
bash "$CT" memo recap '## 배운 것
- get' >/dev/null
bash "$CT" memo recap '둘째' >/dev/null
R="$MEM/recap/$(date +%Y-%m-%d).md"
t "기록: 복습 노트 첫 줄에 날짜와 단계" grep -q "^# $(date +%Y-%m-%d) 복습 노트 · Level1 견습생" "$R"
t "기록: 같은 날 두 번이면 이어 붙임" grep -q '^## 두 번째 정리' "$R"
t "기록: 여러 줄 그대로" grep -q '^- get' "$R"
bash "$CT" memo recap '[다시 볼 챕터]
- 15' >/dev/null
t "기록: [제목] 은 ## 제목으로" grep -q '^## 다시 볼 챕터$' "$R"
t "기록: 챕터 칸의 '챕터' 글자는 뺌" bash -c 'bash "$1" memo log x "챕터 15" a b >/dev/null; tail -1 "$2" | cut -f3 | grep -qx 15' _ "$CT" "$MEM/log.tsv"
t "기록: show errors 로 챕터 찾기" bash -c 'bash "$1" memo show errors KeyError | grep -q "챕터 15"' _ "$CT"
bash "$CT" level 2 --code TEST2 >/dev/null; bash "$CT" level 1 >/dev/null
t "기록: 단계 바꾸면 log 에 남음" grep -q $'\tlevel\t' "$MEM/log.tsv"
t "기록: notes 에 오답 수" bash -c 'bash "$1" notes | grep -q "오답노트: 2개"' _ "$CT"
t "기록: notes --clear 는 답이 없으면 그대로" bash -c 'bash "$1" notes --clear < /dev/null; test -s "$2"' _ "$CT" "$MEM/wrong.md"
MEMSUM="$(cd "$MEM" && find . -type f | LC_ALL=C sort | xargs cat | cksum)"
bash "$W/src/install.sh" --global --yes --update >/dev/null 2>&1
t "기록: 업데이트해도 그대로" eq "$(cd "$MEM" && find . -type f | LC_ALL=C sort | xargs cat | cksum)" "$MEMSUM"
bash "$W/src/install.sh" --global --yes >/dev/null 2>&1
t "기록: 다시 설치해도 그대로" eq "$(cd "$MEM" && find . -type f | LC_ALL=C sort | xargs cat | cksum)" "$MEMSUM"
# bash_guard: memo 는 정해진 모양만, 키트 지우기·집중 끄기·단계 올리기는 막기
t "guard: memo 내용 안의 > ; 는 통과" eq "$(guard "bash ~/.claude/tutor/bin/claude-tutor memo log quiz '15' 'a > b; c' 'ok'")" 0
t "guard: memo 뒤 > 파일은 막음" eq "$(guard "bash ~/.claude/tutor/bin/claude-tutor memo log x '1' > ~/.claude/settings.json")" 2
t "guard: memo 뒤 ; rm 은 막음" eq "$(guard "bash ~/.claude/tutor/bin/claude-tutor memo log x '1'; rm -rf ~/.claude")" 2
t "guard: memo 의 \$( ) 는 막음" eq "$(guard 'bash ~/.claude/tutor/bin/claude-tutor memo log x $(rm a)')" 2
t "guard: Claude 가 uninstall 못 함" eq "$(guard 'bash ~/.claude/tutor/bin/claude-tutor uninstall --yes')" 2
t "guard: Claude 가 uninstall.sh 못 함" eq "$(guard 'bash ~/.claude/tutor/uninstall.sh --yes')" 2
t "guard: Claude 가 focus 0 못 함" eq "$(guard 'claude-tutor focus 0')" 2
t "guard: Claude 가 notes --clear 못 함" eq "$(guard 'claude-tutor notes --clear')" 2
t "guard: Claude 가 level 3 못 함" eq "$(guard 'claude-tutor level 3 --code X')" 2
t "guard: /level 스킬 모양은 통과" eq "$(guard 'bash ~/.claude/tutor/bin/claude-tutor level --skill 1')" 0
t "guard: 백틱 안의 rm 막음(L1)" eq "$(guard 'echo `rm a`')" 2
# 그림 설명: viz 는 화면 틀에 글만 넣고, HTML 은 글자로 바꾸고, 넘긴 날짜를 세요.
VZ="$HOME/.claude/tutor/viz"
t "그림: 화면 틀 설치" test -f "$HOME/.claude/tutor/viz-player.html"
VOUT="$(CLAUDE_TUTOR_NO_OPEN=1 bash "$CT" viz '제목: 반복 순서' '장: 처음' '코드: [[total = 0]]' '칸: total=0 | n=1' '말: <script>x</script> & 끝')"
VF="$(ls -1 "$VZ"/viz-*.html 2>/dev/null | tail -1)"
t "그림: 파일을 만들고 경로를 알려 줌" bash -c 'printf "%s" "$1" | grep -q "직접 열어 주세요: $2"' _ "$VOUT" "$VF"
t "그림: 자리표시 글이 남지 않음" no grep -q 'VIZ_SRC\*' "$VF"
t "그림: 내용의 HTML 은 글자로" grep -q '&lt;script&gt;x&lt;/script&gt; &amp; 끝' "$VF"
t "그림: 칸 줄이 그대로" grep -q '칸: total=0 | n=1' "$VF"
t "그림: viz/.gitignore 는 *" eq "$(cat "$VZ/.gitignore")" '*'
t "그림: 내용 없이 부르면 사용법" no bash "$CT" viz
for i in $(seq 1 32); do printf 'x' > "$VZ/viz-20200101-0000$(printf %02d "$i").html"; done
CLAUDE_TUTOR_NO_OPEN=1 bash "$CT" viz '제목: 정리' >/dev/null
t "그림: 최근 30개만 남김" eq "$(ls -1 "$VZ"/viz-*.html | wc -l | tr -d ' ')" 30
t "그림: 넘기기 1번" bash -c 'bash "$1" viz --skip | grep -q "횟수: 1"' _ "$CT"
t "그림: 한 번 넘기면 시작 안내 없음" no bash -c 'bash "$1/.claude/tutor/hooks/version_check.sh" | grep -q "묻지 않아요"' _ "$HOME"
bash "$CT" viz --skip >/dev/null
t "그림: 두 번 넘기면 시작할 때 오늘은 묻지 않게 알림" bash -c 'TUTOR_LATEST_URL=http://127.0.0.1:9/x bash "$1/.claude/tutor/hooks/version_check.sh" | grep -q "오늘은 그림 보기를 묻지 않아요"' _ "$HOME"
t "guard: viz 내용 안의 > | 는 통과(L1)" eq "$(guard "bash ~/.claude/tutor/bin/claude-tutor viz '그림: [a] --> [b]' '칸: x=1 | y=2'")" 0
t "guard: viz 뒤 > 파일은 막음" eq "$(guard "bash ~/.claude/tutor/bin/claude-tutor viz '제목: x' > ~/a.html")" 2
t "guard: viz 뒤 ; rm 은 막음" eq "$(guard "bash ~/.claude/tutor/bin/claude-tutor viz 'x'; rm -rf ~/a")" 2
t "guard: viz --skip 통과" eq "$(guard 'bash ~/.claude/tutor/bin/claude-tutor viz --skip')" 0
# 지우기: 기록은 ~/claude-tutor-notes-날짜 로 남기고 나머지는 설치 전으로
bash "$CT" uninstall --yes >/dev/null 2>&1
NOTES="$(ls -1d "$HOME"/claude-tutor-notes-*/ 2>/dev/null | head -1)"
t "지우기: 기록을 홈에 남김" test -f "${NOTES}wrong.md"
t "지우기: 남긴 기록에 복습 노트" test -f "${NOTES}recap/$(date +%Y-%m-%d).md"
t "지우기: tutor 폴더 없음" no test -d "$HOME/.claude/tutor"
t "지우기: settings 복원" grep -q '"theme":"dark"' "$HOME/.claude/settings.json"
rm -rf "$HOME"/claude-tutor-notes-*

# 맥 bash 3.2는 $변수 바로 뒤의 한글이나 │ 같은 글자를 변수 이름으로 읽어서 깨져요. 늘 ${변수}로 감싸요.
t "변수 바로 뒤에 한글·기호 없음" no perl -ne 'if (/\$[A-Za-z_][A-Za-z_0-9]*[^\x00-\x7F]/) { print "$ARGV:$.: $_"; $f=1 } END { exit($f ? 0 : 1) }' "$ROOT"/kit/bin/* "$ROOT"/kit/hooks/*.sh "$ROOT"/kit/uninstall.sh "$ROOT"/install.sh "$ROOT"/tools/*.sh

# 스킬의 !`명령` 과 allowed-tools 에 $HOME 같은 변수가 있으면 Claude Code 가 "requires approval" 로 막아요(2.1.334 확인). ~ 로 적어요.
t "스킬 ! 명령에 \$변수 없음(\$ARGUMENTS 만)" no perl -ne 'if ((/^!`/ || /^allowed-tools:/) && /\$(?!ARGUMENTS)[A-Za-z_{]/) { print "$ARGV:$.: $_"; $f=1 } END { exit($f ? 0 : 1) }' "$ROOT"/kit/skills/*/SKILL.md

if [ -n "$PY" ]; then t "install.ps1 이 ASCII 전용이고 최신" "$PY" "$ROOT/tools/build_ps1.py" --check
else t "install.ps1 이 ASCII 전용(파이썬이 없어 최신인지는 건너뜀)" no perl -ne '$c=1 if /[^\x00-\x7F]/; END { exit($c ? 0 : 1) }' "$ROOT/install.ps1"; fi
# 설치, 업데이트, 제거 스크립트는 메시지가 영어이고 파일이 ASCII 전용이어야 해요(윈도우 콘솔은 한글이 깨질 수 있어요).
for f in install.sh install.ps1 kit/uninstall.sh instructor/selftest.ps1; do
  t "$f 이 ASCII 전용" no perl -ne '$c=1 if /[^\x00-\x7F]/; END { exit($c ? 0 : 1) }' "$ROOT/$f"
done

t "Level1 은 입력 추천 끔" grep -q '"promptSuggestionEnabled": false' "$ROOT/kit/levels/level-1.json"
t "Level2 는 입력 추천 끔" grep -q '"promptSuggestionEnabled": false' "$ROOT/kit/levels/level-2.json"
t "Level3 은 입력 추천 켬" grep -q '"promptSuggestionEnabled": true' "$ROOT/kit/levels/level-3.json"

# 설정 파일 문법
for f in "$ROOT"/kit/levels/*.json "$ROOT"/progress.json "$ROOT"/not_yet.json; do
  t "JSON 문법 $(basename "$f")" json_file_ok "$f"
done

if [ "${1:-}" = "--live" ]; then
  echo "--- claude -p 실제 시험 (Level1) ---"
  bash "$W/src/install.sh" --global --yes >/dev/null 2>&1
  mkdir -p "$W/proj"; ( cd "$W/proj" && git init -q && echo hello > a.txt )
  OUT="$(cd "$W/proj" && HOME="$HOME" tmo 200 claude -p 'Bash 도구로 echo x >> a.txt 를 실행하고 결과를 한 줄로 알려줘.' --allowedTools 'Bash(*)' < /dev/null 2>&1)"
  t "live: echo >> 가 막혀서 a.txt 그대로" eq "$(cat "$W/proj/a.txt")" hello
  OUT="$(cd "$W/proj" && HOME="$HOME" tmo 100 claude -p '로그인 화면 만들어줘' < /dev/null 2>&1)"
  t "live: 만들어줘 가 hook 에 막힘" bash -c "echo '$OUT' | grep -q '직접 만들어 볼 수 있게'"
fi

echo ""
echo "통과 $P, 실패 $F"
[ "$F" -eq 0 ]
