#!/usr/bin/env bash
# 시험 스크립트가 같이 쓰는 도구. 맥(bash 3.2, BSD 도구), 윈도우 Git Bash, 리눅스에서 똑같이 돌게 해요.
PY="$(command -v python3 2>/dev/null)"
# 윈도우의 python3 는 스토어로 보내는 가짜일 수 있어서 실제로 돌려 봐요.
if [ -z "$PY" ] || ! "$PY" -c 'pass' >/dev/null 2>&1; then PY="$(command -v python 2>/dev/null)"; fi
[ "${TEST_NO_PYTHON:-0}" = 1 ] && PY=""   # 파이썬 없는 PC 흉내
export PYTHONIOENCODING=utf-8 PYTHONUTF8=1
# 짧은 명령(~/.local/bin, PATH 줄)은 tools/test_command.sh 에서만 시험해요. 다른 시험은 셸 파일이 그대로인지 봐요.
export CLAUDE_TUTOR_NO_COMMAND=1
sha256() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$@"; else shasum -a 256 "$@"; fi; }
strip_ansi() { perl -pe 's/\e\[[0-9;]*m//g'; }
# JSON 은 perl(JSON::PP, 맥과 Git Bash 에 기본으로 있어요)로 다뤄요. 강사 PC에 파이썬이 없어도 돌아요.
# 입력은 stdin 으로 넘겨요. 윈도우의 네이티브 프로그램은 /c/... 경로를 못 읽어요.
json_file_ok() { perl -MJSON::PP -0777 -ne 'JSON::PP->new->utf8->decode($_)' < "$1"; }
json_str_ok() { printf '%s' "$1" | perl -MJSON::PP -0777 -ne 'JSON::PP->new->utf8->decode($_)'; }
# json_wrap 키 [바깥키]: stdin 글자를 {"키": 글자} 또는 {"바깥키": {"키": 글자}} 로 감싸요.
json_wrap() { perl -MJSON::PP -e 'my @k = @ARGV; @ARGV = (); local $/; my $s = <STDIN>; utf8::decode($s); my $v = { $k[0] => $s }; $v = { $k[1] => $v } if defined $k[1]; print JSON::PP->new->utf8->encode($v)' "$@"; }
# json_get 파일 키... : 키를 따라 들어가 값을 꺼내요. 숫자 키는 배열 번호예요.
json_get() { local f="$1"; shift; perl -MJSON::PP -0777 -e 'my @k = @ARGV; @ARGV = (); local $/; my $d = JSON::PP->new->utf8->decode(<STDIN>); for my $k (@k) { $d = ref $d eq "ARRAY" ? $d->[$k] : $d->{$k} } my $o = "$d"; utf8::encode($o); print $o' "$@" < "$f" | tr -d '\r'; }
tmo() { local s="$1"; shift; if command -v timeout >/dev/null 2>&1; then timeout "$s" "$@"; else perl -e 'alarm shift; exec @ARGV' "$s" "$@"; fi; }
# curl 에 줄 file:// 주소. 윈도우 curl 은 /tmp/... 같은 Git Bash 경로를 몰라서 C:/... 로 바꿔요.
fileurl() { if command -v cygpath >/dev/null 2>&1; then printf 'file:///%s' "$(cygpath -m "$1")"; else printf 'file://%s' "$1"; fi; }
