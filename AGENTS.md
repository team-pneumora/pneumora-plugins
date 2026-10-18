# pneumora-plugins

> Codex 세션용 듀얼 플러그인 마켓플레이스 (Claude 는 `CLAUDE.md`) — Bash + Python 3 / JSON / Markdown+YAML

## ⚠️ CRITICAL

1. **사용자 입력을 셸 heredoc 에 박지 말 것** — JSON/YAML 깨짐. Python argv + `json.dumps` 경유
2. **버전은 `.claude-plugin` ↔ `.codex-plugin` ↔ 두 marketplace.json 동시 bump** — 한쪽만 올리면 Codex stale 서빙
3. **미추적 `plugin.json` / `SKILL.md` / `.codex-plugin/` 있으면 push 금지** — Codex 좀비 상태
4. **새 플러그인은 `scripts/new-plugin.sh` 경유 필수** — 수동 편집은 marketplace 한쪽만 갱신되는 회귀
5. **hook 은 프로젝트 파일을 `$CLAUDE_PROJECT_DIR` 로 앵커** — 상대 경로 + "없으면 통과" 는 안전장치를 조용히 끄는 패턴 (Codex 도 hook 을 작성)

> **Codex 엔 PreToolUse hook 이 없다** — 2·3 자동 차단 없음. push 전 `bash scripts/validate-plugins.sh` 직접 실행이 유일한 방어선. 안전밸브 교훈 → `docs/REGRESSIONS.md`

## Compact Recovery

컨텍스트 요약 정황이 보이면 `PROGRESS.md` `## 활성 컨텍스트` 재독 후 재개 (다시 묻지 않는다).

## Global Rules

- 모든 플러그인은 듀얼 매니페스트 필수
- 플러그인 이름 `claude-`·`anthropic-` 접두 금지 (예약어)
- SKILL.md `description` 은 한·영 트리거 병기, `when_to_use` 와 합산 1,536자 이내
- 회귀 발견 시 즉시 `handoff` 의 `log-regression` 스킬로 기록 후 진행
- 호스트 빌트인(hook·루프·서브에이전트·메모리)이 있으면 플러그인으로 만들지 않는다
- **프롬프트 작성 4원칙** — 모델의 과잉 자기검증·위임·장문 방지: ① 자기 재검증 지시 금지 ② 위임 조건·상한 명시 ③ 산출물 분량 예산 명시 ④ 보고 cadence 명시
- 진행 → `PROGRESS.md`, 규칙·구조 → 이 파일 (Claude 는 `CLAUDE.md` — 함께 갱신)

## Directory Map

| Path | Description |
|------|-------------|
| `scripts/` | `new-plugin.sh` 스캐폴딩 · `validate-plugins.sh` 검증 |
| `.claude-plugin/` · `.agents/plugins/` | 두 레지스트리 — 동시 갱신 |
| `handoff/` | 유일한 플러그인 — 스킬 2개 · harness-lint · evals (hook 은 Claude 전용) |

## 참고

이어받기 → `docs/handoff/HANDOFF.md` / 회귀 → `docs/REGRESSIONS.md` / 설치 → `README.md`
