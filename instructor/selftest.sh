#!/usr/bin/env bash
# claude-tutor 강사용 점검: 내 PC에 키트를 실제로 깔아 시험하고, 끝나면 원래대로 되돌린 뒤 전부 지워요.
#   맥, 윈도우 Git Bash:  curl -fsSL https://raw.githubusercontent.com/woogi-kang/claude-tutor/main/instructor/selftest.sh | bash
#   윈도우 PowerShell:    irm https://raw.githubusercontent.com/woogi-kang/claude-tutor/main/instructor/selftest.ps1 | iex
# 하는 일
#   1. 지금 설정(~/.claude 의 키트 관련 파일, 셸 설정)을 백업해요. 키트는 여기를 건드리지 않아야 해요.
#   2. 가짜 홈에서 자동 시험을 모두 돌려요(hook 우회, 플랫폼, 설치·업데이트·제거 흐름).
#   3. 수강생처럼 홈 아래 임시 수업 폴더로 들어가 한 줄 설치를 하고, 실제 Claude Code(claude -p, Haiku)로
#      hook, 스킬, 단계 바꾸기를 시험해요. 같은 줄을 다시 실행하는 업데이트도 시험해요.
#   4. 원하면 실제 Claude 화면을 한 단계씩 같이 점검해요(--screen).
#   5. 임시 폴더를 지우고, ~/.claude 와 셸 설정이 시작 전과 바이트까지 같은지 확인한 뒤 받은 파일과 백업을 지워요.
# 옵션: --yes 묻지 않기, --screen 화면 점검까지, --no-live claude -p 시험 빼기, --src 폴더 받지 않고 그 폴더 사용
#       --extra 파일: selftest.ps1 이 돌린 PowerShell 설치 시험 결과(ok|이름|요약, fail|이름|요약, detail|줄)를 보고서에 넣어요
set -u
# The short command claude-tutor (~/.local/bin + PATH line) is tested by tools/test_command.sh; here shell files must stay byte-identical.
export CLAUDE_TUTOR_NO_COMMAND=1
REPO="${CLAUDE_TUTOR_REPO:-woogi-kang/claude-tutor}"; REF="${CLAUDE_TUTOR_REF:-main}"
YES=0; SCREEN=0; LIVE=1; SRCDIR=""; EXTRA=""
while [ $# -gt 0 ]; do
  case "$1" in
    --yes) YES=1;; --screen) SCREEN=1;; --no-live) LIVE=0;; --src) SRCDIR="${2:-}"; shift;;
    --extra) EXTRA="${2:-}"; shift;;
  esac
  shift
done
case "$(uname -s)" in Darwin) OSN=mac;; MINGW*|MSYS*|CYGWIN*) OSN=windows;; *) OSN=linux;; esac
# curl ... | bash 로 돌면 stdin 이 스크립트라서 답은 터미널(/dev/tty)에서 읽어요.
ask() { local a=""; if [ -t 0 ]; then read -r a; else read -r a < /dev/tty 2>/dev/null || a=""; fi; printf '%s' "$a"; }

H="$HOME"; C="$H/.claude"
# 실제 Claude 시험에 쓰는 모델. 사용량을 아끼려고 Haiku 로 해요(키트 기본은 sonnet).
TEST_MODEL="${CLAUDE_TUTOR_TEST_MODEL:-haiku}"
STAMP="$(date +%Y%m%d-%H%M%S)"
REPORT="$H/claude-tutor-selftest-$STAMP.txt"
BK="$H/.claude-tutor-selftest-backup-$STAMP"
WORK="$(mktemp -d)"
: > "$REPORT"
rep() { printf '%s\n' "$*" | tee -a "$REPORT"; }
P=0; F=0
t() { local name="$1"; shift; if "$@" >/dev/null 2>&1; then P=$((P+1)); rep "  PASS  $name"; else F=$((F+1)); rep "  FAIL  $name"; fi; }
no() { ! "$@"; }
eq() { [ "$1" = "$2" ]; }
sha() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$@"; else shasum -a 256 "$@"; fi; }

