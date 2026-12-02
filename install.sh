#!/usr/bin/env bash
# claude-tutor 설치 (맥, 윈도우 Git Bash)
#   curl -fsSL https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.sh | bash
# 옵션: --yes 질문 없이 진행, --update 업데이트(단계 유지)
#       --project 폴더  전역(~/.claude) 대신 그 폴더 안(.claude/)에만 설치해요. PATH 줄도 넣지 않아요.
set -u
REPO="${CLAUDE_TUTOR_REPO:-woogi-kang/claude-tutor}"
YES="${CLAUDE_TUTOR_YES:-0}"; UPDATE=0; PROJECT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --yes) YES=1;; --update) UPDATE=1;;
    --project) PROJECT="${2:-}"; [ -n "$PROJECT" ] || { echo "설치를 멈췄어요: --project 뒤에 폴더를 적어 주세요."; exit 1; }; shift;;
  esac
  shift
done
if [ -n "$PROJECT" ]; then
  bad_path() { case "$1" in *[[:space:]\"\'\|\&\\]*) echo "설치를 멈췄어요: 폴더 경로에 띄어쓰기나 따옴표가 없어야 해요: $1"; exit 1;; esac; }
  bad_path "$PROJECT"
  mkdir -p "$PROJECT" 2>/dev/null
  PROJECT="$(cd "$PROJECT" 2>/dev/null && pwd)" || { echo "설치를 멈췄어요: 폴더를 열 수 없어요."; exit 1; }
  bad_path "$PROJECT"
  [ "$PROJECT" = "$HOME" ] && { echo "설치를 멈췄어요: 홈 폴더 말고 연습용 폴더를 골라 주세요."; exit 1; }
  CLAUDE_HOME="$PROJECT/.claude"
else
  CLAUDE_HOME="${CLAUDE_HOME:-$HOME/.claude}"
fi
TUTOR_DIR="$CLAUDE_HOME/tutor"

say() { printf '%s\n' "$*"; }
die() { say "설치를 멈췄어요: $*"; exit 1; }
sha() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }

# 1. 환경 확인
# Claude Code가 없으면 맥은 brew, 윈도우는 winget 으로 설치할지 물어요.
# 방금 설치했다면 아직 로그인 전이라 끝에 알려 줘요(claude auth status 는 ~/.claude 에 파일을 만들어서 부르지 않아요).
NEEDLOGIN=0
OSK="$(uname -s)"
find_claude() {
  command -v claude >/dev/null 2>&1 && return 0
  local la="${LOCALAPPDATA:-}" d
  [ -n "$la" ] && command -v cygpath >/dev/null 2>&1 && la="$(cygpath -u "$la")"
  for d in "$HOME/.local/bin" /opt/homebrew/bin /usr/local/bin ${la:+"$la/Microsoft/WinGet/Links"}; do
    if [ -x "$d/claude" ] || [ -x "$d/claude.exe" ]; then PATH="$d:$PATH"; export PATH; return 0; fi
  done
  return 1
}
if ! find_claude; then
  ICMD=""
  case "$OSK" in
    Darwin) command -v brew >/dev/null 2>&1 && ICMD="brew install --cask claude-code";;
    MINGW*|MSYS*|CYGWIN*) command -v winget >/dev/null 2>&1 && ICMD="winget install --id Anthropic.ClaudeCode -e --accept-source-agreements --accept-package-agreements";;
  esac
  if [ -n "$ICMD" ] && [ "$YES" != "1" ]; then
    say "Claude Code가 설치돼 있지 않아요. 아래 명령으로 지금 설치할 수 있어요."
    say "  $ICMD"
    printf '지금 설치할까요? [Y/n] '
    read -r ans < /dev/tty 2>/dev/null || ans=n
    case "$ans" in ""|y|Y) $ICMD || die "Claude Code 설치에 실패했어요. 위 메시지를 확인해 주세요.";; *) die "Claude Code를 먼저 설치한 뒤 다시 실행해 주세요.";; esac
    find_claude || die "Claude Code는 설치했지만 claude 명령을 아직 못 찾았어요. 새 터미널을 열고 설치 명령을 다시 실행해 주세요."
    say "Claude Code를 설치했어요."; NEEDLOGIN=1
  else
    case "$OSK" in
      Darwin) die "claude 명령을 못 찾았어요. 먼저 Claude Code를 설치해 주세요.
  Homebrew가 있으면: brew install --cask claude-code
  없으면: curl -fsSL https://claude.ai/install.sh | bash";;
      MINGW*|MSYS*|CYGWIN*) die "claude 명령을 못 찾았어요. 먼저 Claude Code를 설치해 주세요.
  winget install --id Anthropic.ClaudeCode -e
  winget이 없으면 PowerShell에서: irm https://claude.ai/install.ps1 | iex";;
      *) die "claude 명령을 못 찾았어요. 먼저 Claude Code를 설치해 주세요: curl -fsSL https://claude.ai/install.sh | bash";;
    esac
  fi
