#!/usr/bin/env bash
# 상태줄: Level1 · Sonnet · main · ctx 8% · 5h 23% · 7d 4%   (bash, grep, sed 만 사용)
# 비용($)은 넣지 않아요. 팀 요금제는 쓴 만큼 돈을 내지 않아서 숫자가 오해를 불러요.
TUTOR_DIR="${TUTOR_DIR:-$HOME/.claude/tutor}"
IN="$(cat | tr -d '\n\r')"
pick(){ printf '%s' "$IN" | sed -n "s/.*\"$1\" *: *\"\{0,1\}\([^\",}]*\).*/\1/p" | head -1; }
pct(){ printf '%s' "$IN" | sed -n "s/.*\"$1\" *: *{[^}]*\"used_percentage\" *: *\([0-9.]*\).*/\1/p" | head -1 | cut -d. -f1; }
LEVEL="$(cat "$TUTOR_DIR/level" 2>/dev/null || echo ?)"
VER="$(cat "$TUTOR_DIR/VERSION" 2>/dev/null || echo ?)"
MODEL="$(pick display_name)"
CWD="$(pick current_dir)"
BR="$(cd "$CWD" 2>/dev/null && git branch --show-current 2>/dev/null)"
CTX="$(pct context_window)"
H5="$(pct five_hour)"
D7="$(pct seven_day)"

OUT="Level$LEVEL"
UNTIL="$(cat "$TUTOR_DIR/focus_until" 2>/dev/null)"
NOW="$(date +%s)"
if [ -n "$UNTIL" ] && [ "$NOW" -lt "$UNTIL" ] 2>/dev/null; then
  OUT="집중 $(( (UNTIL - NOW + 59) / 60 ))분"
fi
OUT="$OUT · ${MODEL:-?}"
[ -n "$BR" ] && OUT="$OUT · $BR"
[ -n "$CTX" ] && OUT="$OUT · ctx ${CTX}%"
[ -n "$H5" ] && OUT="$OUT · 5h ${H5}%"
[ -n "$D7" ] && OUT="$OUT · 7d ${D7}%"
if [ -f "$TUTOR_DIR/LATEST" ] && [ "$(cat "$TUTOR_DIR/LATEST")" != "$VER" ]; then OUT="$OUT · 업데이트 필요"; fi
printf '%s\n' "$OUT"