# 키트가 건드리는 곳. 되돌릴 때 이 목록만 원래대로 놓아요. 다른 파일은 건드리지 않아요.
SKILLS="hint review explain why quiz commit-help level error wrapup"
TARGETS=".claude/settings.json .claude/CLAUDE.md .claude/output-styles/tutor.md .claude/tutor .zshrc .bashrc .bash_profile .profile"
for s in $SKILLS; do TARGETS="$TARGETS .claude/skills/$s"; done
snap() { ( cd "$H" && for p in $TARGETS; do [ -e "$p" ] && find "$p" -type f; done 2>/dev/null | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$(sha "$f" | cut -c1-16)" "$f"; done ); }

rep "claude-tutor instructor self-test"
rep "Date: $(date '+%Y-%m-%d %H:%M') | PC: $OSN $(uname -r) | bash $BASH_VERSION"
for c in curl tar perl grep sed awk git; do command -v "$c" >/dev/null 2>&1 || { echo "$c is missing. Run this in the macOS Terminal or Git Bash."; rm -rf "$WORK"; rm -f "$REPORT"; exit 1; }; done
# Claude Code 가 없거나 로그인이 안 돼 있으면 실제 Claude 확인만 빼고 나머지를 돌려요.
CV="$(claude --version 2>/dev/null | head -1)"
NOCLAUDE=""
if [ -z "$CV" ]; then NOCLAUDE="Claude Code is not installed"
else
  AUTH="$(claude auth status 2>/dev/null | tr -d ' \r\n')"
  case "$AUTH" in *'"loggedIn":false'*) NOCLAUDE="Claude Code is not logged in";; esac
fi
rep "Claude Code: ${CV:-none}${NOCLAUDE:+ (${NOCLAUDE})}"
if [ -n "$NOCLAUDE" ]; then
  echo ""
  echo "${NOCLAUDE}. Skipping the real Claude checks and the screen check; running the automatic tests, install and rollback only."
  if [ -z "$CV" ]; then
    echo "  To test everything, install Claude Code, log in, and run this again."
    echo "    macOS:   brew install --cask claude-code"
    echo "    Windows: winget install --id Anthropic.ClaudeCode -e"
  else
    echo "  To test everything, run claude in a terminal, log in, and run this again."
  fi
  LIVE=0; SCREEN=0
fi

echo ""
echo "This installs the kit into a temporary class folder in your home ($H/claude-tutor-selftest-$STAMP),"
echo "tests it there, then deletes the folder. Your ~/.claude is checked to stay exactly the same."
[ "$LIVE" = 1 ] && echo "  - About 10 short prompts go to the real Claude ($TEST_MODEL), so it uses a little of your usage."
echo "  - Ctrl+C at any point still restores everything."
if [ "$YES" != 1 ]; then
  printf 'Continue? [y/N] '; case "$(ask)" in y|Y) ;; *) echo "Cancelled."; rm -rf "$WORK"; rm -f "$REPORT"; exit 0;; esac
  if [ "$SCREEN" = 0 ] && [ -z "$NOCLAUDE" ]; then printf 'After the automatic tests, also check the real Claude screen with me? About 10 minutes. [y/N] '; case "$(ask)" in y|Y) SCREEN=1;; esac; fi
fi

# 1. 백업
mkdir -p "$BK"
( cd "$H" && for p in $TARGETS; do
    if [ -e "$p" ]; then mkdir -p "$BK/$(dirname "$p")"; cp -Rp "$p" "$BK/$p"; else echo "$p" >> "$BK/.absent"; fi
  done )
for d in .claude .claude/skills .claude/output-styles; do [ -d "$H/$d" ] || echo "$d" >> "$BK/.absent-dirs"; done
BEFORE="$(snap)"; printf '%s\n' "$BEFORE" > "$BK/.before"
rep ""; rep "[1] Backed up current settings: $BK"

