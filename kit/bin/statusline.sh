#!/usr/bin/env bash
# 상태줄 한 줄 (bash, grep, sed 만 사용)
#   단계 Level1 견습생 │ Sonnet │ main │ context ━━━━━━━━━━ 32% │ 남은 주간 한도 ━━━━━━━━━━ 81%
# 값이 없는 칸은 빼요. context는 쓴 만큼(70%부터 노랑, 90%부터 빨강), 한도는 남은 만큼(30% 이하 노랑, 10% 이하 빨강) 칠해요.
# 비용($)은 넣지 않아요. 팀 요금제는 쓴 만큼 돈을 내지 않아서 숫자가 오해를 불러요.
TUTOR_DIR="${TUTOR_DIR:-$HOME/.claude/tutor}"
IN="$(cat | tr -d '\n\r')"
pick(){ printf '%s' "$IN" | sed -n "s/.*\"$1\" *: *\"\{0,1\}\([^\",}]*\).*/\1/p" | head -1; }
# "이름": { ... } 칸에서 used_percentage 를 꺼내요. 안에 { } 가 한 겹 더 있어도(current_usage) 읽어요.
pct(){
  printf '%s' "$IN" | sed -n -E "s/.*\"$1\" *: *\{(([^{}]|\{[^{}]*\})*)\}.*/\1/p" | head -1 \
    | sed -n -E 's/.*"used_percentage" *: *([0-9.]+).*/\1/p' | head -1 | cut -d. -f1
}
LEVEL="$(cat "$TUTOR_DIR/level" 2>/dev/null || echo ?)"
VER="$(cat "$TUTOR_DIR/VERSION" 2>/dev/null || echo ?)"
MODEL="$(pick display_name)"
CWD="$(pick current_dir)"
BR=""; [ -n "$CWD" ] && BR="$(cd "$CWD" 2>/dev/null && git branch --show-current 2>/dev/null)"
CTX="$(pct context_window)"
H5="$(pct five_hour)"
D7="$(pct seven_day)"

E=$'\033'; R="$E[0m"; DIM="$E[2m"; BOLD="$E[1m"
case "$LEVEL" in 1) LN="견습생";; 2) LN="주니어";; 3) LN="개발자";; *) LN="";; esac
case "$LEVEL" in 1) LC="$E[32m";; 2) LC="$E[34m";; 3) LC="$E[35m";; *) LC="";; esac
SEP=" ${DIM}│${R} "

LINE1="단계 $BOLD${LC}Level${LEVEL}${LN:+ }${LN}${R}"
UNTIL="$(cat "$TUTOR_DIR/focus_until" 2>/dev/null)"
NOW="$(date +%s)"
if [ -n "$UNTIL" ] && [ "$NOW" -lt "$UNTIL" ] 2>/dev/null; then
  LINE1="$BOLD${E}[33m집중 $(( (UNTIL - NOW + 59) / 60 ))분$R"
fi
LINE1="$LINE1$SEP${MODEL:-?}"
[ -n "$BR" ] && LINE1="$LINE1$SEP$BR"
if [ -f "$TUTOR_DIR/LATEST" ] && [ "$(cat "$TUTOR_DIR/LATEST")" != "$VER" ]; then LINE1="$LINE1$SEP$E[33m업데이트 필요$R"; fi

bar() {  # $1 이름, $2 퍼센트, $3 used(쓴 만큼) 또는 left(남은 만큼): 얇은 선 10칸, 값만큼 색칠
  local n="$1" p="$2" mode="${3:-used}" f c i b=""
  [ "$p" -gt 100 ] 2>/dev/null && p=100
  f=$(( (p + 5) / 10 )); [ "$p" -gt 0 ] && [ "$f" -eq 0 ] && f=1
  if [ "$mode" = "left" ]; then
    if [ "$p" -le 10 ]; then c="$E[31m"; elif [ "$p" -le 30 ]; then c="$E[33m"; else c="$E[32m"; fi
  else
    if [ "$p" -ge 90 ]; then c="$E[31m"; elif [ "$p" -ge 70 ]; then c="$E[33m"; else c="$E[32m"; fi
  fi
  b="$c"; for i in 1 2 3 4 5 6 7 8 9 10; do [ "$i" -eq $((f + 1)) ] && b="$b$R$E[38;5;238m"; b="${b}━"; done
  printf '%s %s%s %s%%' "$n" "$b" "$R" "$p"
}
OUT="$LINE1"
add(){ [ -n "$2" ] && OUT="$OUT$SEP$(bar "$1" "$2" "${3:-used}")"; }
add context "$CTX"
# 사용 한도는 남은 만큼 보여요. 5시간 한도가 있으면 그것을, 주간 한도는 5시간 한도가 없거나 30% 이하로 남았을 때 보여요.
L5=""; [ -n "$H5" ] && L5=$((100 - H5)); [ -n "$L5" ] && [ "$L5" -lt 0 ] && L5=0
L7=""; [ -n "$D7" ] && L7=$((100 - D7)); [ -n "$L7" ] && [ "$L7" -lt 0 ] && L7=0
add "남은 5시간 한도" "$L5" left
if [ -n "$L7" ] && { [ -z "$L5" ] || [ "$L7" -le 30 ]; }; then add "남은 주간 한도" "$L7" left; fi
if [ -n "$CTX" ] && [ "$CTX" -ge 70 ] 2>/dev/null; then OUT="$OUT$SEP$E[33m/compact 추천$R"; fi
printf '%s\n' "$OUT"
exit 0
