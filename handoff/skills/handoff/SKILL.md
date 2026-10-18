---
name: handoff
description: 세션을 끝내거나 작업을 넘길 때 다음 작업자(사람·AI·다른 PC 의 나)가 바로 착수할 수 있게 상태 수집 → 회귀 가드 → CLAUDE.md/AGENTS.md harness 점검 → docs/ 기록(sessions·decisions·regressions) → docs/handoff/HANDOFF.md 진입점 갱신까지 한 번에 진행한다. Session closeout and work handoff for Claude Code and Codex. "작업 기록하고 세션 종료", "세션 종료", "작업 종료", "마무리하자", "핸드오프", "인수인계", "넘겨줘", "wrap up", "hand off", "session closeout" 요청 시 사용.
when_to_use: 세션을 닫거나 작업을 다른 사람·에이전트·다음 세션으로 넘기는 맥락이면 항상 — "오늘은 여기까지", "내일 다시 하게 정리해줘", "정리하고 끝내자", "다음 작업자가 이어받게", "/handoff". 단순 커밋 요청, 진행 중인 질문, 코드 설명에는 쓰지 않는다. 회귀 기록만 원하면 log-regression 스킬을 쓴다.
argument-hint: "[다음 작업자에게 남길 메모 한 줄]"
allowed-tools: Read, Glob, Grep, Write, Edit, Bash(git status *), Bash(git log *), Bash(git diff *), Bash(git branch *), Bash(git rev-parse *), Bash(git show *), Bash(git stash list *)
---

# handoff

> "작업 기록하고 세션 종료" 한마디 → 다음 작업자가 `docs/handoff/HANDOFF.md` 하나로 바로 착수할 수 있는 상태를 만든다.

## 핵심 원칙

- **트리거 한 번 → 1~6단계 끝까지 자동 진행.** 단계마다 묻지 않는다. 모호하면 합리적 기본값으로 진행하고 마지막 보고에서 가정을 밝힌다.
- **진입점은 `docs/handoff/HANDOFF.md` 하나.** 이 플러그인의 SessionStart hook 이 다음 세션 시작 시 🎯 현재 목표 · 🔜 다음 단계 · 🧭 재개 지점 세 섹션을 자동 주입한다 → **그 세 섹션만 읽어도 착수 가능**하게 쓴다. ⚠️ 회귀 주의는 파일에서 직접 읽게 둔다.
- **회귀를 남기지 않는다.** 미추적 좀비 파일·깨진 빌드·되돌린 변경을 그대로 두고 넘기지 않는다.
- **harness 는 점검만 하지 말고 보완한다** — 단, 이번 세션 범위 + 다음 작업자를 막을 것까지.
- **기존 관례를 존중한다.** PROGRESS.md·CHANGELOG·ADR 폴더·STATUS.md 가 있으면 새 구조를 강요하지 않고 그 자리에 기록한다.
- **역할 분담.** 프로젝트 상태(무엇을 했고 무엇이 남았나)는 레포 안 HANDOFF·sessions 에 둔다. 사용자 선호·이 PC 의 환경 제약 같은 영구 사실은 호스트 자동 메모리의 영역이다(머신 로컬). HANDOFF 에 메모리 내용을 복제하지 않는다.

## 실행 밀도 (위임·분량·보고)

핸드오프 문서는 **다음 작업자가 실제로 읽는 분량**이어야 한다. 길면 안 읽고, 안 읽으면 진입점이 아니다.

| 산출물 | 분량 예산 | 기준 |
|---|---|---|
| `docs/handoff/HANDOFF.md` | ≤ 60줄 | 한 화면. 항목 하나 = 한 줄 |
| `docs/sessions/*.md` | ≤ 80줄 | 무엇을 왜 바꿨는지. 코드·로그 전문 붙여넣기 금지 |
| `docs/decisions/ADR-*.md` | ≤ 40줄 | 맥락/결정/대안/근거 각 3~5줄 |
| `docs/regressions/*.md` | ≤ 20줄 | 증상/영향/재발 방지 |
| `docs/STATUS.md` (있을 때) | 활성 블록 1개 | 이전 블록은 세션 로그로 이동 |

