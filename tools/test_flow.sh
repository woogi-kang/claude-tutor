#!/usr/bin/env bash
# 전체 흐름 시험: 릴리스 압축 파일로 설치, 단계 전환, 집중 모드, 업데이트, 재설치, 제거를 가짜 HOME에서 끝까지 돌려요.
# 기준: 제거 뒤 ~/.claude 와 셸 설정 파일이 설치 전과 글자 하나까지 같아야 해요.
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
snap() { ( cd "$1" && find .claude .bashrc .zshrc .bash_profile .profile -type f 2>/dev/null | LC_ALL=C sort | while read -r f; do printf '%s %s\n' "$(sha256 "$f" | cut -c1-16)" "$f"; done ); }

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

# 2. 수강생 HOME: 원래 쓰던 설정과 같은 이름의 스킬까지 있어요.
export HOME="$W/home"; mkdir -p "$HOME/.claude/skills/hint" "$HOME/.claude/skills/mine"
echo '{"theme":"dark","model":"sonnet"}' > "$HOME/.claude/settings.json"
printf '내 규칙\n두 번째 줄\n' > "$HOME/.claude/CLAUDE.md"
echo "내 힌트 스킬" > "$HOME/.claude/skills/hint/SKILL.md"
echo "내 스킬" > "$HOME/.claude/skills/mine/SKILL.md"
echo '{"x":1}' > "$HOME/.claude/settings.local.json"
printf 'alias ll="ls -l"\n' > "$HOME/.bashrc"; printf 'export A=1\n' > "$HOME/.zshrc"; printf '# profile\n' > "$HOME/.profile"
BEFORE="$(snap "$HOME")"
CT="$HOME/.claude/tutor/bin/claude-tutor"

# 3. 묻는 창에서 답이 없으면 아무것도 바꾸지 않아요.
bash "$R1/install.sh" < /dev/null >/dev/null 2>&1
t "답이 없으면 설치 취소, 파일 그대로" eq "$(snap "$HOME")" "$BEFORE"

# 4. 설치
OUT="$(bash "$R1/install.sh" --yes 2>&1)"
t "설치 끝 안내에 Level1" bash -c "printf '%s' \"\$1\" | grep -q '0.1.0 · Level1'" _ "$OUT"
t "check 통과" bash "$CT" check
t "VERSION 0.1.0" eq "$(cat "$HOME/.claude/tutor/VERSION")" 0.1.0
t "내 스킬 mine 은 그대로" grep -q '내 스킬' "$HOME/.claude/skills/mine/SKILL.md"
t "settings.local.json 은 그대로" grep -q '"x":1' "$HOME/.claude/settings.local.json"
t "같은 이름 스킬 hint 는 백업" grep -rq '내 힌트 스킬' "$HOME/.claude/tutor/backup"
t "learned.md 깔림" test -s "$HOME/.claude/tutor/learned.md"
t "CLAUDE.md 가 learned.md 를 불러요" grep -q '@~/.claude/tutor/learned.md' "$HOME/.claude/CLAUDE.md"

# 5. 단계 전환
t "level 4 거부" no bash "$CT" level 4
t "level abc 거부" no bash "$CT" level abc
t "코드 없이 올리기 거부" no bash "$CT" level 3
t "틀린 코드 거부" no bash "$CT" level 3 --code FLOW2
t "거부 뒤에도 Level1" eq "$(cat "$HOME/.claude/tutor/level")" 1
t "Level3 로 바로 올리기" bash "$CT" level 3 --code FLOW3
t "Level3 settings" cmp -s "$HOME/.claude/settings.json" "$HOME/.claude/tutor/levels/level-3.json"
t "Level2 로 내리기는 코드 없이" bash "$CT" level 2
t "Level3 로 다시 올리려면 코드" no bash "$CT" level 3
t "Level2 settings" cmp -s "$HOME/.claude/settings.json" "$HOME/.claude/tutor/levels/level-2.json"
t "status 에 Level2" bash -c "bash '$CT' status | grep -q Level2"
t "check 통과(Level2)" bash "$CT" check

# 6. 집중 모드
t "focus 숫자 아니면 거부" no bash "$CT" focus abc
bash "$CT" focus 30 >/dev/null
t "집중 중 질문 막힘" eq "$(printf '{"prompt":"p 태그가 뭐예요"}' | bash "$HOME/.claude/tutor/hooks/prompt_gate.sh" >/dev/null 2>&1; echo $?)" 2
t "status 에 집중 모드" bash -c "bash '$CT' status | grep -q '집중 모드'"
bash "$CT" focus 0 >/dev/null
t "집중 끝나면 통과" eq "$(printf '{"prompt":"p 태그가 뭐예요"}' | bash "$HOME/.claude/tutor/hooks/prompt_gate.sh" >/dev/null 2>&1; echo $?)" 0

