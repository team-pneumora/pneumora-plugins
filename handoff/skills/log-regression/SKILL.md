---
name: log-regression
description: 회귀·재발 사례를 docs/regressions/YYYY-MM-DD-<slug>.md 에 증상 / 영향 / 재발 방지 3항목으로 기록한다. 원인 조사나 코드 수정은 하지 않는다. Record a regression (symptom / impact / prevention) for Claude Code and Codex. "회귀 기록해줘", "이거 회귀야 적어둬", "또 깨졌어 기록해", "재발했어", "log regression", "record this regression", "/handoff:log-regression <증상>" 요청 시 사용. 세션 전체 마무리는 handoff 스킬이 담당한다.
argument-hint: "<회귀 증상 한 줄>"
allowed-tools: Read, Glob, Grep, Write, Edit, Bash(git rev-parse *), Bash(git log *)
---

# log-regression

> 한 번 겪은 회귀를 **기록만** 한다. 같은 실수를 두 번 하지 않기 위한 장치다.

## 입력

증상: $ARGUMENTS

비어 있으면 아래 한 줄만 안내하고 끝낸다:
`사용법: /handoff:log-regression <회귀 증상 한 줄>  예: 구글 로그인 고친 뒤 차트 화면에서 또 로그인이 풀림`

## 절차

### 1. 보완 정보 두 가지 — 영향 범위 · 재발 방지 조건

- 이번 대화에서 이미 드러났으면 **묻지 않는다** (방금 함께 고친 회귀라면 보통 둘 다 안다).
- 모르면 두 가지를 **한 번에** 묻는다. 3개 이상 묻지 않는다. "모름" 은 그 항목을 비운다.

### 2. 저장 위치 — 기존 관례를 따르고 경쟁 저장소를 만들지 않는다

| 프로젝트 상태 | 기록 위치 |
|---|---|
| `docs/regressions/` 있음 | 거기에 새 파일 |
| 없고 `docs/REGRESSIONS.md` 있음 | 그 파일 끝에 기존 항목과 같은 형식으로 append |
| 둘 다 없음 | `docs/regressions/` 만들고 새 파일 |

한 회귀를 두 곳에 쓰지 않는다. CLAUDE.md / AGENTS.md 에는 쓰지 않는다 — 상시 주입 파일은 누적 기록 자리가 아니다.

### 3. 파일 작성 — `docs/regressions/YYYY-MM-DD-<slug>.md`, 20줄 이내

slug 는 증상을 영어 kebab-case 3~6단어로. 날짜는 오늘.

```markdown
# <증상 — $ARGUMENTS 원문 그대로>

- 날짜: YYYY-MM-DD
- 영향: <파일·모듈·화면 — 모르면 줄 생략>
- 재발 방지: <어떤 상황에서 무엇을 확인해야 하는지 — 모르면 줄 생략>
- 상태: 미해결 | 해결 (<커밋 또는 한 줄 근거>)

<증상·원인에 대해 다음 작업자가 알아야 할 맥락 2~5줄. 로그·코드 전문 금지>
```

### 4. 중복

같은 증상의 기록이 이미 있으면 그 경로를 보여주고 한 문장으로 묻는다: 새 파일로 재발을 기록할지, 기존 파일에 `- 재발: YYYY-MM-DD` 한 줄을 붙일지.

### 5. 상시 규칙 승격 제안 (해당 시 한 줄)

재발 방지 조건이 "이 프로젝트의 모든 작업 전에 알아야 할 것" 이면 CLAUDE.md `## ⚠️ CRITICAL` 승격을 **한 줄로 제안만** 한다. 직접 수정하지 않는다.

### 6. 보고

```
✅ 기록: docs/regressions/YYYY-MM-DD-<slug>.md
- 영향: …
- 재발 방지: …
```

축하·메타 멘트 없음. 커밋하지 않는다.

## 금지

- `$ARGUMENTS` 원문 교정·요약·재구성
- 원인 조사, 코드 수정, 테스트 실행 — 수정은 사용자가 따로 지시한다
- 서브에이전트 호출 — 읽기 몇 번과 쓰기 한 번이면 끝나는 작업이다
- 자동 커밋
- 두 저장소 동시 기록, CLAUDE.md / AGENTS.md 직접 편집