fi
for c in grep sed awk cp; do command -v "$c" >/dev/null 2>&1 || die "$c 가 없어요. Git Bash나 맥 터미널에서 실행해 주세요."; done

# 2. 키트 파일 위치 찾기 (로컬 폴더, 환경변수, 릴리스 내려받기 순서)
SRC=""
SELF="${BASH_SOURCE[0]:-}"
if [ -n "${CLAUDE_TUTOR_SRC:-}" ]; then SRC="$CLAUDE_TUTOR_SRC"
elif [ -n "$SELF" ] && [ -f "$SELF" ] && [ -d "$(dirname "$SELF")/kit" ]; then SRC="$(cd "$(dirname "$SELF")" && pwd)"
else
  command -v curl >/dev/null 2>&1 || die "curl 이 없어요. 릴리스 페이지에서 압축 파일을 내려받아 풀고 bash install.sh 를 입력해 주세요."
  TMP="$(mktemp -d)"
  BASE="https://github.com/$REPO/releases/latest/download"
  say "최신 버전을 받고 있어요..."
  curl -fsSL "$BASE/claude-tutor.tar.gz" -o "$TMP/claude-tutor.tar.gz" || die "내려받지 못했어요. 인터넷 연결을 확인해 주세요."
  curl -fsSL "$BASE/SHA256SUMS" -o "$TMP/SHA256SUMS" || die "체크섬 파일을 받지 못했어요."
  WANT="$(grep ' claude-tutor.tar.gz$' "$TMP/SHA256SUMS" | cut -d' ' -f1)"
  [ -n "$WANT" ] && [ "$(sha "$TMP/claude-tutor.tar.gz")" = "$WANT" ] || die "체크섬이 맞지 않아요. 다시 시도해 주세요."
  tar xzf "$TMP/claude-tutor.tar.gz" -C "$TMP" || die "압축을 풀지 못했어요."
  SRC="$TMP/claude-tutor"
fi
[ -d "$SRC/kit" ] || die "kit 폴더를 못 찾았어요: $SRC"
VERSION="$(cat "$SRC/VERSION" 2>/dev/null || echo dev)"

# 3. 무엇을 할지 보여 주고 물어요
say "claude-tutor $VERSION 을 설치해요."
if [ -n "$PROJECT" ]; then
  say "  설치할 곳: $CLAUDE_HOME (이 폴더에서 claude 를 실행할 때만 켜져요. ~/.claude 와 셸 설정은 건드리지 않아요)"
else
  say "  설치할 곳: $CLAUDE_HOME (CLAUDE.md, settings.json, skills, output-styles, tutor)"
fi
say "  원래 파일은 $TUTOR_DIR/backup 에 먼저 복사해 둬요."
if [ "$YES" != "1" ]; then
  printf '진행할까요? [y/N] '
  read -r ans < /dev/tty 2>/dev/null || ans=n
  case "$ans" in y|Y) ;; *) say "설치를 취소했어요."; exit 0;; esac
fi

mkdir -p "$CLAUDE_HOME" "$TUTOR_DIR/backup"

