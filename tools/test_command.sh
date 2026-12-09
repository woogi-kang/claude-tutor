#!/usr/bin/env bash
# 짧은 명령 시험: 설치 한 줄을 실행하면 묻지 않고 ~/.local/bin/claude-tutor 가 생기고,
# claude-tutor update, status, level 을 수업 폴더와 하위 폴더에서 바로 쓸 수 있는지 봐요.
# PATH 에 ~/.local/bin 이 없으면 셸 설정(윈도우는 사용자 PATH)에 한 줄 더하고, 마지막 수업 폴더를
# 지우면 그 줄과 명령까지 거둬서 홈 폴더가 설치 전과 글자 하나까지 같아야 해요.
# 사용: bash tools/test_command.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/tools/testlib.sh"
unset CLAUDE_TUTOR_NO_COMMAND
W="$(cd "$(mktemp -d)" && pwd -P)"; cp -R "$ROOT" "$W/src"; rm -rf "$W/src/.git"
bash "$W/src/tools/set_gate.sh" 2 CMD2 >/dev/null
P=0; F=0
t() { local name="$1"; shift; if "$@" >/dev/null 2>&1; then P=$((P+1)); echo "통과  $name"; else F=$((F+1)); echo "실패  $name"; fi; }
no() { ! "$@"; }
has() { printf '%s' "$1" | grep -q -- "$2"; }
hasF() { printf '%s' "$1" | grep -qF -- "$2"; }
snap() { ( cd "$1" && find . -type f 2>/dev/null | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$(sha256 "$f" | cut -c1-16)" "$f"; done ); }
WIN=0; case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) WIN=1;; esac
userpath() { powershell.exe -NoProfile -Command '[Environment]::GetEnvironmentVariable("Path","User")' 2>/dev/null | tr -d '\r'; }

export HOME="$W/Kim Minsu" SHELL=/bin/zsh CLAUDE_TUTOR_SRC="$W/src"
mkdir -p "$HOME"; printf 'export A=1' > "$HOME/.zshrc"   # 마지막 줄바꿈 없는 파일도 그대로 돌아와야 해요
PR="$HOME/practice"; mkdir -p "$PR/ch12"; echo 'print("hi")' > "$PR/main.py"
BEFORE="$(snap "$HOME")"; UPATH="$( [ "$WIN" = 1 ] && userpath )"
CT="$HOME/.local/bin/claude-tutor"
# ~/.local/bin 은 아직 PATH 에 없어요. 명령은 경로로 불러 봐요(새 터미널을 연 것과 같아요).

OUT="$(cd "$PR" && bash "$W/src/install.sh" --yes 2>&1)"
t "설치" test -f "$PR/.claude/tutor/VERSION"
t "묻지 않고 짧은 명령이 생겨요" test -x "$CT"
t "끝 안내가 claude-tutor update" has "$OUT" 'run:  claude-tutor update'
t "새 터미널 안내" has "$OUT" 'Open a new terminal'
if [ "$WIN" = 1 ]; then
  t "윈도우 PowerShell 용 claude-tutor.cmd" test -f "$CT.cmd"
  t "사용자 PATH 에 ~/.local/bin" hasF "$(userpath)" "$(cygpath -w "$HOME/.local/bin")"
  t ".zshrc 는 그대로 (윈도우는 사용자 PATH)" no grep -q 'claude-tutor command' "$HOME/.zshrc"
else
  t ".zshrc 에 PATH 한 줄" grep -q 'claude-tutor command begin' "$HOME/.zshrc"
  t "PATH 줄을 읽으면 명령이 잡혀요" bash -c "export PATH=/usr/bin:/bin; eval \"\$(sed -n '/claude-tutor command begin/,/claude-tutor command end/p' \"\$HOME/.zshrc\")\"; command -v claude-tutor"
fi

OUT="$(cd "$PR/ch12" && bash "$CT" status 2>&1)"
t "하위 폴더에서 claude-tutor status" has "$OUT" 'Level1'
if [ "$WIN" = 1 ]; then
  # PowerShell, cmd 에서 치는 것과 같아요. .cmd 가 Git Bash 로 같은 스크립트를 실행해요.
  OUT="$(cd "$PR/ch12" && powershell.exe -NoProfile -Command "& '$(cygpath -w "$CT.cmd")' status" 2>&1)"
  t "PowerShell 에서 claude-tutor.cmd status" has "$OUT" 'Level1'
fi
OUT="$(cd "$PR" && bash "$CT" level 2 CMD2 2>&1)"
t "claude-tutor level 2 코드" [ "$(cat "$PR/.claude/tutor/level")" = 2 ]
OUT="$(cd "$PR" && bash "$CT" doctor 2>&1)"
t "claude-tutor doctor = check" has "$OUT" '현재 단계'
OUT="$(cd "$HOME" && bash "$CT" status 2>&1)"
t "수업 폴더 밖에서는 안내" has "$OUT" 'not installed in this folder'

# 업데이트: 새 버전을 만들어 claude-tutor update 로 받아요. 단계는 그대로예요.
cp -R "$W/src" "$W/src2"; echo "# 짧은 명령 새 버전" >> "$W/src2/kit/CLAUDE.md"; echo 0.9.0 > "$W/src2/VERSION"
OUT="$(cd "$PR/ch12" && CLAUDE_TUTOR_SRC="$W/src2" bash "$CT" update 2>&1)"
t "claude-tutor update 로 0.9.0" [ "$(cat "$PR/.claude/tutor/VERSION")" = 0.9.0 ]
t "update 뒤 새 CLAUDE.md" grep -q '짧은 명령 새 버전' "$PR/.claude/CLAUDE.md"
t "update 뒤 단계 그대로" [ "$(cat "$PR/.claude/tutor/level")" = 2 ]
t "update 는 PATH 줄을 두 번 넣지 않아요" [ "$(grep -c 'claude-tutor command begin' "$HOME/.zshrc" 2>/dev/null; true)" -le 1 ]
echo "9.9.9" > "$W/LATEST"
VC="$(TUTOR_DIR="$PR/.claude/tutor" TUTOR_LATEST_URL="$(fileurl "$W/LATEST")" bash "$PR/.claude/tutor/hooks/version_check.sh" 2>/dev/null)"
t "새 버전 안내가 claude-tutor update" has "$VC" 'this folder): claude-tutor update'
t "시작 안내는 JSON 으로 읽혀요" json_str_ok "$VC"
UPDLINE="$(printf '%s' "$VC" | json_get /dev/stdin systemMessage 2>/dev/null | sed -n 2p)"
[ -n "$UPDLINE" ] || UPDLINE="$(printf '%s' "$VC" | perl -MJSON::PP -0777 -ne 'my $m = JSON::PP->new->utf8->decode($_)->{systemMessage}; my @l = split /\n/, $m; print $l[1] // ""')"
t "업데이트 안내는 둘째 줄에 따로" has "$UPDLINE" '^Update available: claude-tutor 0.9.0 -> 9.9.9'
t "업데이트 안내 줄은 영어만" no bash -c "printf '%s' \"\$1\" | LC_ALL=C grep -q '[^ -~]'" _ "$UPDLINE"
t "Claude 도 첫 답에 같은 안내" has "$VC" '첫 답 맨 위에'


# 두 번째 수업 폴더: 명령은 하나를 같이 써요. 하나를 지워도 명령은 남아요.
PR2="$HOME/web"; mkdir -p "$PR2"
OUT="$(cd "$PR2" && bash "$CT" init --yes 2>&1)"
t "claude-tutor init 으로 두 번째 폴더" test -f "$PR2/.claude/tutor/VERSION"
OUT="$(cd "$PR" && bash "$CT" level 1 2>&1; cd "$PR" && bash "$CT" uninstall --yes 2>&1)"
t "첫 폴더 제거" no test -d "$PR/.claude"
t "다른 폴더가 남아 있으면 명령도 남아요" test -x "$CT"
OUT="$(cd "$PR2" && bash "$CT" uninstall --yes 2>&1)"
t "마지막 폴더를 지우면 명령도 없어요" no test -e "$CT"
rmdir "$PR2" 2>/dev/null
t "홈 폴더가 설치 전과 글자까지 같아요" [ "$(snap "$HOME")" = "$BEFORE" ]
[ "$(snap "$HOME")" = "$BEFORE" ] || diff <(echo "$BEFORE") <(snap "$HOME")
t "~/.local 폴더도 남기지 않아요" no test -d "$HOME/.local"
if [ "$WIN" = 1 ]; then
  t "사용자 PATH 도 설치 전과 같아요" [ "$(userpath)" = "$UPATH" ]
  [ "$(userpath)" = "$UPATH" ] || printf 'before: %s\nafter:  %s\n' "$UPATH" "$(userpath)"
fi

# 남의 같은 이름 프로그램은 건드리지 않아요.
mkdir -p "$HOME/.local/bin"; printf '#!/bin/sh\necho other\n' > "$CT"
OUT="$(cd "$PR" && bash "$W/src/install.sh" --yes 2>&1)"
t "남의 claude-tutor 는 그대로" grep -q 'echo other' "$CT"
t "그때는 안내만" has "$OUT" 'not ours'
OUT="$(cd "$PR" && bash .claude/tutor/uninstall.sh --yes 2>&1)"
t "남의 claude-tutor 는 제거 뒤에도 그대로" grep -q 'echo other' "$CT"

rm -rf "$W"
echo "짧은 명령 시험: 통과 $P, 실패 $F"
[ "$F" = 0 ]
