#!/usr/bin/env bash
# 시험 스크립트가 같이 쓰는 도구. 맥(bash 3.2, BSD 도구), 윈도우 Git Bash, 리눅스에서 똑같이 돌게 해요.
PY="$(command -v python3 2>/dev/null)"
# 윈도우의 python3 는 스토어로 보내는 가짜일 수 있어서 실제로 돌려 봐요.
if [ -z "$PY" ] || ! "$PY" -c 'pass' >/dev/null 2>&1; then PY="$(command -v python 2>/dev/null)"; fi
export PYTHONIOENCODING=utf-8 PYTHONUTF8=1
sha256() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$@"; else shasum -a 256 "$@"; fi; }
strip_ansi() { perl -pe 's/\e\[[0-9;]*m//g'; }
# 파일 경로를 파이썬에 넘기지 않고 stdin 으로 넘겨요. 윈도우 파이썬은 /c/... 경로를 못 읽어요.
json_file_ok() { "$PY" -c 'import json,sys;json.load(sys.stdin)' < "$1"; }
json_str_ok() { printf '%s' "$1" | "$PY" -c 'import json,sys;json.load(sys.stdin)'; }
tmo() { local s="$1"; shift; if command -v timeout >/dev/null 2>&1; then timeout "$s" "$@"; else perl -e 'alarm shift; exec @ARGV' "$s" "$@"; fi; }
# curl 에 줄 file:// 주소. 윈도우 curl 은 /tmp/... 같은 Git Bash 경로를 몰라서 C:/... 로 바꿔요.
fileurl() { if command -v cygpath >/dev/null 2>&1; then printf 'file:///%s' "$(cygpath -m "$1")"; else printf 'file://%s' "$1"; fi; }