SKILLS="hint review explain quiz commit-help level error wrapup"
# 4. 백업: 우리 파일이 아닌 것만 복사한다. 처음부터 없던 것은 ABSENT에 적어요.
TS="$(date +%Y%m%d-%H%M%S)-$$"; BK="$TUTOR_DIR/backup/$TS"; mkdir -p "$BK"; : > "$BK/ABSENT"
MARK="<!-- claude-tutor -->"
backup_item() {  # $1 = CLAUDE_HOME 기준 상대 경로, $2 = 우리 것인지(1/0)
  local p="$1" ours="$2"
  if [ ! -e "$CLAUDE_HOME/$p" ]; then echo "$p" >> "$BK/ABSENT"; return; fi
  [ "$ours" = "1" ] && return
  mkdir -p "$BK/$(dirname "$p")"; cp -R "$CLAUDE_HOME/$p" "$BK/$p"
}
ours_settings=0
for f in "$SRC"/kit/levels/level-*.json "$TUTOR_DIR"/levels/level-*.json; do
  [ -f "$f" ] && cmp -s "$f" "$CLAUDE_HOME/settings.json" && ours_settings=1
done
backup_item settings.json "$ours_settings"
ours_md=0; grep -q "$MARK" "$CLAUDE_HOME/CLAUDE.md" 2>/dev/null && ours_md=1
backup_item CLAUDE.md "$ours_md"
backup_item output-styles/tutor.md 0
for s in $SKILLS; do backup_item "skills/$s" 0; done
# 폴더 설치: git add . 로 키트 설정이 커밋되지 않게 .claude/.gitignore 를 둬요(없을 때만).
[ -n "$PROJECT" ] && backup_item .gitignore 0
[ -s "$BK/ABSENT" ] || rm -f "$BK/ABSENT"; : > "$BK/.keep"

# 5. 파일 깔기
mkdir -p "$TUTOR_DIR/hooks" "$TUTOR_DIR/bin" "$TUTOR_DIR/levels" "$CLAUDE_HOME/skills" "$CLAUDE_HOME/output-styles"
cp "$SRC"/kit/hooks/*.sh "$TUTOR_DIR/hooks/"
cp "$SRC"/kit/bin/* "$TUTOR_DIR/bin/"
cp "$SRC"/kit/levels/*.json "$TUTOR_DIR/levels/"
cp "$SRC/kit/gates.txt" "$TUTOR_DIR/gates.txt" 2>/dev/null
cp "$SRC/kit/uninstall.sh" "$TUTOR_DIR/uninstall.sh"
cp "$SRC/install.sh" "$TUTOR_DIR/install.sh" 2>/dev/null
cp "$SRC/kit/CLAUDE.md" "$CLAUDE_HOME/CLAUDE.md"
cp "$SRC/kit/output-styles/tutor.md" "$CLAUDE_HOME/output-styles/tutor.md"
for s in $SKILLS; do rm -rf "$CLAUDE_HOME/skills/$s"; cp -R "$SRC/kit/skills/$s" "$CLAUDE_HOME/skills/$s"; done
[ -n "$PROJECT" ] && [ ! -e "$CLAUDE_HOME/.gitignore" ] && echo '*' > "$CLAUDE_HOME/.gitignore"
# 공부 기록 폴더(오답노트, 복습 노트, 학습 기록). 업데이트와 다시 설치는 안의 파일을 건드리지 않아요.
mkdir -p "$TUTOR_DIR/memory/recap"
[ -f "$TUTOR_DIR/memory/FORMAT" ] || echo 1 > "$TUTOR_DIR/memory/FORMAT"
[ -f "$TUTOR_DIR/memory/.gitignore" ] || echo '*' > "$TUTOR_DIR/memory/.gitignore"
# 지울 때 남겨 둔 기록이 있고 지금 기록이 비어 있으면 다시 가져올지 물어요.
if [ -z "$PROJECT" ] && [ "$YES" != "1" ] && [ -z "$(ls -A "$TUTOR_DIR/memory/recap" 2>/dev/null)" ] && [ ! -e "$TUTOR_DIR/memory/wrong.md" ] && [ ! -e "$TUTOR_DIR/memory/log.tsv" ]; then
  OLDN="$(ls -1d "$HOME"/claude-tutor-notes-*/ 2>/dev/null | sort | tail -1)"
  if [ -n "$OLDN" ]; then
    printf '예전 공부 기록이 있어요: %s\n다시 가져올까요? [Y/n] ' "$OLDN"
    read -r ans < /dev/tty 2>/dev/null || ans=n
    case "$ans" in n|N) ;; *) cp -R "$OLDN". "$TUTOR_DIR/memory/" && say "공부 기록을 가져왔어요.";; esac
  fi
