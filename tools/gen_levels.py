#!/usr/bin/env python3
"""kit/levels/level-N.json 을 만든다. 단계 정책을 고칠 때는 이 파일만 고친다."""
import json
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "kit" / "levels"

GIT_DENY = [
    "Bash(git commit *)", "Bash(git * commit *)",
    "Bash(git push *)", "Bash(git * push *)",
    "PowerShell(git commit *)", "PowerShell(git * commit *)",
    "PowerShell(git push *)", "PowerShell(git * push *)",
]
# 키트 설정과 프로젝트의 .claude 폴더(hook을 끄는 disableAllHooks 등)는 어느 단계에서도 못 고쳐요.
CLAUDE_DENY = ["Edit(~/.claude/**)", "Edit(**/.claude/**)"]
ALLOW = ["Read", "Glob", "Grep", "Bash(ls *)", "Bash(pwd)", "Bash(cat *)",
         "Bash(git status *)", "Bash(git diff *)", "Bash(git log *)", "Bash(uv run *)",
         # 공부 기록 명령. bash_guard 가 정해진 모양만 통과시켜요.
         "Bash(bash ~/.claude/tutor/bin/claude-tutor memo *)",
         # 그림 설명 명령. 키트의 화면 틀에 내용만 넣어 .claude/tutor/viz 에 저장하고 브라우저로 띄워요.
         "Bash(bash ~/.claude/tutor/bin/claude-tutor viz *)",
         # 하위 폴더 연결 명령. 키트 설정을 복사만 해요.
         "Bash(bash ~/.claude/tutor/bin/claude-tutor link)",
         # 질문에 맞는 학습 명령을 Claude가 직접 부를 수 있어요(skill_route.sh 가 귀띔해요). /level 과 /commit-help 는 수강생만 불러요.
         "Skill(error)", "Skill(explain)", "Skill(hint)", "Skill(quiz)", "Skill(review)", "Skill(why)", "Skill(wrapup)"]

COMMON = {
    "$schema": "https://json.schemastore.org/claude-code-settings.json",
    # 수업 기본 모델. 폴더 설정이라 개인 설정보다 앞서요. 수강생이 /model 로 바꿔도 다음 실행은 다시 sonnet 이에요.
    "model": "sonnet",
    "outputStyle": "tutor",
    "statusLine": {"type": "command", "command": "bash ~/.claude/tutor/bin/statusline.sh", "refreshInterval": 30},
    "hooks": {
        "SessionStart": [{"hooks": [{"type": "command", "command": 'bash "$HOME/.claude/tutor/hooks/version_check.sh"', "timeout": 5}]}],
        "UserPromptSubmit": [{"hooks": [{"type": "command", "command": 'bash "$HOME/.claude/tutor/hooks/prompt_gate.sh"', "timeout": 10},
                                   {"type": "command", "command": 'bash "$HOME/.claude/tutor/hooks/skill_route.sh"', "timeout": 5}]}],
        "PreToolUse": [{"matcher": "Bash|PowerShell", "hooks": [{"type": "command", "command": 'bash "$HOME/.claude/tutor/hooks/bash_guard.sh"', "timeout": 10}]}],
    },
}


def make(level):
    # 하위 폴더(01_frontend 등)에서 켜도 수업 폴더의 배운 범위(learned.md)와 공부 기록을 물어보지 않고 읽어요.
    perms = {"defaultMode": "default", "disableBypassPermissionsMode": "disable", "additionalDirectories": ["~/.claude/tutor"]}
    if level == 1:
        perms.update(disableAutoMode="disable", allow=ALLOW, deny=["Edit(**)"] + GIT_DENY)
    elif level == 2:
        perms.update(disableAutoMode="disable", allow=ALLOW, ask=["Edit(**)"], deny=CLAUDE_DENY + GIT_DENY)
    else:
        perms.update(defaultMode="acceptEdits", allow=ALLOW, deny=CLAUDE_DENY + GIT_DENY)
    d = dict(COMMON)
    # 입력 칸에 회색으로 뜨는 다음 입력 추천은 답을 미리 보여 줄 수 있어서 Level1~2에서 꺼요.
    d["promptSuggestionEnabled"] = level == 3
    d["permissions"] = perms
    return d


OUT.mkdir(parents=True, exist_ok=True)
for n in (1, 2, 3):
    (OUT / f"level-{n}.json").write_text(json.dumps(make(n), ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print("level-1..3.json 만들었어요")
