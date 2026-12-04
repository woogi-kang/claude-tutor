#!/usr/bin/env bash
# npm CLI 시험: 레포를 npm 패키지로 묶어 설치하고, 수강생처럼 init, level, doctor, update, uninstall 을 끝까지 돌려요.
# 기준: 전역 ~/.claude 는 내내 그대로이고, 제거 뒤 수업 폴더도 설치 전과 글자 하나까지 같아야 해요.
# 사용: bash tools/test_npm.sh   (node 와 npm 이 있어야 해요)
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/tools/testlib.sh"
command -v npm >/dev/null 2>&1 || { echo "npm 이 없어서 건너뛰어요."; exit 0; }
# 맥의 임시 폴더(/var)는 /private/var 로 이어진 바로가기라서, 진짜 경로로 바꿔 써요(node 의 현재 폴더는 진짜 경로예요).
W="$(cd "$(mktemp -d)" && pwd -P)"; cp -R "$ROOT" "$W/src"; rm -rf "$W/src/.git" "$W/src/node_modules"
bash "$W/src/tools/set_gate.sh" 2 NPM2 >/dev/null
P=0; F=0
t() { local name="$1"; shift; if "$@" >/dev/null 2>&1; then P=$((P+1)); echo "통과  $name"; else F=$((F+1)); echo "실패  $name"; fi; }
no() { ! "$@"; }
has() { printf '%s' "$1" | grep -q -- "$2"; }
snap() { ( cd "$1" && find . -type f 2>/dev/null | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$(sha256 "$f" | cut -c1-16)" "$f"; done ); }

# 1. 패키지 버전은 VERSION 과 같아야 해요. 릴리스가 VERSION 을 바꾸면 package.json 도 같이 바뀌어요.
PV="$(json_get "$ROOT/package.json" version)"
t "package.json 버전 = VERSION ($PV)" [ "$PV" = "$(tr -d '\r\n' < "$ROOT/VERSION")" ]

# 2. 묶기: 들어갈 파일만 들어가요.
( cd "$W/src" && npm pack -q --pack-destination "$W" >/dev/null 2>&1 )
TGZ="$(ls "$W"/claude-tutor-*.tgz 2>/dev/null | head -1)"
t "npm pack" test -s "$TGZ"
LIST="$(tar tzf "$TGZ" 2>/dev/null)"
t "패키지에 install.sh" has "$LIST" 'package/install.sh'
t "패키지에 kit/hooks" has "$LIST" 'package/kit/hooks/version_check.sh'
t "패키지에 learned.md" has "$LIST" 'package/learned.md'
t "패키지에 GATE_CODES 없음" no has "$LIST" 'GATE_CODES'
t "패키지에 tools 없음" no has "$LIST" 'package/tools/'
t "패키지에 instructor 없음" no has "$LIST" 'package/instructor/'

# 3. 설치(npx 가 하는 것처럼 node_modules 에 풀어요). 가짜 HOME 은 띄어 쓴 이름이에요.
mkdir -p "$W/pkg" && ( cd "$W/pkg" && npm install -q --no-audit --no-fund "$TGZ" >/dev/null 2>&1 )
# 윈도우의 node 는 /tmp/... 같은 Git Bash 경로를 몰라서 C:/... 로 바꿔 넘겨요.
wp() { if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else printf '%s' "$1"; fi; }
CLI="$(wp "$W/pkg/node_modules/claude-tutor/cli/claude-tutor.js")"
t "패키지 설치" test -f "$CLI"
ct() { node "$CLI" "$@" 2>&1; }
# 시험에서는 npm 서버의 최신 버전을 보지 않아요(빈 값 = 확인 안 함). 짧은 명령 설치는 임시 폴더로 보내요.
export CLAUDE_TUTOR_LATEST=""
export NPM_CONFIG_PREFIX="$(wp "$W/g")"; mkdir -p "$W/g"
export HOME="$W/Kim Minsu"; export USERPROFILE="$(wp "$HOME")"
mkdir -p "$HOME/.claude"; echo '{"model":"opus"}' > "$HOME/.claude/settings.json"
PR="$HOME/practice"; mkdir -p "$PR/ch12"; echo 'print("hi")' > "$PR/main.py"
GBEFORE="$(snap "$HOME/.claude")"; BEFORE="$(snap "$PR")"

t "버전 표시" [ "$(ct --version)" = "$PV" ]
OUT="$(cd "$HOME" && ct init --yes)"
t "홈 폴더에서는 설치 안 함" has "$OUT" 'home folder'
t "홈 폴더에 .claude/tutor 없음" no test -d "$HOME/.claude/tutor"
OUT="$(cd "$PR" && ct status)"
t "설치 전 status 는 안내" has "$OUT" 'npx claude-tutor@latest init'
OUT="$(cd "$PR" && ct init </dev/null)"
t "물음에 답이 없으면 설치 안 함" has "$OUT" 'Install cancelled'
t "취소하면 폴더 그대로" [ "$(snap "$PR")" = "$BEFORE" ]
OUT="$(cd "$PR" && ct init --yes)"
t "init --yes 로 설치" test -f "$PR/.claude/tutor/VERSION"
t "끝 안내에 npx update" has "$OUT" 'npx claude-tutor@latest update'
t "하위 폴더에도 설정 복사" test -f "$PR/ch12/.claude/settings.json"
OUT="$(cd "$PR/ch12" && ct status)"
t "하위 폴더에서 status" has "$OUT" "claude-tutor $PV"
OUT="$(cd "$PR/ch12" && ct init --yes)"
t "하위 폴더 init 은 위 폴더를 알려 줘요" has "$OUT" 'already installed'
OUT="$(cd "$PR" && ct level 2)"
t "코드 없이 올리기 막힘" has "$OUT" '코드가 필요'
OUT="$(cd "$PR" && ct level 2 WRONG)"
t "틀린 코드 막힘" [ "$(cat "$PR/.claude/tutor/level")" = 1 ]
OUT="$(cd "$PR/ch12" && ct level 2 NPM2)"
t "맞는 코드로 Level2" [ "$(cat "$PR/.claude/tutor/level")" = 2 ]
t "하위 폴더 설정도 Level2" cmp -s "$PR/ch12/.claude/settings.json" "$PR/.claude/tutor/levels/level-2.json"
OUT="$(cd "$PR" && ct doctor)"; RC=$?
t "doctor 통과" [ "$RC" = 0 ]
t "doctor 에 설치 폴더" has "$OUT" "practice"

# 4. 업데이트: 새 버전 패키지를 만들어 같은 폴더에서 update 해요. 단계는 그대로예요.
cp -R "$W/src" "$W/src2"; echo "# npm 새 버전 표시" >> "$W/src2/kit/CLAUDE.md"; echo 0.1.1 > "$W/src2/VERSION"
mkdir -p "$W/v2"; ( cd "$W/src2" && npm pkg set version=0.1.1 >/dev/null 2>&1 && npm pack -q --pack-destination "$W/v2" >/dev/null 2>&1 )
mkdir -p "$W/pkg2" && ( cd "$W/pkg2" && npm install -q --no-audit --no-fund "$W"/v2/claude-tutor-0.1.1.tgz >/dev/null 2>&1 )
CLI2="$(wp "$W/pkg2/node_modules/claude-tutor/cli/claude-tutor.js")"
OUT="$(cd "$PR/ch12" && node "$CLI2" doctor 2>&1)"
t "doctor 가 새 버전을 알려 줘요" has "$OUT" 'run: claude-tutor update'
OUT="$(cd "$PR/ch12" && node "$CLI2" update 2>&1)"
t "update 로 0.1.1" [ "$(cat "$PR/.claude/tutor/VERSION")" = 0.1.1 ]
t "update 뒤 새 CLAUDE.md" grep -q 'npm 새 버전 표시' "$PR/.claude/CLAUDE.md"
t "update 뒤 단계 그대로" [ "$(cat "$PR/.claude/tutor/level")" = 2 ]

# 5. 짧은 명령: npm install -g 로 넣은 claude-tutor 를 PATH 에서 바로 써요.
#    윈도우는 npm 폴더 바로 아래, 맥과 리눅스는 bin 아래에 명령이 생겨요.
( cd "$W" && npm install -g -q --no-audit --no-fund "$TGZ" >/dev/null 2>&1 )
export PATH="$W/g/bin:$W/g:$PATH"
t "짧은 명령이 PATH 에 있어요" command -v claude-tutor
OUT="$(cd "$PR/ch12" && claude-tutor status 2>&1)"
t "claude-tutor status (하위 폴더)" has "$OUT" "claude-tutor 0.1.1"
OUT="$(cd "$PR" && claude-tutor doctor 2>&1)"
t "doctor 가 짧은 명령을 알아봐요" has "$OUT" 'short command added'
OUT="$(cd "$PR/ch12" && CLAUDE_TUTOR_LATEST="$PV" claude-tutor update 2>&1)"
t "최신이면 바로 update" has "$OUT" 'claude-tutor update'
t "update 뒤에도 설치 그대로" [ "$(cat "$PR/.claude/tutor/VERSION")" = "$PV" ]
echo "9.9.9" > "$W/LATEST"
VC="$(TUTOR_DIR="$PR/.claude/tutor" TUTOR_LATEST_URL="$(fileurl "$W/LATEST")" bash "$PR/.claude/tutor/hooks/version_check.sh" 2>/dev/null)"
t "새 버전 안내가 claude-tutor update" has "$VC" 'claude-tutor update 를'
PR2="$HOME/practice2"; mkdir -p "$PR2"
OUT="$(cd "$PR2" && claude-tutor init --yes 2>&1)"
t "짧은 명령이 있으면 끝 안내도 claude-tutor update" has "$OUT" 'run:  claude-tutor update'
OUT="$(cd "$PR2" && claude-tutor uninstall --yes 2>&1)"; rmdir "$PR2" 2>/dev/null

# 6. 제거: 수업 폴더는 설치 전과 같고, 전역 ~/.claude 는 처음부터 그대로예요.
OUT="$(cd "$PR" && ct level 1)"
OUT="$(cd "$PR" && ct uninstall --yes)"
t "uninstall" no test -d "$PR/.claude"
t "제거 뒤 수업 폴더가 설치 전과 같아요" [ "$(snap "$PR")" = "$BEFORE" ]
t "전역 ~/.claude 는 그대로" [ "$(snap "$HOME/.claude")" = "$GBEFORE" ]

rm -rf "$W"
echo "npm 시험: 통과 $P, 실패 $F"
[ "$F" = 0 ]