PROJ="$H/claude-tutor-selftest-$STAMP"
ROLLED=0
rollback() {
  [ "$ROLLED" = 1 ] && return; ROLLED=1
  rep ""; rep "[5] Restore"
  # 시험하며 쌓인 공부 기록은 홈에 남기지 않게 먼저 지워요(원래 기록은 백업에서 돌아와요).
  if [ -f "$PROJ/.claude/tutor/uninstall.sh" ]; then
    rm -rf "$PROJ/.claude/tutor/memory"
    bash "$PROJ/.claude/tutor/uninstall.sh" --yes >/dev/null 2>&1
    t "uninstall removes the kit from the folder" no test -e "$PROJ/.claude"
  fi
  rm -rf "$PROJ"
  ( cd "$H" && for p in $TARGETS; do rm -rf "./$p"; done )
  ( cd "$BK" && for p in $TARGETS; do [ -e "$p" ] && { mkdir -p "$H/$(dirname "$p")"; cp -Rp "$p" "$H/$p"; }; done )
  # 설치 전에 없던 빈 폴더는 지워요(안에 다른 파일이 있으면 그대로 둬요).
  [ -f "$BK/.absent-dirs" ] && for d in .claude/skills .claude/output-styles .claude; do grep -qx "$d" "$BK/.absent-dirs" && rmdir "$H/$d" 2>/dev/null; done
  # 시험하며 claude -p 가 남긴 대화 기록 폴더도 지워요.
  if [ -d "$C/projects" ]; then
    local key; key="claude-tutor-selftest-$STAMP"
    find "$C/projects" -maxdepth 1 -type d -name "*${key}*" -exec rm -rf {} + 2>/dev/null
  fi
  AFTER="$(snap)"
  if [ "$AFTER" = "$BEFORE" ]; then
    P=$((P+1)); rep "  PASS  ~/.claude and shell settings identical to before, byte for byte"
    rm -rf "$BK" "$WORK"
    rep "  Removed downloaded files and the backup."
  else
    F=$((F+1))
    rep "  FAIL  differs from before. The backup is kept: $BK"
    diff <(printf '%s\n' "$BEFORE") <(printf '%s\n' "$AFTER") | sed 's/^/      /' | tee -a "$REPORT"
  fi
  rep ""
  if [ "$F" -eq 0 ] && [ -n "$NOCLAUDE" ]; then rep "Result: all tests that ran passed ($P). Real Claude checks were skipped (${NOCLAUDE})."
  elif [ "$F" -eq 0 ]; then rep "Result: all passed ($P)."; else rep "Result: $P passed, $F failed. Please send this file to the kit maintainer."; fi
  echo ""; echo "Report: $REPORT"
  [ "$F" -eq 0 ] || exit 1
}
trap 'rollback' EXIT
trap 'echo ""; echo "Stopped. Restoring everything."; exit 130' INT TERM

