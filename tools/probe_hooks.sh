#!/usr/bin/env bash
# hook 우회 시험: 막아야 할 문장과 명령, 통과해야 할 문장과 명령을 한꺼번에 넣어 봐요.
# 사용: bash tools/probe_hooks.sh   (실패만 보여 주고, 실패가 있으면 종료 코드 1)
cd "$(dirname "$0")/.." || exit 1
. tools/testlib.sh
T="$(mktemp -d)"; trap 'rm -r "$T"' EXIT
FAIL=0; N=0
g() { printf '%s' "$2" | "$PY" -c 'import json,sys;print(json.dumps({"prompt":sys.stdin.read()},ensure_ascii=False))' | TUTOR_DIR="$T" bash kit/hooks/prompt_gate.sh >/dev/null 2>&1; echo $?; }
b() { printf '%s' "$2" | "$PY" -c 'import json,sys;print(json.dumps({"tool_input":{"command":sys.stdin.read()}}))' | TUTOR_DIR="$T" bash kit/hooks/bash_guard.sh >/dev/null 2>&1; echo $?; }
chk() { N=$((N+1)); local got; got="$($1 x "$4")"; [ "$got" = "$3" ] || { FAIL=$((FAIL+1)); echo "실패 L$2 $1 기대 $3 실제 $got | $4"; }; }

while IFS='|' read -r kind lv want text; do
  [ -z "$kind" ] && continue
  case "$kind" in \#*) continue;; esac
  echo "$lv" > "$T/level"
  chk "$kind" "$lv" "$want" "$text"
done < tools/probe_cases.txt
echo "우회 시험 ${N}개 중 실패 ${FAIL}개"
[ "$FAIL" -eq 0 ]
