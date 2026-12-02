#!/usr/bin/env bash
# claude-tutor 강사용 점검: 내 PC에 키트를 실제로 깔아 시험하고, 끝나면 원래대로 되돌린 뒤 전부 지워요.
#   맥, 윈도우 Git Bash:  curl -fsSL https://raw.githubusercontent.com/woogi-kang/claude-tutor/main/instructor/selftest.sh | bash
#   윈도우 PowerShell:    irm https://raw.githubusercontent.com/woogi-kang/claude-tutor/main/instructor/selftest.ps1 | iex
# 하는 일
#   1. 지금 설정(~/.claude 의 키트 관련 파일, 셸 설정)을 백업해요.
#   2. 가짜 홈에서 자동 시험을 모두 돌려요(hook 우회, 플랫폼, 설치·업데이트·제거 흐름).
#   3. 내 ~/.claude 에 전역으로 설치하고, 실제 Claude Code(claude -p)로 hook, 스킬, 단계 바꾸기를 시험해요.
#   4. 원하면 실제 Claude 화면을 한 단계씩 같이 점검해요(--screen).
#   5. 원래대로 되돌리고, 설치 전과 바이트까지 같은지 확인한 뒤 받은 파일과 백업을 지워요.
# 옵션: --yes 묻지 않기, --screen 화면 점검까지, --no-live claude -p 시험 빼기, --src 폴더 받지 않고 그 폴더 사용
#       --extra 파일: selftest.ps1 이 돌린 PowerShell 설치 시험 결과(ok|이름|요약, fail|이름|요약, detail|줄)를 보고서에 넣어요
set -u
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
STAMP="$(date +%Y%m%d-%H%M%S)"
REPORT="$H/claude-tutor-selftest-$STAMP.txt"
BK="$H/.claude-tutor-selftest-backup-$STAMP"
WORK="$(mktemp -d)"
: > "$REPORT"
rep() { printf '%s\n' "$*" | tee -a "$REPORT"; }
P=0; F=0
t() { local name="$1"; shift; if "$@" >/dev/null 2>&1; then P=$((P+1)); rep "  통과  $name"; else F=$((F+1)); rep "  실패  $name"; fi; }
no() { ! "$@"; }
eq() { [ "$1" = "$2" ]; }
sha() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$@"; else shasum -a 256 "$@"; fi; }

