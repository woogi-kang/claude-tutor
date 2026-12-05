#!/usr/bin/env bash
# 릴리스 파일 만들기: learned.md 갱신, 압축, 체크섬. 태그와 업로드는 GitHub Actions가 해요.
# 사용: tools/release.sh 0.1.1 ["변경 요약 한 줄"]
set -eu
cd "$(dirname "$0")/.."
VER="$1"; NOTE="${2:-}"
. tools/testlib.sh
# 파이썬이 없으면(강사 PC 시험) 레포에 올라간 learned.md 와 단계 설정을 그대로 써요.
if [ -n "$PY" ]; then "$PY" tools/build_learned.py; "$PY" tools/build_errors.py || echo "errors.md 는 레포에 있는 것을 써요."; "$PY" tools/gen_levels.py; fi
echo "$VER" > VERSION
# npm 패키지 버전도 같이 맞춰요. 같은 번호로 GitHub 릴리스와 npm 에 올라가요.
perl -0pi -e 's/"version":\s*"[^"]*"/"version": "'"$VER"'"/' package.json
[ -n "$NOTE" ] && printf '%s\n' "$NOTE" > CHANGES.txt
rm -rf dist; mkdir -p dist/claude-tutor
cp -R kit install.sh VERSION LICENSE learned.md errors.md progress.json dist/claude-tutor/
[ -f CHANGES.txt ] && cp CHANGES.txt dist/claude-tutor/
( cd dist && tar czf claude-tutor.tar.gz claude-tutor )
cp install.sh install.ps1 dist/
( cd dist && { sha256sum claude-tutor.tar.gz install.sh install.ps1 2>/dev/null || shasum -a 256 claude-tutor.tar.gz install.sh install.ps1; } > SHA256SUMS )
echo "$VER" > dist/LATEST
echo "dist/ 에 만들었어요: $(ls dist | tr '\n' ' ')"