fi
[ -f "$SRC/learned.md" ] && cp "$SRC/learned.md" "$TUTOR_DIR/learned.md"
[ -f "$SRC/errors.md" ] && cp "$SRC/errors.md" "$TUTOR_DIR/errors.md"
echo "$VERSION" > "$TUTOR_DIR/VERSION"
# 폴더 설치: 키트 파일 안의 ~/.claude 경로를 이 폴더 경로로 바꿔요.
if [ -n "$PROJECT" ]; then
  echo "$PROJECT" > "$TUTOR_DIR/project"
  for f in "$TUTOR_DIR"/hooks/*.sh "$TUTOR_DIR"/bin/* "$TUTOR_DIR/uninstall.sh" "$TUTOR_DIR"/levels/*.json "$CLAUDE_HOME/CLAUDE.md" $(for s in $SKILLS; do echo "$CLAUDE_HOME/skills/$s/SKILL.md"; done); do
    [ -f "$f" ] || continue
    sed -e "s|\$HOME/\.claude/tutor|$TUTOR_DIR|g" -e "s|~/\.claude/tutor|$TUTOR_DIR|g" \
        -e "s|\$HOME/\.claude|$CLAUDE_HOME|g" -e "s|전역 CLAUDE\.md|이 폴더의 CLAUDE.md|g" "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  done
fi
chmod +x "$TUTOR_DIR"/hooks/*.sh "$TUTOR_DIR"/bin/* "$TUTOR_DIR/uninstall.sh" 2>/dev/null

# 6. 단계: 업데이트나 다시 설치면 지금 단계를 유지해요.
LEVEL="$(cat "$TUTOR_DIR/level" 2>/dev/null || echo 1)"
case "$LEVEL" in 1|2|3) ;; *) LEVEL=1;; esac
cp "$TUTOR_DIR/levels/level-$LEVEL.json" "$CLAUDE_HOME/settings.json"
echo "$LEVEL" > "$TUTOR_DIR/level"

# 7. PATH 줄 (표시 주석으로 감싸서 제거 때 정확히 지워요). 폴더 설치는 넣지 않아요.
add_path() {
  [ -n "$PROJECT" ] && return
  local rc="$1"
  grep -q '# claude-tutor begin' "$rc" 2>/dev/null && return
  [ -e "$rc" ] || echo "$rc" >> "$TUTOR_DIR/created_files"
  # 파일 끝에 줄바꿈이 없을 때만 한 줄 띄워요. 그래야 제거할 때 원래 모양 그대로 돌아가요.
  [ -s "$rc" ] && [ -n "$(tail -c1 "$rc")" ] && printf '\n' >> "$rc"
  { printf '# claude-tutor begin\n'; printf 'export PATH="$HOME/.claude/tutor/bin:$PATH"\n'; printf '# claude-tutor end\n'; } >> "$rc"
}
add_path "$HOME/.bashrc"
case "${SHELL:-}" in *zsh*) add_path "$HOME/.zshrc";; esac
[ -f "$HOME/.zshrc" ] && add_path "$HOME/.zshrc"
if [ -z "$PROJECT" ] && [ ! -f "$HOME/.bash_profile" ] && [ ! -f "$HOME/.profile" ]; then
  printf '[ -f ~/.bashrc ] && . ~/.bashrc\n' > "$HOME/.bash_profile"
  echo "$HOME/.bash_profile" >> "$TUTOR_DIR/created_files"
fi

# 8. 확인
say ""
PATH="$TUTOR_DIR/bin:$PATH" bash "$TUTOR_DIR/bin/claude-tutor" check
say ""
if [ -n "$PROJECT" ]; then
  say "설치를 마쳤어요. cd $PROJECT 뒤 claude 를 실행하면 맨 위에 claude-tutor $VERSION · Level$LEVEL 줄이 보여요."
  say "키트 명령은 bash $TUTOR_DIR/bin/claude-tutor status 처럼 입력해요."
else
  say "설치를 마쳤어요. 새 터미널에서 claude 를 실행하면 맨 위에 claude-tutor $VERSION · Level$LEVEL 줄이 보여요."
fi
if [ "$NEEDLOGIN" = 1 ]; then say "Claude Code에 아직 로그인하지 않았어요. claude 를 처음 실행하면 나오는 안내대로 로그인해 주세요."; fi