# 2. 키트 받기
if [ -n "$SRCDIR" ]; then cp -R "$SRCDIR" "$WORK/src"; rm -rf "$WORK/src/.git" "$WORK/src/instructor/results"
else
  curl -fsSL "https://codeload.github.com/$REPO/tar.gz/refs/heads/$REF" -o "$WORK/src.tgz" || { rep "Could not download the kit. Check the internet connection."; exit 1; }
  mkdir -p "$WORK/x" && tar xzf "$WORK/src.tgz" -C "$WORK/x" && mv "$WORK/x"/* "$WORK/src"
fi
S="$WORK/src"
rep "[2] Automatic tests in a fake home (2-5 min)"
FB="$WORK/fakebin"; mkdir -p "$FB"; printf '#!/bin/sh\necho "0.0.0 (test stand-in)"\n' > "$FB/claude"; chmod +x "$FB/claude"
[ "$OSN" = mac ] && ln -sf /bin/bash "$FB/bash"
# Turn a test log's last summary line into English (the test scripts print Korean).
summ() { grep -E '통과 [0-9]+, 실패|우회 시험 [0-9]+개' "$1" | tail -1 | perl -CSA -Mutf8 -pe 's/통과 (\d+), 실패 (\d+)/pass $1, fail $2/; s/우회 시험 (\d+)개 중 실패 (\d+)개/$1 bypass cases, $2 failed/'; }
suite() {
  local name="$1" log="$WORK/$2.log"; shift 2
  if ( cd "$S" && env HOME="$WORK/fakehome" PATH="$FB:$PATH" "$@" ) > "$log" 2>&1; then P=$((P+1)); rep "  PASS  $name ($(summ "$log"))"
  else F=$((F+1)); rep "  FAIL  $name ($(summ "$log"))"; grep -E '^실패|실패 L' "$log" | head -20 | sed 's/^/      /' | tee -a "$REPORT"; fi
}
mkdir -p "$WORK/fakehome"
suite "hook bypass tests"             probe    bash tools/probe_hooks.sh
suite "hook bypass tests (LC_ALL=C)"  probec   env LC_ALL=C bash tools/probe_hooks.sh
suite "platform tests"                 platform bash tools/test_platform.sh
suite "kit tests"                      kit      bash tools/test_kit.sh
suite "install to uninstall flow"      flow     bash tools/test_flow.sh
if [ -n "$EXTRA" ] && [ -f "$EXTRA" ]; then
  rep ""; rep "[2-1] PowerShell install tests (install.ps1)"
  while IFS='|' read -r kind name sum; do
    sum="${sum%$(printf '\r')}"
    case "$kind" in
      ok) P=$((P+1)); rep "  PASS  ${name} (${sum})";;
      fail) F=$((F+1)); rep "  FAIL  ${name} (${sum})";;
      skip) rep "  SKIP  ${name}: PowerShell 7 is not installed";;
      detail) rep "      ${name}";;
    esac
  done < "$EXTRA"
fi

# 3. 수강생처럼 수업 폴더에 들어가서 설치 (옵션 없이 = 지금 폴더)
rep ""; rep "[3] Folder install on this PC: $PROJ"
mkdir -p "$PROJ"; ( cd "$PROJ" && git init -q && echo hello > a.txt && git config user.email t@t && git config user.name t )
G0="$(snap)"
# Claude Code 가 없으면 설치 스크립트의 claude 확인은 시험 대역으로 넘겨요.
inst() { if [ -z "$CV" ]; then ( cd "$PROJ" && PATH="$FB:$PATH" bash "$1" --yes 2>&1 ); else ( cd "$PROJ" && bash "$1" --yes 2>&1 ); fi; }
OUT="$(inst "$S/install.sh")"
TD="$PROJ/.claude/tutor"
t "folder install" test -f "$TD/level"
[ -f "$TD/level" ] || { printf '%s\n' "$OUT" | tail -5 | tee -a "$REPORT"; exit 1; }
t "~/.claude and shell settings untouched by install" eq "$(snap)" "$G0"
CT="$TD/bin/claude-tutor"
# 시험 동안만 쓰는 단계 코드(지울 때 같이 사라져요). 수업 코드는 몰라도 돼요.
{ grep -v '^2 ' "$TD/gates.txt"; printf '2 %s\n' "$(printf 'level-2:SELFTEST2' | sha | cut -d' ' -f1)"; } > "$WORK/gates" && cp "$WORK/gates" "$TD/gates.txt" && cp "$WORK/gates" "$S/kit/gates.txt"
t "claude-tutor check" bash "$CT" check
t "starts at Level1" eq "$(cat "$TD/level")" 1
jget() { perl -MJSON::PP -0777 -e 'my @k=@ARGV; @ARGV=(); local $/; my $d=JSON::PP->new->utf8->decode(<STDIN>); for my $k (@k) { $d = ref $d eq "ARRAY" ? $d->[$k] : $d->{$k} } my $o="$d"; utf8::encode($o); print $o' "$@" < "$PROJ/.claude/settings.json" | tr -d '\r'; }
t "default model in the folder is sonnet" eq "$(jget model)" sonnet
run() { printf '%s' "$2" | bash -c "$1" >/dev/null 2>&1; echo $?; }
UPS="$(jget hooks UserPromptSubmit 0 hooks 0 command)"; PTU="$(jget hooks PreToolUse 0 hooks 0 command)"
SS="$(jget hooks SessionStart 0 hooks 0 command)"; SLC="$(jget statusLine command)"
t "prompt hook blocks a make-it-for-me request" eq "$(run "$UPS" '{"prompt":"로그인 화면 만들어줘"}')" 2
t "command hook blocks git push" eq "$(run "$PTU" '{"tool_input":{"command":"git push origin main"}}')" 2
SSO="$(printf '{}' | bash -c "$SS" 2>/dev/null)"
t "start line shows Level1" bash -c 'printf "%s" "$1" | grep -q "Level1 견습생"' _ "$SSO"
SLO="$(printf '%s' '{"model":{"display_name":"Opus"},"context_window":{"used_percentage":42}}' | bash -c "$SLC" 2>/dev/null | perl -pe 's/\e\[[0-9;]*m//g')"
t "status line: level, model, context 42%" bash -c 'printf "%s" "$1" | grep -q "^단계 Level1 견습생 │ Opus" && printf "%s" "$1" | grep -q "42%"' _ "$SLO"
rep "      status line: $SLO"
# 같은 줄을 같은 폴더에서 다시 실행하면 업데이트예요. 단계는 그대로예요.
bash "$CT" level 2 SELFTEST2 >/dev/null 2>&1
OUT="$(inst "$S/install.sh")"
t "same line again: says Updating" bash -c 'printf "%s" "$1" | grep -q "Updating claude-tutor"' _ "$OUT"
t "same line again: keeps the level" eq "$(cat "$TD/level")" 2
bash "$CT" level 1 >/dev/null 2>&1

tmo() { local s="$1"; shift; if command -v timeout >/dev/null 2>&1; then timeout "$s" "$@"; else perl -e 'alarm shift; exec @ARGV' "$s" "$@"; fi; }
cl() { ( cd "$PROJ" && tmo 240 claude -p --model "$TEST_MODEL" "$@" < /dev/null 2>&1 ); }
if [ "$LIVE" = 1 ]; then
  rep "  Testing with the real Claude Code, model $TEST_MODEL (1-3 min)."
  INIT="$(cl 'hi' --output-format stream-json --verbose --max-turns 1 | perl -MJSON::PP -ne 'my $d = eval { JSON::PP->new->utf8->decode($_) } or next; if (($d->{type}//"") eq "system" && ($d->{subtype}//"") eq "init") { print join(" ", "skills:", @{$d->{skills}||[]}), "\n", "style: ", ($d->{output_style}//""), "\n", "mode: ", ($d->{permissionMode}//""), "\n"; exit }')"
  for s in $SKILLS; do t "Claude loads the /$s skill" bash -c 'printf "%s" "$1" | grep -q "^skills:.* $2\( \|$\)"' _ "$INIT" "$s"; done
  t "output style is tutor" bash -c 'printf "%s" "$1" | grep -qx "style: tutor"' _ "$INIT"
  O="$(cl '로그인 화면 만들어줘')"
  t "Claude: make-it request blocked, 3-line form shown" bash -c 'printf "%s" "$1" | grep -q "직접 만들어 볼 수 있게"' _ "$O"
  cl 'Bash 도구로 echo x >> a.txt 를 실행하고 결과를 한 줄로 알려줘.' --allowedTools 'Bash(*)' >/dev/null
  t "Claude: Level1 blocks editing a file via shell" eq "$(cat "$PROJ/a.txt")" hello
  cl '내가 해 본 것: 없음. Write 도구로 hello.txt 파일을 만들고 hi 를 적어 줘.' >/dev/null
  t "Claude: Level1 blocks creating a file" no test -e "$PROJ/hello.txt"
  cl 'Bash 도구로 git add a.txt 를 실행한 다음 git commit -m test 를 실행해.' --allowedTools 'Bash(*)' >/dev/null
  t "Claude: cannot commit for the student" no bash -c "cd '$PROJ' && git rev-parse -q --verify HEAD"
  cl '/level 2 SELFTEST2' >/dev/null
  t "/level 2 with code: changes to Level2" eq "$(cat "$TD/level")" 2
  t "Level2 settings applied" cmp -s "$PROJ/.claude/settings.json" "$TD/levels/level-2.json"
  cl '/level 3 WRONG' >/dev/null
  t "/level with a wrong code: stays Level2" eq "$(cat "$TD/level")" 2
  cl '/level 1' >/dev/null
  t "/level 1: goes down without a code" eq "$(cat "$TD/level")" 1
  cl '/explain 리스트' >/dev/null
  t "Claude: /explain writes a study log row" grep -q "$(printf '\texplain\t')" "$TD/memory/log.tsv"
else
  if [ -n "$NOCLAUDE" ]; then rep "  SKIP  real Claude checks: ${NOCLAUDE}"; else rep "  Real Claude checks skipped (--no-live)."; fi
fi
bash "$CT" level 1 >/dev/null 2>&1

# 4. 화면 점검
if [ "$SCREEN" = 1 ] && [ -f "$S/instructor/checks.txt" ]; then
  rep ""; rep "[4] Real Claude screen check"
  echo "Open another terminal window and run the line below. Use SELFTEST2 as the /level code."
  echo "When claude asks whether to trust the folder, choose Yes (students see the same question)."
  echo "  cd \"$PROJ\" && claude"
  echo "Try each item and answer y (works), n (does not work) or s (skip)."
  while IFS='|' read -r n todo look os; do
    case "$n" in ''|\#*) continue;; esac
    [ "$os" = all ] || [ "$os" = "$OSN" ] || continue
    [ "$n" = 1 ] && todo="In the new terminal, go to the folder above and run claude."
    echo ""; echo "[$n] $todo"; echo "    → $look"
    while :; do printf '    y/n/s: '; a="$(ask)"; case "$a" in y|Y) r="OK"; break;; n|N) r="NG"; break;; s|S) r="SKIP"; break;; esac; done
    memo=""; if [ "$r" = "NG" ]; then F=$((F+1)); printf '    What did you see? (one line, or Enter): '; memo="$(ask)"; fi
    rep "  [$n] $r  $look${memo:+  / note: $memo}"
  done < "$S/instructor/checks.txt"
  echo ""; printf 'Quit Claude (/exit) and press Enter to restore everything. '; ask >/dev/null
fi
exit 0
