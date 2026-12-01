#!/usr/bin/env bash
# 다음 버전을 정해요. 사용: tools/next_version.sh [patch|minor|major]   (기본 patch)
# 태그 중 vX.Y.Z 모양(semver)만 봐요. 예전 날짜 태그(v2026.12.1)는 셈에서 빼요.
# semver 태그가 하나도 없으면 0.1.0 부터 시작해요.
set -eu
BUMP="${1:-patch}"
LAST="$(git tag -l 'v*' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sed 's/^v//' | awk -F. '$1 < 1000' | sort -t. -k1,1n -k2,2n -k3,3n | tail -1)"
if [ -z "$LAST" ]; then echo "0.1.0"; exit 0; fi
IFS=. read -r MA MI PA <<< "$LAST"
case "$BUMP" in
  major) MA=$((MA+1)); MI=0; PA=0;;
  minor) MI=$((MI+1)); PA=0;;
  patch) PA=$((PA+1));;
  *) echo "patch, minor, major 중 하나를 적어 주세요." >&2; exit 1;;
esac
echo "$MA.$MI.$PA"