- **패딩 금지**: 도입 서사, 같은 내용을 다시 쓰는 요약, 총평, 빈 섹션 자리채움. 내용 없는 섹션은 헤딩째 뺀다.
- **중복 금지**: HANDOFF.md 는 세션 로그의 요약본이 아니라 **진입점**이다. 상세는 `docs/sessions/` 에 두고 경로로 가리킨다.
- **위임 금지**: 1~6단계는 현재 세션에서 직접 한다. 상태 수집·회귀 가드·harness 점검은 서로의 결과를 봐야 판단이 서므로 쪼개면 품질이 떨어진다. 예외는 넓은 다중 파일 조사 1건이고, `docs/` 쓰기는 항상 메인 세션이 한다.
- **보고는 얇게**: 시작에 한 문장, 중간에는 회귀·미추적 파일처럼 사용자가 알아야 할 것을 발견했을 때만, 마지막은 결과부터 (6단계).

## docs 구조 (관심사별 분리)

```
docs/
├─ handoff/HANDOFF.md               진입점 — 항상 최신 1개, 덮어쓴다
├─ sessions/YYYY-MM-DD-<slug>.md    세션별 작업 로그 — 누적
├─ decisions/ADR-NNN-<slug>.md      되돌리기 어려운 결정 — 있을 때만
└─ regressions/YYYY-MM-DD-<slug>.md 회귀 — 발생 시만 (log-regression 스킬과 같은 형식)
```

폴더가 없으면 만든다. **이미 있는 기록 체계를 존중하고, 경쟁하는 두 번째 저장소를 만들지 않는다:**

| 이미 있으면 | 새로 만들지 말고 |
|---|---|
| `docs/DECISIONS.md` | `## 이력` 에 추가. `docs/decisions/` 을 따로 만들지 않는다 |
| `docs/STATUS.md` | 활성 컨텍스트 블록을 **최신 1개로 교체**. 상세는 `docs/sessions/` |
| `docs/REGRESSIONS.md` | 여기에 항목 추가. `docs/regressions/` 을 따로 만들지 않는다 |
| 루트 `PROGRESS.md` | 세션 로그를 여기에 append |
| `CHANGELOG.md` · `docs/adr/` 등 기존 관례 | 그 자리에 맞춰 기록 |

한 프로젝트에 회귀 기록이 두 곳으로 갈리면 다음 작업자가 둘 다 뒤져야 한다 — 이게 "경쟁 저장소" 로 피하려는 상황이다. `docs/handoff/HANDOFF.md` 만은 항상 만든다 — 어떤 관례든 "여기부터 읽으세요" 파일 하나는 필요하다.

## 실행 절차

### 1. 상태 수집
- `git status`, `git log --oneline -10`, `git diff --stat`(staged 포함)으로 이번 작업 범위를 파악한다.
- **현재 브랜치**와 **미커밋/스테이징 상태**를 기록한다 — 다음 작업자가 제일 먼저 부딪히는 지점이다.
- 미완료 표식(TODO/FIXME, 실패 테스트, 빌드·타입 에러)을 스캔한다.
- 백그라운드 에이전트·`/loop`·`/goal` 이 돌고 있으면 결과를 기다리거나 중단하고, 어디까지 갔는지 기록한다.
- "무엇을 끝냈고 / 무엇이 열려 있는지" 를 분리해 정리한다.

### 2. 회귀 가드
- `git status --porcelain -uall` 로 미추적 배포 필수 파일(매니페스트·설정·스킬 파일 등)을 확인한다 — 있으면 핸드오프 전에 해결하거나 HANDOFF.md ⚠️ 에 명시한다.
- 이번 작업 중 회귀(되돌린 변경, 재발한 버그, 깨졌다 고친 것)가 있었으면 `docs/regressions/YYYY-MM-DD-<slug>.md` 에 **증상 / 영향 / 재발 방지** 로 기록한다 — 형식은 log-regression 스킬과 같다.