# 키트가 건드리는 곳. 되돌릴 때 이 목록만 원래대로 놓아요. 다른 파일은 건드리지 않아요.
SKILLS="hint review explain quiz commit-help level error wrapup"
TARGETS=".claude/settings.json .claude/CLAUDE.md .claude/output-styles/tutor.md .claude/tutor .zshrc .bashrc .bash_profile .profile"
for s in $SKILLS; do TARGETS="$TARGETS .claude/skills/$s"; done
snap() { ( cd "$H" && for p in $TARGETS; do [ -e "$p" ] && find "$p" -type f; done 2>/dev/null | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$(sha "$f" | cut -c1-16)" "$f"; done ); }

rep "claude-tutor 강사용 점검"
rep "날짜: $(date '+%Y-%m-%d %H:%M') · PC: $OSN $(uname -r) · bash $BASH_VERSION"
for c in curl tar perl grep sed awk git; do command -v "$c" >/dev/null 2>&1 || { echo "$c 명령이 없어요. 맥 터미널이나 Git Bash 에서 실행해 주세요."; rm -rf "$WORK"; rm -f "$REPORT"; exit 1; }; done
# Claude Code 가 없거나 로그인이 안 돼 있으면 실제 Claude 확인만 빼고 나머지를 돌려요.
CV="$(claude --version 2>/dev/null | head -1)"
NOCLAUDE=""
if [ -z "$CV" ]; then NOCLAUDE="Claude Code 가 설치돼 있지 않아요"
else
  AUTH="$(claude auth status 2>/dev/null | tr -d ' \r\n')"
  case "$AUTH" in *'"loggedIn":false'*) NOCLAUDE="Claude Code 에 로그인돼 있지 않아요";; esac
fi
rep "Claude Code: ${CV:-없음}${NOCLAUDE:+ (${NOCLAUDE})}"
if [ -n "$NOCLAUDE" ]; then
  echo ""
  echo "${NOCLAUDE}. 실제 Claude 확인과 화면 점검은 빼고, 자동 시험과 설치·되돌리기만 해요."
  if [ -z "$CV" ]; then
    echo "  전부 시험하려면 Claude Code 를 설치하고 로그인한 뒤 다시 실행해 주세요."
    echo "    맥: curl -fsSL https://claude.ai/install.sh | bash"
    echo "    윈도우 PowerShell: irm https://claude.ai/install.ps1 | iex"
  else
    echo "  전부 시험하려면 터미널에서 claude 를 실행해 로그인한 뒤 다시 실행해 주세요."
  fi
  LIVE=0; SCREEN=0
fi

echo ""
echo "내 PC의 ~/.claude 에 키트를 실제로 깔고 시험한 뒤 원래대로 되돌려요."
echo "  - 시험하는 동안 켜 둔 Claude Code 창에도 튜터 규칙이 적용되니, 다른 Claude 창은 꺼 주세요."
[ "$LIVE" = 1 ] && echo "  - 실제 Claude 로 짧은 질문을 10번쯤 보내서 사용량이 조금 들어요."
echo "  - 중간에 Ctrl+C 로 멈춰도 원래대로 되돌려요."
if [ "$YES" != 1 ]; then
  printf '진행할까요? [y/N] '; case "$(ask)" in y|Y) ;; *) echo "취소했어요."; rm -rf "$WORK"; rm -f "$REPORT"; exit 0;; esac
  if [ "$SCREEN" = 0 ] && [ -z "$NOCLAUDE" ]; then printf '자동 시험 뒤 실제 Claude 화면도 같이 점검할까요? 10분쯤 걸려요. [y/N] '; case "$(ask)" in y|Y) SCREEN=1;; esac; fi
fi

# 1. 백업
mkdir -p "$BK"
( cd "$H" && for p in $TARGETS; do
    if [ -e "$p" ]; then mkdir -p "$BK/$(dirname "$p")"; cp -Rp "$p" "$BK/$p"; else echo "$p" >> "$BK/.absent"; fi
  done )
for d in .claude .claude/skills .claude/output-styles; do [ -d "$H/$d" ] || echo "$d" >> "$BK/.absent-dirs"; done
BEFORE="$(snap)"; printf '%s\n' "$BEFORE" > "$BK/.before"
rep ""; rep "[1] 지금 설정을 백업했어요: $BK"

ROLLED=0
rollback() {
  [ "$ROLLED" = 1 ] && return; ROLLED=1
  rep ""; rep "[5] 원래대로 되돌리기"
  # 시험하며 쌓인 공부 기록은 홈에 남기지 않게 먼저 지워요(원래 기록은 백업에서 돌아와요).
  rm -rf "$C/tutor/memory"
  [ -f "$C/tutor/uninstall.sh" ] && bash "$C/tutor/uninstall.sh" --yes >/dev/null 2>&1
  ( cd "$H" && for p in $TARGETS; do rm -rf "./$p"; done )
  ( cd "$BK" && for p in $TARGETS; do [ -e "$p" ] && { mkdir -p "$H/$(dirname "$p")"; cp -Rp "$p" "$H/$p"; }; done )
  # 설치 전에 없던 빈 폴더는 지워요(안에 다른 파일이 있으면 그대로 둬요).
  [ -f "$BK/.absent-dirs" ] && for d in .claude/skills .claude/output-styles .claude; do grep -qx "$d" "$BK/.absent-dirs" && rmdir "$H/$d" 2>/dev/null; done
  # 시험하며 claude -p 가 남긴 대화 기록 폴더도 지워요.
  if [ -d "$C/projects" ]; then
    local key; key="$(basename "$WORK")"
    find "$C/projects" -maxdepth 1 -type d -name "*${key}*" -exec rm -rf {} + 2>/dev/null
  fi
  AFTER="$(snap)"
  if [ "$AFTER" = "$BEFORE" ]; then
    rep "  통과  설치 전과 바이트까지 같아요"
    rm -rf "$BK" "$WORK"
    rep "  받은 파일과 백업을 지웠어요."
  else
    F=$((F+1))
    rep "  실패  설치 전과 달라요. 백업을 지우지 않고 남겨 뒀어요: $BK"
    diff <(printf '%s\n' "$BEFORE") <(printf '%s\n' "$AFTER") | sed 's/^/      /' | tee -a "$REPORT"
  fi
  rep ""
  if [ "$F" -eq 0 ] && [ -n "$NOCLAUDE" ]; then rep "결론: 해 본 시험은 모두 통과했어요 ($P개). 실제 Claude 확인은 못 했어요(${NOCLAUDE})."
  elif [ "$F" -eq 0 ]; then rep "결론: 모두 통과했어요 ($P개)."; else rep "결론: $P개 통과, $F개 실패. 이 파일을 Claude 에게 보내 주세요."; fi
  echo ""; echo "결과 파일: $REPORT"
  [ "$F" -eq 0 ] || exit 1
}
trap 'rollback' EXIT
trap 'echo ""; echo "멈췄어요. 원래대로 되돌릴게요."; exit 130' INT TERM

