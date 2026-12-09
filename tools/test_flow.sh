#!/usr/bin/env bash
# 전체 흐름 시험: 수강생처럼 수업 폴더로 들어가 한 줄 설치를 실행하고, 단계 전환, 집중 모드,
# 같은 줄 다시 실행으로 업데이트, 제거까지 가짜 HOME(띄어 쓴 이름)에서 끝까지 돌려요.
# 기준: 전역 ~/.claude 와 셸 설정은 내내 그대로이고, 제거 뒤 수업 폴더도 설치 전과 글자 하나까지 같아야 해요.
# 사용: bash tools/test_flow.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/tools/testlib.sh"
W="$(mktemp -d)"; cp -R "$ROOT" "$W/src"; rm -rf "$W/src/.git"
bash "$W/src/tools/set_gate.sh" 2 FLOW2 >/dev/null; bash "$W/src/tools/set_gate.sh" 3 FLOW3 >/dev/null
export SHELL=/bin/bash
P=0; F=0
t() { local name="$1"; shift; if "$@" >/dev/null 2>&1; then P=$((P+1)); echo "통과  $name"; else F=$((F+1)); echo "실패  $name"; fi; }
no() { ! "$@"; }
eq() { [ "$1" = "$2" ]; }
snap() { ( cd "$1" && find .claude .bashrc .zshrc .bash_profile .profile practice -type f 2>/dev/null | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$(sha256 "$f" | cut -c1-16)" "$f"; done ); }
gsnap() { ( cd "$1" && find .claude .bashrc .zshrc .bash_profile .profile -type f 2>/dev/null | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$(sha256 "$f" | cut -c1-16)" "$f"; done ); }

# 1. 릴리스 파일 만들기 (GitHub Actions와 같은 스크립트)
( cd "$W/src" && bash tools/release.sh 0.1.0 >/dev/null 2>&1 )
D="$W/src/dist"
t "릴리스 압축 파일" test -s "$D/claude-tutor.tar.gz"
t "체크섬이 맞아요" bash -c "cd '$D' && { sha256sum -c SHA256SUMS 2>/dev/null || shasum -a 256 -c SHA256SUMS; }"
t "LATEST 는 버전 한 줄" eq "$(cat "$D/LATEST")" 0.1.0
t "압축 안에 GATE_CODES 없음" no bash -c "tar tzf '$D/claude-tutor.tar.gz' | grep -q GATE_CODES"
t "압축 안에 learned.md" bash -c "tar tzf '$D/claude-tutor.tar.gz' | grep -q 'claude-tutor/learned.md'"
mkdir -p "$W/rel1" && tar xzf "$D/claude-tutor.tar.gz" -C "$W/rel1"
R1="$W/rel1/claude-tutor"

# 2. 수강생 HOME: 이미 Claude를 쓰던 수강생이에요. 전역 설정, 같은 이름의 스킬, 수업 폴더의 파일이 있어요.
#    윈도우 사용자 이름처럼 HOME 에 띄어쓰기가 있어요(C:\Users\Kim Minsu).
export HOME="$W/Kim Minsu"; mkdir -p "$HOME/.claude/skills/hint" "$HOME/.claude/skills/mine"
echo '{"theme":"dark","model":"opus"}' > "$HOME/.claude/settings.json"
printf '내 규칙\n두 번째 줄\n' > "$HOME/.claude/CLAUDE.md"
echo "내 힌트 스킬" > "$HOME/.claude/skills/hint/SKILL.md"
echo "내 스킬" > "$HOME/.claude/skills/mine/SKILL.md"
printf 'alias ll="ls -l"\n' > "$HOME/.bashrc"; printf 'export A=1\n' > "$HOME/.zshrc"; printf '# profile\n' > "$HOME/.profile"
PR="$HOME/practice"; mkdir -p "$PR/ch12"; echo 'print("hi")' > "$PR/main.py"
BEFORE="$(snap "$HOME")"; GBEFORE="$(gsnap "$HOME")"
CT="$PR/.claude/tutor/bin/claude-tutor"
inst() { ( cd "$1" && bash "$2/install.sh" "${@:3}" ); }

# 3. 홈 폴더에서 바로 실행하면 막고, 수업 폴더로 들어가라고 알려 줘요.
OUT="$(inst "$HOME" "$R1" --yes 2>&1)"
t "홈 폴더에서 실행: 설치 막음" no test -e "$HOME/.claude/tutor"
t "홈 폴더에서 실행: 수업 폴더 안내" bash -c "printf '%s' \"\$1\" | grep -q 'cd ~/practice'" _ "$OUT"
t "홈 폴더에서 실행: 아무것도 안 바뀜" eq "$(snap "$HOME")" "$BEFORE"
# 묻는 창에서 답이 없으면 아무것도 바꾸지 않아요.
inst "$PR" "$R1" < /dev/null >/dev/null 2>&1
t "답이 없으면 설치 취소, 파일 그대로" eq "$(snap "$HOME")" "$BEFORE"

# 4. 수업 폴더에서 설치 (옵션 없이 = 지금 폴더)
OUT="$(inst "$PR" "$R1" --yes 2>&1)"
t "지금 폴더에 설치" test -f "$PR/.claude/tutor/level"
t "설치 끝 안내에 Level1" bash -c "printf '%s' \"\$1\" | grep -q '0.1.0 - Level1'" _ "$OUT"
t "설치 끝 안내에 폴더 믿기" bash -c "printf '%s' \"\$1\" | grep -q 'trust this folder'" _ "$OUT"
t "전역 ~/.claude 와 셸 설정 그대로" eq "$(gsnap "$HOME")" "$GBEFORE"
t "check 통과" bash "$CT" check
t "VERSION 0.1.0" eq "$(cat "$PR/.claude/tutor/VERSION")" 0.1.0
t "기본 모델 sonnet" eq "$(json_get "$PR/.claude/settings.json" model)" sonnet
t "settings 경로는 ~/practice 모양(HOME 의 띄어쓰기와 상관없음)" grep -q '"bash ~/practice/.claude/tutor/bin/statusline.sh"' "$PR/.claude/settings.json"
t "hook 경로는 \$HOME/practice 모양" grep -qF 'bash \"$HOME/practice/.claude/tutor/hooks/prompt_gate.sh\"' "$PR/.claude/settings.json"
t "스킬이 ~/practice 명령을 불러요" grep -q 'bash ~/practice/.claude/tutor/bin/claude-tutor memo' "$PR/.claude/skills/wrapup/SKILL.md"
t "CLAUDE.md 가 폴더 learned.md 를 불러요" grep -q '@~/practice/.claude/tutor/learned.md' "$PR/.claude/CLAUDE.md"
t "learned.md 깔림" test -s "$PR/.claude/tutor/learned.md"
t "설정 파일에 ~/.claude 경로 없음" no grep -rlE '(~|\$HOME)/\.claude' "$PR/.claude/settings.json" "$PR/.claude/CLAUDE.md" "$PR/.claude/skills" "$PR/.claude/tutor/hooks" "$PR/.claude/tutor/bin"
# settings.json 의 명령을 Claude Code 처럼 bash -c 로 돌려요.
UPS="$(json_get "$PR/.claude/settings.json" hooks UserPromptSubmit 0 hooks 0 command)"
SLC="$(json_get "$PR/.claude/settings.json" statusLine command)"
SSC="$(json_get "$PR/.claude/settings.json" hooks SessionStart 0 hooks 0 command)"
t "settings hook: 만들어줘 막음" eq "$(printf '{"prompt":"로그인 화면 만들어줘"}' | bash -c "$UPS" >/dev/null 2>&1; echo $?)" 2
t "settings 상태줄: Level1" bash -c 'printf "{}" | bash -c "$1" | grep -q "Level1"' _ "$SLC"
t "settings 시작 줄: Level1" bash -c 'TUTOR_LATEST_URL=file:///nonexistent bash -c "$1" < /dev/null | grep -q "Level1"' _ "$SSC"
t "memo 명령(스킬 모양) 동작" bash -c "cd '$PR/ch12' && bash ~/practice/.claude/tutor/bin/claude-tutor memo log hint 12 'x' 'y'"

# 하위 폴더에서 다시 실행하면 두 번째 키트를 만들지 않고 위 폴더를 알려 줘요.
OUT="$(inst "$PR/ch12" "$R1" --yes 2>&1)"
t "하위 폴더에서 실행: 막음(키트를 따로 깔지 않음)" no test -e "$PR/ch12/.claude/tutor"
t "하위 폴더에서 실행: 설치된 폴더 안내" bash -c "printf '%s' \"\$1\" | grep -q 'already installed in'" _ "$OUT"

# 5. 단계 전환
t "level 4 거부" no bash "$CT" level 4
t "코드 없이 올리기 거부" no bash "$CT" level 3
t "틀린 코드 거부" no bash "$CT" level 3 --code FLOW2
t "Level3 로 바로 올리기" bash "$CT" level 3 --code FLOW3
t "Level3 settings" cmp -s "$PR/.claude/settings.json" "$PR/.claude/tutor/levels/level-3.json"
t "Level2 로 내리기는 코드 없이" bash "$CT" level 2
t "Level2 settings" cmp -s "$PR/.claude/settings.json" "$PR/.claude/tutor/levels/level-2.json"
t "Level2 도 기본 모델 sonnet" eq "$(json_get "$PR/.claude/settings.json" model)" sonnet

# 6. 집중 모드
bash "$CT" focus 30 >/dev/null
t "집중 중 질문 막힘" eq "$(printf '{"prompt":"p 태그가 뭐예요"}' | bash -c "$UPS" >/dev/null 2>&1; echo $?)" 2
bash "$CT" focus 0 >/dev/null
t "집중 끝나면 통과" eq "$(printf '{"prompt":"p 태그가 뭐예요"}' | bash -c "$UPS" >/dev/null 2>&1; echo $?)" 0

# 7. 업데이트: 새 버전을 만들고, 수강생처럼 같은 폴더에서 같은 한 줄을 다시 실행해요.
cp -R "$W/src" "$W/src2"; echo "# 새 버전 표시" >> "$W/src2/kit/CLAUDE.md"
( cd "$W/src2" && bash tools/release.sh 0.1.1 >/dev/null 2>&1 )
mkdir -p "$W/rel2" && tar xzf "$W/src2/dist/claude-tutor.tar.gz" -C "$W/rel2"
echo "0.1.1" > "$W/LATEST"
VC="$(TUTOR_LATEST_URL="$(fileurl "$W/LATEST")" bash -c "$SSC" < /dev/null)"
t "옛 버전이면 시작 줄에 업데이트 안내" bash -c "printf '%s' \"\$1\" | grep -q -- '-> 0.1.1'" _ "$VC"
# npx 가 있으면 npm 명령, 없으면 설치 한 줄을 안내해요.
if command -v npx >/dev/null 2>&1; then
  t "업데이트 안내에 npx 명령" bash -c "printf '%s' \"\$1\" | grep -q 'npx claude-tutor@latest update'" _ "$VC"
else
  t "업데이트 안내에 설치 한 줄" bash -c "printf '%s' \"\$1\" | grep -q 'releases/latest/download/install.sh | bash'" _ "$VC"
fi
t "업데이트 안내에 claude-tutor update 없음" no bash -c "printf '%s' \"\$1\" | grep -q 'claude-tutor update'" _ "$VC"
json_str_ok "$VC" >/dev/null 2>&1; t "시작 줄은 올바른 JSON" json_str_ok "$VC"
OUT="$(inst "$PR" "$W/rel2/claude-tutor" --yes 2>&1)"
t "다시 실행하면 업데이트라고 알려 줘요" bash -c "printf '%s' \"\$1\" | grep -q 'Updating claude-tutor 0.1.0 -> 0.1.1'" _ "$OUT"
t "업데이트 뒤 VERSION 0.1.1" eq "$(cat "$PR/.claude/tutor/VERSION")" 0.1.1
t "업데이트 뒤 Level2 유지" eq "$(cat "$PR/.claude/tutor/level")" 2
t "업데이트 뒤 settings 는 Level2" cmp -s "$PR/.claude/settings.json" "$PR/.claude/tutor/levels/level-2.json"
t "업데이트 뒤 새 CLAUDE.md" grep -q '새 버전 표시' "$PR/.claude/CLAUDE.md"
t "업데이트 뒤 학습 기록 그대로" grep -q "$(printf '\thint\t')" "$PR/.claude/tutor/memory/log.tsv"
VC="$(TUTOR_LATEST_URL="$(fileurl "$W/LATEST")" bash -c "$SSC" < /dev/null)"
t "최신이면 업데이트 안내 없음" no bash -c "printf '%s' \"\$1\" | grep -q 'Update available'" _ "$VC"
# claude-tutor update 명령도 같은 일을 해요(띄어 쓴 HOME 에서도).
CLAUDE_TUTOR_SRC="$W/rel2/claude-tutor" bash "$CT" update >/dev/null 2>&1
t "claude-tutor update 도 폴더에 다시 설치" bash "$CT" check
t "업데이트 내내 전역 설정 그대로" eq "$(gsnap "$HOME")" "$GBEFORE"

# 8. 제거: 수업 폴더도 설치 전과 똑같이
( cd "$PR" && bash .claude/tutor/uninstall.sh --yes ) >/dev/null 2>&1
rm -rf "$PR"/claude-tutor-notes-*   # --yes 는 공부 기록을 남겨요. 비교에서 빼요.
AFTER="$(snap "$HOME")"
t "제거 뒤 설치 전과 글자까지 같아요" eq "$AFTER" "$BEFORE"
[ "$AFTER" = "$BEFORE" ] || diff <(echo "$BEFORE") <(echo "$AFTER")
t "제거 뒤 폴더의 .claude 없음" no test -e "$PR/.claude"

# 9. 다른 수업 폴더에 따로 설치하면 단계와 기록도 따로예요.
mkdir -p "$HOME/js-basics" "$HOME/profile"
inst "$HOME/js-basics" "$R1" --yes >/dev/null 2>&1; inst "$HOME/profile" "$R1" --yes >/dev/null 2>&1
bash "$HOME/js-basics/.claude/tutor/bin/claude-tutor" level 2 --code FLOW2 >/dev/null 2>&1
t "폴더마다 단계가 따로" eq "$(cat "$HOME/js-basics/.claude/tutor/level"):$(cat "$HOME/profile/.claude/tutor/level")" 2:1
t "두 폴더 설치 뒤에도 전역 설정 그대로" eq "$(gsnap "$HOME")" "$GBEFORE"
bash "$HOME/js-basics/.claude/tutor/uninstall.sh" --yes >/dev/null 2>&1; bash "$HOME/profile/.claude/tutor/uninstall.sh" --yes >/dev/null 2>&1

# 10. 처음부터 아무 설정도 없던 수강생: 홈에는 아무것도 생기지 않아요.
export HOME="$W/home2"; mkdir -p "$HOME/practice"
inst "$HOME/practice" "$R1" --yes >/dev/null 2>&1
t "빈 HOME 폴더 설치 check 통과" bash "$HOME/practice/.claude/tutor/bin/claude-tutor" check
t "빈 HOME: 홈에 .claude 도 셸 파일도 안 생김" eq "$(ls -A "$HOME")" practice
bash "$HOME/practice/.claude/tutor/uninstall.sh" --yes >/dev/null 2>&1
t "빈 HOME 제거 뒤 폴더에 남은 파일 없음" eq "$(find "$HOME/practice" -type f 2>/dev/null | wc -l | tr -d ' ')" 0


echo ""; echo "통과 $P, 실패 $F"
[ "$F" -eq 0 ]
