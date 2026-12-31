#!/usr/bin/env bash
# 플랫폼 시험: 맥(bash 3.2, BSD 도구), 윈도우 Git Bash, 리눅스에서 똑같이 돌려요.
# - 키트 파일 문법과 줄 끝(LF), 스킬 머리말
# - 띄어쓰기와 한글이 든 HOME(윈도우 사용자 이름 "홍 길동" 같은 경우)에 설치
# - settings.json 에 적힌 hook, 상태줄 명령을 글자 그대로 실행해서 결과 확인
# - 상태줄 출력이 기준 파일(tools/golden/)과 바이트까지 같은지
# - 로케일이 C 여도 hook 이 똑같이 막는지, 입력에 CRLF 가 섞여도 되는지
# - 제거 뒤 설치 전과 바이트까지 같은지
# 사용: bash tools/test_platform.sh            (기준 파일 다시 만들기: --golden)
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/tools/testlib.sh"
P=0; F=0
t() { local name="$1"; shift; if "$@" >/dev/null 2>&1; then P=$((P+1)); echo "통과  $name"; else F=$((F+1)); echo "실패  $name"; fi; }
no() { ! "$@"; }
eq() { [ "$1" = "$2" ]; }
echo "환경: $(uname -s) · bash $BASH_VERSION · $(command -v bash) · LANG=${LANG:-없음}"

# 1. 파일 문법과 줄 끝
for f in "$ROOT"/install.sh "$ROOT"/kit/uninstall.sh "$ROOT"/kit/bin/* "$ROOT"/kit/hooks/*.sh "$ROOT"/tools/*.sh; do
  t "bash 문법 ${f#$ROOT/}" bash -n "$f"
done
crlf() { perl -ne '$c=1 if /\r/; END { exit($c ? 0 : 1) }' "$1"; }
for f in "$ROOT"/install.sh "$ROOT"/learned.md "$ROOT"/kit/CLAUDE.md "$ROOT"/kit/uninstall.sh "$ROOT"/kit/gates.txt \
         "$ROOT"/kit/bin/* "$ROOT"/kit/hooks/*.sh "$ROOT"/kit/levels/*.json "$ROOT"/kit/skills/*/SKILL.md "$ROOT"/kit/output-styles/*.md; do
  t "줄 끝 LF ${f#$ROOT/}" no crlf "$f"
done
for d in "$ROOT"/kit/skills/*/; do
  s="$(basename "$d")"; m="$d/SKILL.md"
  t "스킬 $s 머리말 시작과 끝" bash -c "head -1 '$m' | grep -qx -- '---' && [ \"\$(grep -c '^---\$' '$m')\" -ge 2 ]"
  t "스킬 $s name 이 폴더 이름" grep -qx "name: $s" "$m"
  t "스킬 $s description 있음" grep -qE '^description: .{10,}' "$m"
done

