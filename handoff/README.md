# handoff

"작업 기록하고 세션 종료" 한마디로 **다음 작업자(사람·AI·다른 PC 의 나)가 바로 이어받을 수 있는 상태**를 만듭니다. 기록·회귀 점검·harness 정리·인수인계 문서를 하나의 트리거로 묶고, 다음 세션은 hook 이 진입점을 자동으로 주입합니다.

## 설치 · 갱신

### Claude Code

```bash
claude plugin marketplace add team-pneumora/pneumora-plugins
claude plugin install handoff@pneumora-plugins
```

설치된 플러그인은 `~/.claude/plugins/cache/` 사본으로 돕니다. 새 버전을 받으려면:

```
/plugin marketplace update pneumora-plugins
/reload-plugins
```

확인: `ls ~/.claude/plugins/cache/pneumora-plugins/handoff/` 에 `0.4.0` 이 보여야 합니다.

### Codex

`.codex-plugin/plugin.json` 과 `skills/*/SKILL.md` 를 포함합니다. 이 저장소를 Codex 플러그인 marketplace 로 불러오거나, 스킬만 쓰려면 `skills/handoff/` 와 `skills/log-regression/` 을 `$CODEX_HOME/skills/` 로 복사하세요. Codex 는 hook 을 실행하지 않으므로 세션 시작 시 `docs/handoff/HANDOFF.md` 를 직접 읽습니다.

## 구성

| 구성 요소 | 역할 |
|---|---|
| 스킬 `handoff` | 세션 마무리 1~6단계. 자연어("작업 기록하고 세션 종료") 또는 `/handoff:handoff` |
| 스킬 `log-regression` | 회귀 1건을 `docs/regressions/YYYY-MM-DD-<slug>.md` 에 기록. `/handoff:log-regression <증상>` |
| SessionStart hook | `docs/handoff/HANDOFF.md` 의 🎯 현재 목표 · 🔜 다음 단계 · 🧭 재개 지점을 새 세션 컨텍스트에 주입 |
| SessionEnd hook | HANDOFF.md 가 그 뒤의 코드 변경을 반영하지 않았으면 한 줄 경고 (차단 없음) |
| `skills/handoff/scripts/harness-lint.sh` | CLAUDE.md / AGENTS.md 토큰 예산·빈 섹션·계층 간 중복·Directory Map 동기 점검 |
| `evals/` | `claude plugin eval ./handoff` — 트리거·과발화 회귀 테스트 |

## 사용법

작업을 끝낼 때 한마디:

> "작업 기록하고 세션 종료", "마무리하자", "핸드오프", "인수인계해줘", "/handoff:handoff"

그러면 묻지 않고 끝까지 진행합니다:

1. **상태 수집** — `git status`/`log`/`diff`, 브랜치·미커밋 상태, 미완료 표식, 돌고 있는 백그라운드 작업
2. **회귀 가드** — 미추적 좀비 파일 검사, 이번 작업 회귀를 `docs/regressions/` 에 기록
3. **harness 점검·보완** — `harness-lint.sh` 로 토큰 예산·중복·Directory Map 점검, 끝난 루프 규칙 같은 묵은 블록 제거
4. **체계적 기록** — `docs/sessions/` 세션 로그, 필요 시 `docs/decisions/` ADR, `docs/STATUS.md` 는 최신 1블록만
5. **HANDOFF 문서** — `docs/handoff/HANDOFF.md` 덮어쓰기
6. **보고** — 결과 한 문장 + 생성·갱신 파일 + 가정

다음 세션을 열면 SessionStart hook 이 HANDOFF.md 의 세 섹션을 주입하므로 "이어서 진행해줘" 로 바로 착수할 수 있습니다.

회귀만 기록하고 싶을 때:

> "/handoff:log-regression 구글 로그인 고친 뒤 차트 화면에서 또 로그인이 풀림"

### 산출물 구조

```
docs/
├─ handoff/HANDOFF.md               진입점 — 항상 최신 1개
├─ sessions/YYYY-MM-DD-<slug>.md    세션별 작업 로그 (누적)
├─ decisions/ADR-NNN-<slug>.md      결정 기록 (있을 때만)
└─ regressions/YYYY-MM-DD-<slug>.md 회귀 이력 (발생 시만)
```

