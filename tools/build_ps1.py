#!/usr/bin/env python3
"""tools/install.ps1.src 의 K"한글" 을 (T 'Base64') 로 바꿔 ASCII 전용 install.ps1 을 만들어요.
Windows PowerShell 5.1은 BOM 없는 파일을 ANSI(CP949)로 읽어서 한글이 깨지기 때문이에요.
사용: python3 tools/build_ps1.py          (--check 를 붙이면 install.ps1 이 최신인지 확인만 해요)"""
import base64, pathlib, re, sys
root = pathlib.Path(__file__).resolve().parent.parent
src = (root / "tools/install.ps1.src").read_text(encoding="utf-8")
out = re.sub(r'K"([^"]*)"', lambda m: "(T '%s')" % base64.b64encode(m.group(1).encode()).decode(), src)
out = out.replace("\n", "\r\n")
bad = [c for c in out if ord(c) > 127]
if bad: sys.exit("install.ps1 에 ASCII 밖 글자가 남았어요: " + "".join(sorted(set(bad))))
dst = root / "install.ps1"
if "--check" in sys.argv:
    sys.exit(0 if dst.exists() and dst.read_bytes() == out.encode() else "install.ps1 이 오래됐어요. python3 tools/build_ps1.py 를 실행해 주세요.")
dst.write_bytes(out.encode())
