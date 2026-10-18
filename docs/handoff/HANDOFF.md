# HANDOFF — pneumora-plugins

> 최종 갱신: 2026-10-18 · 다음 작업자는 이 파일부터 읽으세요.

## 🎯 현재 목표

마켓플레이스를 handoff 하나로 통합(v0.4.0). push 와 이 PC 의 캐시 갱신(0.4.0 설치)까지 끝났고, **실사용 프로젝트에서 종료 1회 확인만 남았다.**

## ✅ 방금 끝낸 작업

- 사용량·빌트인 검토 후 ceo-dev-loop · pneumora · claude-md-harness 은퇴 (태그 `archive/pre-consolidation-2026-10-18`)
- handoff 0.4.0: log-regression 스킬, harness-lint 이식, SessionStart/SessionEnd hook, evals 3/3 — 상세 `PROGRESS.md` 2026-10-18
- 루트 CLAUDE.md/AGENTS.md 규칙·맵 갱신, marketplace `renames` + `forceRemoveDeletedPlugins`, `claude plugin validate .` 통과

## 🔜 다음 단계 (바로 착수)

1. **실사용 1회** — quanter 에서 새 세션을 열어 SessionStart 주입(🎯🔜🧭)이 보이는지, "작업 기록하고 세션 종료" 때 3단계가 `## CEO-Dev 자동 루프 규칙` 43줄을 걷어내고 STATUS.md 를 1블록으로 줄이는지
2. **다른 PC** — `/plugin marketplace update pneumora-plugins` → `/reload-plugins` → `ls ~/.claude/plugins/cache/pneumora-plugins/handoff/` 에 `0.4.0` 확인 (은퇴 3종은 `forceRemoveDeletedPlugins` 로 자동 제거)
3. 거슬리면 SessionEnd 경고 조정 — `HANDOFF_NUDGE_GRACE` 상향 또는 `handoff/hooks/hooks.json` 에서 SessionEnd 제거

## ⚠️ 회귀 주의 / 함정

- **설치된 플러그인은 캐시에서 돈다** — 이 PC 는 0.4.0 으로 갱신됐지만 **재시작한 세션부터** hook 이 붙는다. 갱신 안 한 PC 는 0.3.0(hook 없음)
- **루트 하네스 예산 여유 0** — CLAUDE.md 2396/2400B. 규칙을 더하려면 한 줄을 빼라 (`bash handoff/skills/handoff/scripts/harness-lint.sh CLAUDE.md`)
- **eval `prompt.md` 의 description 이 따옴표로 시작하면 YAML 파싱 실패** — 그 케이스 전체가 로드되지 않는다 (오늘 실측)
- **Windows 네이티브 eval 은 Bash/Write 권한 불가** — 트리거 케이스만 돈다. 산출물 검증은 WSL2/Linux 에서 `--allow-tools Write Edit "Bash(git *)"`
- 기존 함정 유지: `new-plugin.sh` 사용자 입력은 Python argv 로만 · `.sh` `.py` 는 LF 고정 · Python 출력은 UTF-8 재설정(cp949)
- `renames` · `forceRemoveDeletedPlugins` 는 2.1.302 validator 통과 — 구버전 Claude Code 는 무시하므로 그 경우 `claude plugin uninstall` 수동 안내

## 🧭 재개 지점

- 브랜치: `main` · 작업 트리: clean · `origin/main` 동기 · push 는 Mombin 계정으로 가능(2026-10-18 collaborator 등록)
- 시작 파일: 이 파일 → `PROGRESS.md` `## 활성 컨텍스트`
- 실행·검증:
  ```bash
  claude plugin validate . && bash scripts/validate-plugins.sh
  bash handoff/skills/handoff/scripts/harness-lint.sh CLAUDE.md
  claude plugin eval ./handoff --runs 1 --ablation none --trust-plugin
  ```
- 환경 전제: Python 3 · Git Bash · Claude Code ≥ 2.1.269 (eval) · 빌드·테스트 프레임워크 없음

## 🔗 관련 기록

- 세션 로그: `PROGRESS.md` 2026-10-18 항목 (이 레포는 `docs/sessions/` 대신 루트 PROGRESS.md 관례)
- 회귀: `docs/REGRESSIONS.md` (아카이브 9건 · 이번 세션 신규 없음)
- 결정 근거: `README.md` "Retired plugins" · `handoff/README.md` Changelog v0.4.0
