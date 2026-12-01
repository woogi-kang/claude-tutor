# 키트 관리

강사와 관리자용 메모예요.

## 레포 구조

| 경로 | 내용 |
| --- | --- |
| `kit/CLAUDE.md` | 전역 튜터 규칙. 첫 줄 `<!-- claude-tutor -->`로 키트 파일인지 알아봐요 |
| `kit/hooks/` | `prompt_gate.sh`(요청 거르기), `bash_guard.sh`(명령 우회 막기), `version_check.sh`(시작 줄) |
| `kit/levels/` | `level-1.json`~`level-3.json`. `tools/gen_levels.py`가 만들어요 |
| `kit/skills/` | 학습 명령 5가지 |
| `kit/bin/` | `claude-tutor` 명령, 상태줄 |
| `learned.md` | 배운 범위. `tools/build_learned.py`가 만들어요 |
| `progress.json`, `not_yet.json` | 진도 챕터, 아직 안 배운 것 목록 |
| `tools/test_kit.sh` | 가짜 HOME에 설치해서 시험해요 |

## 자주 하는 일

| 할 일 | 방법 |
| --- | --- |
| 단계 정책 바꾸기 | `tools/gen_levels.py`를 고치고 `python3 tools/gen_levels.py` |
| 올리기 코드 바꾸기 | `bash tools/set_gate.sh 2 코드`. 레포에는 해시만 남아요. 코드는 레포 밖에 적어 둬요(`GATE_CODES.txt`는 `.gitignore`에 있어요) |
| 진도 올리기 | `progress.json`의 `chapter`를 고치고 `python3 tools/build_learned.py` |
| 막는 단어 다듬기 | `kit/hooks/prompt_gate.sh`의 `PAT`, `EN`을 고치고 `tools/test_kit.sh`에 문장을 더해요 |
| 시험 | `bash tools/test_kit.sh` (`--live`를 붙이면 `claude -p`로 실제 차단까지) |

## 릴리스

1. 처음 한 번 Settings > Pages > Build and deployment의 Source를 GitHub Actions로 골라요. 시작 줄의 새 버전 안내가 Pages의 `LATEST`를 읽어요.
2. main에서 `v2026.12.1` 같은 태그를 올려요.
3. GitHub Actions가 `tools/release.sh`로 압축 파일, 체크섬, 설치 스크립트를 만들어 릴리스에 붙이고 `LATEST`를 갱신해요.

## 막는 장치와 한계

| 겹 | 장치 | 성격 |
| --- | --- | --- |
| 강제 | `settings.json` deny: 파일 고치기(Level1), `~/.claude`와 `.claude` 폴더, 커밋, 푸시 | Claude Code가 지켜요 |
| 마찰 | hook 두 개 | 글자 검사라 피해 갈 수 있어요 |
| 태도 | `CLAUDE.md`, 출력 스타일, 학습 명령 | 모델이 따르는 규칙이에요 |

수강생이 설정을 직접 지우거나 웹 채팅을 쓰는 건 못 막아요. `claude-tutor check`가 settings 변경을 알려 주고, 평가(코드 설명 3줄, AI 없는 미니 실습, 커밋 기록)로 보완해요.
