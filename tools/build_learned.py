#!/usr/bin/env python3
"""교안 curriculum.json 에서 learned.md(배운 범위)를 만든다.

사용: python3 tools/build_learned.py [--curriculum 경로나 URL] [--upto 61]
진도(--upto)를 안 주면 progress.json 의 chapter 를 써요.
"""
import argparse
import json
import re
import urllib.request
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_URL = "https://raw.githubusercontent.com/woogi-kang/fullstack-ax-ai-engineer/main/curriculum.json"


def load(src):
    if re.match(r"https?://", src):
        with urllib.request.urlopen(src, timeout=30) as r:
            return json.load(r)
    return json.loads(Path(src).read_text(encoding="utf-8"))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--curriculum", default=DEFAULT_URL)
    ap.add_argument("--upto", type=int)
    ap.add_argument("--out", default=str(ROOT / "learned.md"))
    a = ap.parse_args()

    upto = a.upto or json.loads((ROOT / "progress.json").read_text(encoding="utf-8"))["chapter"]
    chapters = [c for c in load(a.curriculum)["chapters"] if c["dir"].split("-")[0].isdigit() and int(c["dir"].split("-")[0]) <= upto]
    not_yet = json.loads((ROOT / "not_yet.json").read_text(encoding="utf-8"))

    # 이 목록은 설치할 때 CLAUDE.md 맨 아래에 그대로 붙어요. 명령을 백틱으로 감싸야 @import 같은 글자를 파일 불러오기로 읽지 않아요.
    lines = [f"# 배운 범위 (챕터 01~{upto:02d}, {date.today().isoformat()} 기준)", "", "챕터 번호를 말할 때는 줄 맨 앞 '챕터 N'의 숫자를 그대로 써요.", "", "## 배운 것"]
    for c in chapters:
        num = c["dir"].split("-")[0]
        cmds = re.sub(r"\s+", " ", c.get("commands", "")).replace("`", "").strip()
        lines.append(f"- 챕터 {num} {c['title']} ({c['track']}): `{cmds}`" if cmds else f"- 챕터 {num} {c['title']} ({c['track']})")
    taught_path = ROOT / "taught.json"
    taught = json.loads(taught_path.read_text(encoding="utf-8")) if taught_path.exists() else []
    if taught:
        lines += ["", "## 수업에서 배운 것 (교안 챕터는 아직 없음)"]
        lines += [f"- {t['name']} ({t['date']} 수업)" for t in taught]
    lines += ["", "## 아직 안 배운 것 (배우는 챕터)"]
    for n in not_yet:
        ch = n.get("chapter")
        if ch is not None and ch <= upto:
            continue
        lines.append(f"- {n['name']} ({'챕터 ' + str(ch) if ch is not None else '미정'})")
    lines += ["", "이 목록에 없는 문법과 도구는 아직 안 배운 것으로 봐요."]
    Path(a.out).write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"{a.out}: {len(chapters)}개 챕터, {len(lines)}줄")


if __name__ == "__main__":
    main()