# 7. 업데이트: 새 버전 압축을 만들어 update 로 깔아요. 단계와 원래 파일 백업은 그대로예요.
cp -R "$W/src" "$W/src2"; echo "# 새 버전 표시" >> "$W/src2/kit/CLAUDE.md"
( cd "$W/src2" && bash tools/release.sh 0.1.1 >/dev/null 2>&1 )
mkdir -p "$W/rel2" && tar xzf "$W/src2/dist/claude-tutor.tar.gz" -C "$W/rel2"
echo "0.1.1" > "$W/LATEST"
VC="$(TUTOR_LATEST_URL="$(fileurl "$W/LATEST")" bash "$HOME/.claude/tutor/hooks/version_check.sh")"
t "옛 버전이면 시작 줄에 업데이트 안내" bash -c "printf '%s' \"\$1\" | grep -q '새 버전 0.1.1'" _ "$VC"
t "check 가 최신 버전을 알려 줘요" bash -c "bash '$CT' check | grep -q '최신 0.1.1'"
CLAUDE_TUTOR_SRC="$W/rel2/claude-tutor" bash "$CT" update >/dev/null 2>&1
t "업데이트 뒤 VERSION 0.1.1" eq "$(cat "$HOME/.claude/tutor/VERSION")" 0.1.1
t "업데이트 뒤 Level2 유지" eq "$(cat "$HOME/.claude/tutor/level")" 2
t "업데이트 뒤 settings 는 Level2" cmp -s "$HOME/.claude/settings.json" "$HOME/.claude/tutor/levels/level-2.json"
t "업데이트 뒤 새 CLAUDE.md" grep -q '새 버전 표시' "$HOME/.claude/CLAUDE.md"
VC="$(TUTOR_LATEST_URL="$(fileurl "$W/LATEST")" bash "$HOME/.claude/tutor/hooks/version_check.sh")"
t "최신이면 업데이트 안내 없음" no bash -c "printf '%s' \"\$1\" | grep -q '새 버전'" _ "$VC"
t "업데이트 뒤 check 통과" bash "$CT" check

# 8. 여러 번 다시 설치해도 PATH 줄은 하나
bash "$W/rel2/claude-tutor/install.sh" --yes >/dev/null 2>&1
bash "$W/rel2/claude-tutor/install.sh" --yes >/dev/null 2>&1
t "PATH 줄 하나(.bashrc)" eq "$(grep -c 'claude-tutor begin' "$HOME/.bashrc")" 1
t "PATH 줄 하나(.zshrc)" eq "$(grep -c 'claude-tutor begin' "$HOME/.zshrc")" 1
t "새 셸에서 claude-tutor 를 찾아요" bash -c "HOME='$HOME' bash -ic 'command -v claude-tutor' 2>/dev/null | grep -q tutor/bin"

# 9. 제거: 설치 전과 똑같이
bash "$CT" uninstall --yes >/dev/null 2>&1
AFTER="$(snap "$HOME")"
t "제거 뒤 설치 전과 글자까지 같아요" eq "$AFTER" "$BEFORE"
[ "$AFTER" = "$BEFORE" ] || diff <(echo "$BEFORE") <(echo "$AFTER")
t "제거 뒤 tutor 폴더 없음" no test -e "$HOME/.claude/tutor"
t "제거 뒤 output-styles/tutor.md 없음" no test -e "$HOME/.claude/output-styles/tutor.md"

# 10. 처음부터 아무 설정도 없던 수강생
export HOME="$W/home2"; mkdir -p "$HOME"
bash "$R1/install.sh" --yes >/dev/null 2>&1
t "빈 HOME 설치 check 통과" bash "$HOME/.claude/tutor/bin/claude-tutor" check
bash "$HOME/.claude/tutor/bin/claude-tutor" uninstall --yes >/dev/null 2>&1
t "빈 HOME 제거 뒤 남은 파일 없음" eq "$(find "$HOME/.claude" -type f 2>/dev/null | wc -l | tr -d ' ')" 0
t "빈 HOME 제거 뒤 설치가 만든 셸 파일 없음" eq "$(ls -A "$HOME" | grep -c "^\.bash")" 0

# 11. 백업 남기고 지우기
export HOME="$W/home3"; mkdir -p "$HOME/.claude"; echo '{"a":1}' > "$HOME/.claude/settings.json"
bash "$R1/install.sh" --yes >/dev/null 2>&1
bash "$HOME/.claude/tutor/bin/claude-tutor" uninstall --yes --keep-backup >/dev/null 2>&1
t "--keep-backup 이면 백업 폴더 남음" test -d "$HOME/.claude/tutor/backup"
t "--keep-backup 이어도 settings 복원" grep -q '"a":1' "$HOME/.claude/settings.json"

echo ""; echo "통과 $P, 실패 $F"
[ "$F" -eq 0 ]
