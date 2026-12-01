#!/usr/bin/env python3
"""교안 curriculum.json 을 보고 진도(progress.json)를 맞춘다. GitHub Actions(sync.yml)가 매일 불러요.

사용: python3 tools/sync_progress.py [--curriculum 경로나 URL] [--chapter 60]

- 교안에 새 챕터가 생기면(가장 큰 번호가 seen 보다 크면) chapter 와 seen 을 그 번호로 올려요.
- --chapter 를 주면 chapter 를 그 번호로 맞춰요. seen 은 교안의 가장 큰 번호로 두어서,
  다음 새 챕터가 올라오기 전까지는 자동으로 다시 올리지 않아요(미리 올라온 챕터를 빼 둘 때 써요).
- 바뀌면 progress.json 을 고치고 learned.md 를 다시 만들어요.
- GITHUB_OUTPUT 이 있으면 changed, chapter, auto_release 를 적어요.
"""
import argparse
import json
import os
import subprocess
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_learned import DEFAULT_URL, load  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
PROGRESS = ROOT / "progress.json"


def chapter_numbers(cur):
    nums = []
    for c in cur["chapters"]:
        head = c["dir"].split("-")[0]
        if head.isdigit():
            nums.append(int(head))
    return nums


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--curriculum", default=DEFAULT_URL)
    ap.add_argument("--chapter", type=int)
    a = ap.parse_args()

    prog = json.loads(PROGRESS.read_text(encoding="utf-8"))
    latest = max(chapter_numbers(load(a.curriculum)))
    old = (prog["chapter"], prog.get("seen", prog["chapter"]))

    if a.chapter:
        if a.chapter > latest:
            sys.exit(f"교안에는 {latest} 챕터까지 있어요. --chapter 에는 {latest} 이하를 적어 주세요.")
        prog["chapter"] = a.chapter
        prog["seen"] = max(latest, old[1])
    elif latest > old[1]:
        prog["chapter"] = latest
        prog["seen"] = latest

    changed = (prog["chapter"], prog["seen"]) != old
    if changed:
        prog["date"] = datetime.now(timezone(timedelta(hours=9))).date().isoformat()
        PROGRESS.write_text(json.dumps(prog, ensure_ascii=False) + "\n", encoding="utf-8")
        subprocess.run([sys.executable, str(ROOT / "tools/build_learned.py"), "--curriculum", a.curriculum], check=True)

    print(f"교안 최신 {latest}, 진도 {old[0]} -> {prog['chapter']}, 바뀜: {changed}")
    out = os.environ.get("GITHUB_OUTPUT")
    if out:
        with open(out, "a", encoding="utf-8") as f:
            f.write(f"changed={'true' if changed else 'false'}\n")
            f.write(f"chapter={prog['chapter']}\n")
            f.write(f"auto_release={'true' if prog.get('auto_release') else 'false'}\n")


if __name__ == "__main__":
    main()
