#!/usr/bin/env bash
# 사용: tools/set_gate.sh 2 코드    (kit/gates.txt 에 해시만 적어요. 코드 자체는 레포에 남기지 않아요)
set -eu
N="$1"; CODE="$2"
F="$(cd "$(dirname "$0")/.." && pwd)/kit/gates.txt"
H="$(printf 'level-%s:%s' "$N" "$CODE" | { sha256sum 2>/dev/null || shasum -a 256; } | cut -d' ' -f1)"
touch "$F"
grep -v "^$N " "$F" > "$F.tmp" || true
echo "$N $H" >> "$F.tmp"
sort "$F.tmp" > "$F"; rm -f "$F.tmp"
echo "Level$N 코드를 바꿨어요 (해시 ${H:0:8}...)"