기존에 `docs/DECISIONS.md`·`docs/STATUS.md`·`docs/REGRESSIONS.md`·루트 `PROGRESS.md` 같은 관례가 있으면 **거기에 맞춰 기록**합니다 — 경쟁하는 두 번째 저장소를 만들지 않습니다.

## hook 동작 상세 (Claude Code 전용)

- **SessionStart** (`hooks/session-start.sh` → `session_start.py`): 프로젝트 경로는 `$CLAUDE_PROJECT_DIR` 로 앵커합니다. `docs/handoff/HANDOFF.md` 가 없으면 아무것도 하지 않습니다. `## 🎯` · `## 🔜` · `## 🧭` 섹션(또는 "현재 목표 / 다음 단계 / 재개 지점" 제목)만 최대 6,000자까지 `additionalContext` 로 넣습니다. startup·resume·clear·compact 모두에서 동작합니다.
- **SessionEnd** (`hooks/session-end.sh`): HANDOFF.md 보다 유예(기본 120초, `HANDOFF_NUDGE_GRACE`) 이상 새로운 코드 변경이 있으면 경고합니다 — ① `docs/` 밖을 건드린 마지막 커밋이 HANDOFF 보다 새롭고 그 커밋에 HANDOFF.md 가 없음 ② `docs/` 밖 미커밋 파일 중 HANDOFF 보다 새로 수정된 것이 있음. SessionEnd 는 차단할 수 없으므로 한 줄 알림뿐입니다. HANDOFF.md 가 없는 프로젝트에서는 침묵합니다.

## 자동 메모리와의 분담

Claude Code 의 자동 메모리(`~/.claude/projects/<proj>/memory/`)는 **이 PC 에만** 있습니다. 사용자 선호·환경 제약 같은 영구 사실은 거기에, **프로젝트 상태**(무엇을 했고 무엇이 남았나)는 레포 안 `docs/handoff/` 와 `docs/sessions/` 에 둡니다. 다른 PC·다른 사람·Codex 가 읽는 것은 레포 쪽뿐입니다.

## evals

```bash
claude plugin eval ./handoff --runs 1 --ablation none     # 트리거 케이스 (읽기 전용 도구만)
```

케이스: 종료 트리거가 `handoff` 를 부르는지, 회귀 요청이 `log-regression` 으로 가는지, "세션" 이 들어간 일반 질문에 과발화하지 않는지. Windows 네이티브에서는 Bash 권한을 줄 수 없어 트리거 검증까지만 돌고, 산출물까지 보려면 WSL2 / Linux 에서 `--allow-tools Write Edit "Bash(git *)"` 를 더합니다.

## Changelog

### v0.4.0 (2026-10-18 — 빌트인 정렬 · 마켓플레이스 통합)

- **흡수**: 은퇴한 `pneumora` 의 회귀 기록을 `log-regression` 스킬로, `claude-md-harness` 의 `harness-lint.sh` 를 `skills/handoff/scripts/` 로 이식. 회귀 저장소는 `docs/regressions/` 하나로 통일
- **SessionStart hook**: HANDOFF.md 세 섹션 자동 주입 — "handoff 읽고 이어서" 를 매번 치지 않아도 됨
- **SessionEnd hook**: HANDOFF.md 가 묵었으면 한 줄 경고
- **절차 변경**: `ceo-dev-loop` 센티널 정지(구 0단계) 제거. 3단계에 "끝난 루프 규칙 블록 제거", 4단계에 "STATUS.md 활성 블록 1개 유지" 추가
- **frontmatter**: `when_to_use` 로 한국어 트리거 분리, `allowed-tools` 로 git 읽기 명령 사전 승인
- **evals/** 신설

### v0.3.0 이전

v0.1.0 (2026-06-24 신설) → v0.2.x (ceo-dev-loop 센티널 정지, 기존 관례 존중 표) → v0.3.0 (분량 예산·위임 금지·보고 cadence). 상세는 저장소 `PROGRESS.md`.

## 라이선스

MIT