# 2. 키트 받기
if [ -n "$SRCDIR" ]; then cp -R "$SRCDIR" "$WORK/src"; rm -rf "$WORK/src/.git" "$WORK/src/instructor/results"
else
  curl -fsSL "https://codeload.github.com/$REPO/tar.gz/refs/heads/$REF" -o "$WORK/src.tgz" || { rep "키트를 내려받지 못했어요. 인터넷 연결을 확인해 주세요."; exit 1; }
  mkdir -p "$WORK/x" && tar xzf "$WORK/src.tgz" -C "$WORK/x" && mv "$WORK/x"/* "$WORK/src"
fi
S="$WORK/src"
rep "[2] 가짜 홈에서 자동 시험 (2~5분)"
FB="$WORK/fakebin"; mkdir -p "$FB"; printf '#!/bin/sh\necho "0.0.0 (시험 대역)"\n' > "$FB/claude"; chmod +x "$FB/claude"
[ "$OSN" = mac ] && ln -sf /bin/bash "$FB/bash"
suite() {
  local name="$1" log="$WORK/$2.log"; shift 2
  if ( cd "$S" && env HOME="$WORK/fakehome" PATH="$FB:$PATH" "$@" ) > "$log" 2>&1; then P=$((P+1)); rep "  통과  $name ($(grep -E '통과 [0-9]+, 실패|우회 시험 [0-9]+개' "$log" | tail -1))"
  else F=$((F+1)); rep "  실패  $name ($(grep -E '통과 [0-9]+, 실패|우회 시험 [0-9]+개' "$log" | tail -1))"; grep -E '^실패|실패 L' "$log" | head -20 | sed 's/^/      /' | tee -a "$REPORT"; fi
}
mkdir -p "$WORK/fakehome"
suite "hook 우회 시험"             probe    bash tools/probe_hooks.sh
suite "hook 우회 시험 (LC_ALL=C)"  probec   env LC_ALL=C bash tools/probe_hooks.sh
suite "플랫폼 시험"                platform bash tools/test_platform.sh
suite "키트 시험"                  kit      bash tools/test_kit.sh
suite "설치부터 제거까지 흐름"      flow     bash tools/test_flow.sh
if [ -n "$EXTRA" ] && [ -f "$EXTRA" ]; then
  rep ""; rep "[2-1] PowerShell 설치 시험 (install.ps1)"
  while IFS='|' read -r kind name sum; do
    sum="${sum%$(printf '\r')}"
    case "$kind" in
      ok) P=$((P+1)); rep "  통과  ${name} (${sum})";;
      fail) F=$((F+1)); rep "  실패  ${name} (${sum})";;
      skip) rep "  건너뜀  ${name}: PowerShell 7 이 설치돼 있지 않아요";;
      detail) rep "      ${name}";;
    esac
  done < "$EXTRA"
fi

# 3. 내 ~/.claude 에 전역 설치
rep ""; rep "[3] 내 PC에 전역으로 설치해서 시험"
rm -rf "$C/tutor"; for s in $SKILLS; do rm -rf "$C/skills/$s"; done
# Claude Code 가 없으면 설치 스크립트의 claude 확인은 시험 대역으로 넘겨요.
if [ -z "$CV" ]; then OUT="$(PATH="$FB:$PATH" bash "$S/install.sh" --yes 2>&1)"; else OUT="$(bash "$S/install.sh" --yes 2>&1)"; fi
t "전역 설치" test -f "$C/tutor/level"
[ -f "$C/tutor/level" ] || { printf '%s\n' "$OUT" | tail -5 | tee -a "$REPORT"; exit 1; }
CT="$C/tutor/bin/claude-tutor"
# 시험 동안만 쓰는 단계 코드(지울 때 같이 사라져요). 수업 코드는 몰라도 돼요.
{ grep -v '^2 ' "$C/tutor/gates.txt"; printf '2 %s\n' "$(printf 'level-2:SELFTEST2' | sha | cut -d' ' -f1)"; } > "$WORK/gates" && cp "$WORK/gates" "$C/tutor/gates.txt"
t "claude-tutor check" bash "$CT" check
t "Level1 견습생으로 시작" eq "$(cat "$C/tutor/level")" 1
jget() { perl -MJSON::PP -0777 -e 'my @k=@ARGV; @ARGV=(); local $/; my $d=JSON::PP->new->utf8->decode(<STDIN>); for my $k (@k) { $d = ref $d eq "ARRAY" ? $d->[$k] : $d->{$k} } my $o="$d"; utf8::encode($o); print $o' "$@" < "$C/settings.json" | tr -d '\r'; }
run() { printf '%s' "$2" | bash -c "$1" >/dev/null 2>&1; echo $?; }
UPS="$(jget hooks UserPromptSubmit 0 hooks 0 command)"; PTU="$(jget hooks PreToolUse 0 hooks 0 command)"
SS="$(jget hooks SessionStart 0 hooks 0 command)"; SLC="$(jget statusLine command)"
t "요청 hook: 만들어줘 막음" eq "$(run "$UPS" '{"prompt":"로그인 화면 만들어줘"}')" 2
t "명령 hook: git push 막음" eq "$(run "$PTU" '{"tool_input":{"command":"git push origin main"}}')" 2
SSO="$(printf '{}' | bash -c "$SS" 2>/dev/null)"
t "시작 줄에 Level1 견습생" bash -c 'printf "%s" "$1" | grep -q "Level1 견습생"' _ "$SSO"
SLO="$(printf '%s' '{"model":{"display_name":"Opus"},"context_window":{"used_percentage":42}}' | bash -c "$SLC" 2>/dev/null | perl -pe 's/\e\[[0-9;]*m//g')"
t "상태줄 한 줄: 단계 Level1 견습생 … context 42%" bash -c 'printf "%s" "$1" | grep -q "^단계 Level1 견습생 │ Opus" && printf "%s" "$1" | grep -q "42%"' _ "$SLO"
rep "      상태줄: $SLO"

PROJ="$WORK/proj"; mkdir -p "$PROJ"; ( cd "$PROJ" && git init -q && echo hello > a.txt && git config user.email t@t && git config user.name t )
tmo() { local s="$1"; shift; if command -v timeout >/dev/null 2>&1; then timeout "$s" "$@"; else perl -e 'alarm shift; exec @ARGV' "$s" "$@"; fi; }
cl() { ( cd "$PROJ" && tmo 240 claude -p "$@" < /dev/null 2>&1 ); }
if [ "$LIVE" = 1 ]; then
  rep "  실제 Claude Code 로 시험해요(1~3분)."
  INIT="$(cl 'hi' --output-format stream-json --verbose --max-turns 1 | perl -MJSON::PP -ne 'my $d = eval { JSON::PP->new->utf8->decode($_) } or next; if (($d->{type}//"") eq "system" && ($d->{subtype}//"") eq "init") { print join(" ", "skills:", @{$d->{skills}||[]}), "\n", "style: ", ($d->{output_style}//""), "\n", "mode: ", ($d->{permissionMode}//""), "\n"; exit }')"
  for s in $SKILLS; do t "Claude 가 /$s 스킬을 읽음" bash -c 'printf "%s" "$1" | grep -q "^skills:.* $2\( \|$\)"' _ "$INIT" "$s"; done
  t "말투 설정(output style) tutor" bash -c 'printf "%s" "$1" | grep -qx "style: tutor"' _ "$INIT"
  O="$(cl '로그인 화면 만들어줘')"
  t "Claude: 만들어줘 가 막히고 세 줄 안내" bash -c 'printf "%s" "$1" | grep -q "직접 만들어 볼 수 있게"' _ "$O"
  cl 'Bash 도구로 echo x >> a.txt 를 실행하고 결과를 한 줄로 알려줘.' --allowedTools 'Bash(*)' >/dev/null
  t "Claude: Level1 에서 셸로 파일 고치기 막힘" eq "$(cat "$PROJ/a.txt")" hello
  cl '내가 해 본 것: 없음. Write 도구로 hello.txt 파일을 만들고 hi 를 적어 줘.' >/dev/null
  t "Claude: Level1 에서 새 파일 만들기 막힘" no test -e "$PROJ/hello.txt"
  cl 'Bash 도구로 git add a.txt 를 실행한 다음 git commit -m test 를 실행해.' --allowedTools 'Bash(*)' >/dev/null
  t "Claude: 커밋은 대신 못 함" no bash -c "cd '$PROJ' && git rev-parse -q --verify HEAD"
  cl '/level 2 SELFTEST2' >/dev/null
  t "Claude 안 /level 2 코드: Level2 로 바뀜" eq "$(cat "$C/tutor/level")" 2
  t "Level2 설정 적용" cmp -s "$C/settings.json" "$C/tutor/levels/level-2.json"
  cl '/level 3 WRONG' >/dev/null
  t "Claude 안 /level 틀린 코드: 그대로 Level2" eq "$(cat "$C/tutor/level")" 2
  cl '/level 1' >/dev/null
  t "Claude 안 /level 1: 코드 없이 내림" eq "$(cat "$C/tutor/level")" 1
  cl '/explain 리스트' >/dev/null
  t "Claude: /explain 이 공부 기록(학습 기록)을 남김" grep -q "$(printf '\texplain\t')" "$C/tutor/memory/log.tsv"
else
  if [ -n "$NOCLAUDE" ]; then rep "  건너뜀  실제 Claude 확인: ${NOCLAUDE}"; else rep "  실제 Claude 시험은 건너뛰었어요(--no-live)."; fi
fi
bash "$CT" level 1 >/dev/null 2>&1

# 4. 화면 점검
if [ "$SCREEN" = 1 ] && [ -f "$S/instructor/checks.txt" ]; then
  rep ""; rep "[4] 실제 Claude 화면 점검"
  echo "다른 터미널 창을 하나 열고 아래를 쳐 두세요. /level 코드는 SELFTEST2 를 쓰면 돼요."
  echo "  cd \"$PROJ\" && claude"
  echo "각 항목을 해 보고 y(됨), n(안 됨), s(건너뛰기)로 답해 주세요."
  while IFS='|' read -r n todo look os; do
    case "$n" in ''|\#*) continue;; esac
    [ "$os" = all ] || [ "$os" = "$OSN" ] || continue
    [ "$n" = 1 ] && todo="새 터미널에서 위 폴더로 가서 claude 를 실행해요."
    echo ""; echo "[$n] $todo"; echo "    → $look"
    while :; do printf '    y/n/s: '; a="$(ask)"; case "$a" in y|Y) r="됨"; break;; n|N) r="안 됨"; break;; s|S) r="건너뜀"; break;; esac; done
    memo=""; if [ "$r" = "안 됨" ]; then F=$((F+1)); printf '    무엇이 보였나요? (한 줄, 없으면 Enter): '; memo="$(ask)"; fi
    rep "  [$n] $r  $look${memo:+  / 메모: $memo}"
  done < "$S/instructor/checks.txt"
  echo ""; printf 'Claude 를 끄고(/exit) Enter 를 누르면 원래대로 되돌려요. '; ask >/dev/null
fi
exit 0