# 2. 띄어쓰기와 한글이 든 HOME
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
cp -R "$ROOT" "$W/src"; rm -rf "$W/src/.git"
bash "$W/src/tools/set_gate.sh" 2 PLAT2 >/dev/null
export HOME="$W/홍 길동"; mkdir -p "$HOME/.claude"
export SHELL=/bin/bash
echo '{"theme":"dark"}' > "$HOME/.claude/settings.json"
printf '내 규칙\n' > "$HOME/.claude/CLAUDE.md"
printf 'alias ll="ls -l"\n' > "$HOME/.bashrc"
snap() { ( cd "$HOME" && find .claude .bashrc .zshrc .bash_profile .profile -type f 2>/dev/null | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$(sha256 "$f" | cut -c1-16)" "$f"; done ); }
BEFORE="$(snap)"
OUT="$(bash "$W/src/install.sh" --global --yes 2>&1)"
t "띄어 쓴 한글 HOME 에 설치" test -f "$HOME/.claude/tutor/level"
[ -f "$HOME/.claude/tutor/level" ] || printf '%s\n' "$OUT" | tail -5
CT="$HOME/.claude/tutor/bin/claude-tutor"
t "check 통과" bash "$CT" check
t "status 에 Level1 견습생" bash -c 'bash "$1" status | grep -q "Level1 견습생"' _ "$CT"

# settings.json 의 명령을 글자 그대로 꺼내 Claude Code 처럼 bash -c 로 실행해요.
hookcmd() { json_get "$HOME/.claude/settings.json" hooks "$1" 0 hooks 0 command; }
slcmd() { json_get "$HOME/.claude/settings.json" statusLine command; }
run() { printf '%s' "$2" | bash -c "$1" >/dev/null 2>&1; echo $?; }
UPS="$(hookcmd UserPromptSubmit)"; PTU="$(hookcmd PreToolUse)"; SS="$(hookcmd SessionStart)"; SLC="$(slcmd)"
t "settings 의 요청 hook: 만들어줘 막음" eq "$(run "$UPS" '{"prompt":"로그인 화면 만들어줘"}')" 2
t "settings 의 요청 hook: 설명해줘 통과" eq "$(run "$UPS" '{"prompt":"margin 설명해줘"}')" 0
t "settings 의 명령 hook: git push 막음" eq "$(run "$PTU" '{"tool_input":{"command":"git push origin main"}}')" 2
t "settings 의 명령 hook: ls 통과" eq "$(run "$PTU" '{"tool_input":{"command":"ls -la"}}')" 0
t "settings 의 명령 hook: Level1 파일 쓰기 막음" eq "$(run "$PTU" '{"tool_input":{"command":"echo x > a.txt"}}')" 2
SSO="$(printf '{}' | TUTOR_LATEST_URL="http://127.0.0.1:9/x" bash -c "$SS" 2>/dev/null)"
t "settings 의 시작 hook: JSON" json_str_ok "$SSO"
t "settings 의 시작 hook: Level1 견습생" bash -c 'printf "%s" "$1" | grep -q "Level1 견습생"' _ "$SSO"
SLO="$(printf '%s' '{"model":{"display_name":"Opus"},"context_window":{"used_percentage":42}}' | bash -c "$SLC" 2>/dev/null | strip_ansi)"
t "settings 의 상태줄 명령: Level1 견습생" bash -c 'printf "%s" "$1" | grep -q "^단계 Level1 견습생 │ Opus"' _ "$SLO"
t "settings 의 상태줄 명령: context 42%" bash -c 'printf "%s" "$1" | grep -q "context ━━━━━━━━━━ 42%"' _ "$SLO"

# 입력에 CRLF 가 섞이거나 로케일이 C 여도 같아요(윈도우 hook 입력, LANG 없는 환경).
t "CRLF 입력: 만들어줘 막음" eq "$(run "$UPS" "$(printf '{"prompt":"로그인 화면 만들어줘"}\r\n')")" 2
t "CRLF 입력: git push 막음" eq "$(run "$PTU" "$(printf '{"tool_input":{"command":"git push origin main"}}\r\n')")" 2
t "LC_ALL=C: 만들어줘 막음" eq "$(printf '%s' '{"prompt":"로그인 화면 만들어줘"}' | LC_ALL=C bash -c "$UPS" >/dev/null 2>&1; echo $?)" 2
t "LC_ALL=C: 설명해줘 통과" eq "$(printf '%s' '{"prompt":"margin 설명해줘"}' | LC_ALL=C bash -c "$UPS" >/dev/null 2>&1; echo $?)" 0
t "LC_ALL=C: 커밋 메시지 써 줘 막음" eq "$(printf '%s' '{"prompt":"커밋 메시지 써 줘"}' | LC_ALL=C bash -c "$UPS" >/dev/null 2>&1; echo $?)" 2

# 3. 상태줄 기준 파일: 리눅스에서 만든 출력과 바이트까지 같아야 해요(색 코드 포함).
G="$ROOT/tools/golden"
SLB="$HOME/.claude/tutor/bin/statusline.sh"
cases() {
  echo 'basic|{"model":{"display_name":"Sonnet"},"context_window":{"used_percentage":8},"rate_limits":{"five_hour":{"used_percentage":23.4}}}'
  echo 'week|{"model":{"display_name":"Opus"},"context_window":{"used_percentage":85},"rate_limits":{"seven_day":{"used_percentage":76}}}'
  echo 'real2134|{"model":{"display_name":"Fable 5.2"},"context_window":{"total_input_tokens":45098,"current_usage":{"input_tokens":2,"output_tokens":9},"used_percentage":5,"remaining_percentage":95},"rate_limits":{"seven_day":{"used_percentage":19,"resets_at":1796637600}}}'
  echo 'empty|{}'
  echo 'red|{"model":{"display_name":"Haiku"},"context_window":{"used_percentage":95},"rate_limits":{"five_hour":{"used_percentage":93}}}'
}
if [ "${1:-}" = "--golden" ]; then
  mkdir -p "$G"
  cases | while IFS='|' read -r n j; do printf '%s' "$j" | ( cd "$W" && bash "$SLB" ) > "$G/statusline-$n.txt"; done
  echo "기준 파일을 다시 만들었어요: $G"
fi
cases | while IFS='|' read -r n j; do printf '%s' "$j" | ( cd "$W" && bash "$SLB" ) > "$W/sl-$n.txt"; done
for n in basic week real2134 empty red; do
  t "상태줄 기준과 같음: $n" cmp -s "$W/sl-$n.txt" "$G/statusline-$n.txt"
  cmp -s "$W/sl-$n.txt" "$G/statusline-$n.txt" || { echo "  기대: $(strip_ansi < "$G/statusline-$n.txt")"; echo "  실제: $(strip_ansi < "$W/sl-$n.txt")"; }
done

# 4. 단계 바꾸기, 제거
t "Level2 올리기" bash "$CT" level 2 --code PLAT2
t "Level2 에서 settings 명령 hook: 통째로 막음" eq "$(run "$(hookcmd UserPromptSubmit)" '{"prompt":"과제 통째로 만들어줘"}')" 2
t "Level2 에서 settings 명령 hook: 함수 하나는 통과" eq "$(run "$(hookcmd UserPromptSubmit)" '{"prompt":"로그인 함수 만들어줘"}')" 0
t "Level2 에서 settings 명령 hook: 화면을 맡기는 말은 막음" eq "$(run "$(hookcmd UserPromptSubmit)" '{"prompt":"로그인 화면 만들어줘"}')" 2
t "Level1 내리기" bash "$CT" level 1
bash "$CT" uninstall --yes >/dev/null 2>&1
AFTER="$(snap)"
t "제거 뒤 설치 전과 바이트까지 같음" eq "$AFTER" "$BEFORE"
[ "$AFTER" = "$BEFORE" ] || diff <(echo "$BEFORE") <(echo "$AFTER")

# 5. 한글 이름 폴더에 폴더 설치
export HOME="$W/home"; mkdir -p "$HOME"
PJ="$W/연습-폴더"; mkdir -p "$PJ"
bash "$W/src/install.sh" --yes --project "$PJ" >/dev/null 2>&1
t "한글 폴더에 폴더 설치" bash "$PJ/.claude/tutor/bin/claude-tutor" check
UPS="$(json_get "$PJ/.claude/settings.json" hooks UserPromptSubmit 0 hooks 0 command)"
t "한글 폴더 hook: 만들어줘 막음" eq "$(run "$UPS" '{"prompt":"로그인 화면 만들어줘"}')" 2
SLC="$(json_get "$PJ/.claude/settings.json" statusLine command)"
t "한글 폴더 상태줄 명령" bash -c 'printf "{}" | bash -c "$1" | grep -q "Level1"' _ "$SLC"
bash "$PJ/.claude/tutor/uninstall.sh" --yes >/dev/null 2>&1
t "한글 폴더 제거 뒤 .claude 없음" no test -e "$PJ/.claude"

# 6. Claude Code가 없을 때: OS마다 brew, winget 설치 명령을 알려 주고 아무것도 설치하지 않아요.
NB="$W/noclaude"; mkdir -p "$NB" "$W/home6"
NOPATH="$(printf '%s' "$PATH" | tr ':' '\n' | while IFS= read -r d; do [ -x "$d/claude" ] || [ -x "$d/claude.exe" ] || printf '%s:' "$d"; done)"
for os in Darwin MINGW64_NT-10.0; do
  printf '#!/bin/sh\necho %s\n' "$os" > "$NB/uname"; chmod +x "$NB/uname"
  o="$(env HOME="$W/home6" LOCALAPPDATA= PATH="$NB:$NOPATH" CLAUDE_TUTOR_YES=1 bash "$W/src/install.sh" 2>&1)"
  case "$os" in Darwin) want="brew install --cask claude-code";; *) want="winget install --id Anthropic.ClaudeCode -e";; esac
  t "claude 없음($os): 설치 명령 안내" bash -c 'printf "%s" "$1" | grep -qF "$2"' _ "$o" "$want"
  t "claude 없음($os): 아무것도 설치 안 함" no test -e "$W/home6/.claude"
done

echo ""; echo "통과 $P, 실패 $F"
[ "$F" -eq 0 ]
