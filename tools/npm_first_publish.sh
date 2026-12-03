#!/usr/bin/env bash
# npm 에 claude-tutor 를 처음 한 번 손으로 올려요. 그다음부터는 release.yml 이 올려요(docs/MAINTAINING.md).
# 사용: 레포 폴더에서  bash tools/npm_first_publish.sh [버전]   (빼면 가장 최근 릴리스 태그)
set -eu
cd "$(dirname "$0")/.."
command -v npm >/dev/null 2>&1 || { echo "npm 이 없어요. Node.js 를 먼저 설치해 주세요."; exit 1; }
git fetch -q --tags origin
VER="${1:-$(git tag -l 'v*' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sed 's/^v//' | sort -t. -k1,1n -k2,2n -k3,3n | tail -1)}"
[ -n "$VER" ] || { echo "릴리스 태그를 찾지 못했어요."; exit 1; }
if npm view "claude-tutor@$VER" version >/dev/null 2>&1; then echo "claude-tutor@$VER 는 이미 npm 에 있어요."; exit 0; fi
npm whoami >/dev/null 2>&1 || npm login
# 태그 그대로의 파일을 임시 폴더에 꺼내 올려요. 지금 레포 폴더는 바꾸지 않아요.
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
git archive "v$VER" | tar x -C "$W"
[ -f "$W/cli/claude-tutor.js" ] && [ -f "$W/package.json" ] || { echo "v$VER 에는 npm 명령이 없어요. npm 명령이 들어간 뒤의 릴리스 버전을 적어 주세요."; exit 1; }
( cd "$W" && bash tools/release.sh "$VER" >/dev/null )
echo "올릴 파일:"; ( cd "$W" && npm pack --dry-run 2>&1 | sed -n '/Tarball Contents/,/Tarball Details/p' )
printf 'claude-tutor@%s 를 npm 에 올릴까요? [y/N] ' "$VER"; read -r a
case "$a" in y|Y) ( cd "$W" && npm publish --access public );; *) echo "취소했어요."; exit 0;; esac
echo "올렸어요: https://www.npmjs.com/package/claude-tutor"
echo "이제 npmjs.com 에서 Trusted Publisher 두 개(release.yml, sync.yml)를 등록해 주세요."