### 3. harness 점검·보완
- 이 SKILL.md 와 같은 디렉토리의 `scripts/harness-lint.sh` 를 실행한다 — Claude Code: `bash "${CLAUDE_PLUGIN_ROOT}/skills/handoff/scripts/harness-lint.sh" CLAUDE.md`, Codex: 같은 스크립트에 `AGENTS.md`. 토큰 예산·빈 섹션·계층 간 중복·Directory Map 동기를 본다.
- 이번 작업으로 새 디렉토리·규칙·CRITICAL 이 생겼으면 알맞은 계층(Root / Module / Leaf CLAUDE.md, 또는 `.claude/rules/*.md` 의 `paths:`)에 반영한다.
- **묵은 블록 정리**: 끝난 자율 루프의 규칙 블록(예: `## CEO-Dev 자동 루프 규칙` — 센티널 없음·GOAL 완료인데 남아 있는 것)처럼 더 이상 적용되지 않는 섹션은 제거한다. 상시 주입 파일의 죽은 규칙은 매 턴 비용이다.
- **발견한 문제는 보고만 하지 말고 보완한다.** 범위는 **이번 세션이 바꾼 것 + 다음 작업자를 막을 것**까지다. 핸드오프는 harness 리팩터링 세션이 아니다 — 전면 재구조화가 필요해 보이면 실행하지 말고 HANDOFF.md ⚠️ 에 제안 한 줄로 남긴다.

### 4. 체계적 기록
- `docs/sessions/YYYY-MM-DD-<slug>.md` 에 이번 세션 로그: 목표 / 한 일 / 변경 파일 / 검증 결과 / 내린 결정 / 다음 단계 / 열린 이슈.
- 아키텍처·기술 선택 등 **되돌리기 어려운 결정**이 있었으면 `docs/decisions/ADR-NNN-<slug>.md` 로 분리한다 (맥락 / 결정 / 대안 / 근거).
- `docs/STATUS.md` 를 쓰는 프로젝트면 활성 컨텍스트를 최신 1블록으로 교체하고, 밀려난 블록의 내용이 해당 날짜 세션 로그에 없으면 거기로 옮긴다.

### 5. HANDOFF 문서 생성

`docs/handoff/HANDOFF.md` 를 아래 템플릿으로 **항상 최신 상태로 덮어쓴다**. 🎯·🔜·🧭 세 섹션은 다음 세션 시작 시 hook 이 자동 주입하므로 **그 셋만으로 착수 가능**해야 한다.

```markdown
# HANDOFF — <프로젝트>
> 최종 갱신: <YYYY-MM-DD> · 다음 작업자는 이 파일부터 읽으세요.

## 🎯 현재 목표
<지금 향하는 목표 1~2줄>

## ✅ 방금 끝낸 작업
- <핵심 변경>  (커밋 <hash>)

## 🔜 다음 단계 (바로 착수)
1. <가장 먼저 할 일 — 파일·함수까지 구체적으로>

## ⚠️ 회귀 주의 / 함정
- <밟으면 안 되는 지뢰, 미해결 위험>

## 🧭 재개 지점
- 브랜치: `<branch>` · 작업 트리: <clean | 미커밋 N개 (파일 나열)>
- 시작 파일: <path>
- 실행·검증: `<command>`
- 환경 전제: <의존성, 필요한 env/시크릿의 이름(값 금지), 기동할 서비스 — 없으면 "특별히 없음">

## 🔗 관련 기록
- 세션 로그: docs/sessions/<file>
- 결정: docs/decisions/<file>
- 회귀: docs/regressions/<file>
```

### 6. 마무리 보고
- **첫 문장이 결과다** — "핸드오프 완료. 다음 첫 액션: {한 줄}". 수행한 절차를 다시 나열하지 않는다.
- 이어서 생성·갱신한 파일 목록과 내린 가정을 한눈에 요약한다.
- 커밋이 필요하면 제안한다. 사용자가 커밋·push 를 미리 위임했으면 진행하고, 아니면 자동 커밋하지 않는다.

## 주의사항

- **단계마다 멈추지 않는다.** 트리거 한 번으로 1→6 을 끝까지 진행한다.
- **HANDOFF.md 는 최신 1개만** (덮어쓰기). 이전 판본을 남기는 프로젝트는 `docs/handoff/HANDOFF-archive.md` 에 원문 그대로 쌓는다 — 요약 금지.
- **회귀·깨진 빌드 상태로 핸드오프하지 않는다.** 발견하면 먼저 알리고 HANDOFF.md ⚠️ 에 명시한다.
- 비밀키·토큰·자격증명을 docs 에 기록하지 않는다.
