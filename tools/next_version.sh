#!/usr/bin/env bash
# 오늘(한국 시간) 날짜로 다음 버전을 정해요. 같은 날 태그가 있으면 .2, .3 을 붙여요.
set -eu
BASE="$(TZ=Asia/Seoul date +%Y.%-m.%-d)"
VER="$BASE"; n=2
while git rev-parse -q --verify "refs/tags/v$VER" >/dev/null; do VER="$BASE.$n"; n=$((n+1)); done
echo "$VER"
