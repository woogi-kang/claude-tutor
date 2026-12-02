#!/usr/bin/env python3
"""교안 챕터 README 의 "문제 해결" 표에서 errors.md(오류와 챕터 찾기표)를 만든다.

/error 가 `claude-tutor memo show errors 단어`로 이 파일을 찾아 "같은 오류를 다룬 챕터"를 알려 줘요.
고치는 방법은 넣지 않고 증상과 챕터만 적어요. 수강생이 답을 그대로 받지 않게 하려는 거예요.

사용: python3 tools/build_errors.py [--root 교안 폴더] [--upto 61]
--root 를 안 주면 GitHub 의 교안 main 에서 받아요. 진도(--upto)를 안 주면 progress.json 의 chapter 를 써요.
"""
import argparse
import json
import re
import urllib.request
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAW = "https://raw.githubusercontent.com/woogi-kang/fullstack-ax-ai-engineer/main"


def read(root, rel):
    if root:
        p = Path(root) / rel
        return p.read_text(encoding="utf-8") if p.exists() else ""
    try:
        with urllib.request.urlopen(f"{RAW}/{urllib.request.quote(rel)}", timeout=30) as r:
            return r.read().decode("utf-8")
    except Exception:
        return ""


def rows(readme):
    """'## 문제 해결' 절의 표에서 첫 칸(증상, 메시지)을 꺼내요."""
    out, inside = [], False
    for line in readme.splitlines():
        if line.startswith("## "):
            inside = line.strip().startswith("## 문제 해결")
            continue
        if not inside or not line.startswith("|"):
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        first = cells[0] if cells else ""
        if not first or set(first) <= set("-: ") or first in ("증상", "메시지", "오류", "상황", "문제"):
            continue
        out.append(re.sub(r"\s+", " ", first))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root")
    ap.add_argument("--upto", type=int)
    ap.add_argument("--out", default=str(ROOT / "errors.md"))
    a = ap.parse_args()

    upto = a.upto or json.loads((ROOT / "progress.json").read_text(encoding="utf-8"))["chapter"]
    cur = json.loads(read(a.root, "curriculum.json") or "{}")
    chapters = [c for c in cur.get("chapters", []) if c["dir"].split("-")[0].isdigit() and int(c["dir"].split("-")[0]) <= upto]
    if not chapters:
        raise SystemExit("curriculum.json 을 읽지 못했어요.")

    lines = [f"# 오류와 챕터 (챕터 01~{upto:02d}, {date.today().isoformat()} 기준)", "",
             "한 줄에 하나: 챕터 번호, 챕터 이름, 오류 문구나 증상. 고치는 방법은 그 챕터 README 의 문제 해결 절에 있어요.", ""]
    n = 0
    for c in chapters:
        num = c["dir"].split("-")[0]
        for r in rows(read(a.root, f"{c['dir']}/README.md")):
            lines.append(f"- 챕터 {num} {c['title']}: {r}")
            n += 1
    Path(a.out).write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"{a.out}: {len(chapters)}개 챕터, 오류 {n}개")


if __name__ == "__main__":
    main()
