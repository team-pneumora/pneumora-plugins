#!/usr/bin/env bash
# session-start.sh — 세션 시작 시 HANDOFF.md 의 🎯 현재 목표 · 🔜 다음 단계 · 🧭 재개 지점을 컨텍스트로 주입 (SessionStart hook)
#
# stdin : SessionStart JSON ({"source":"startup|resume|clear|compact|fork","cwd":"...", ...})
# stdout: {"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"..."}}
#
# 편의 기능이지 안전장치가 아니다 — HANDOFF.md 나 Python 이 없으면 아무것도 내지 않고 exit 0.
# 프로젝트 경로는 $CLAUDE_PROJECT_DIR 로 앵커하고, 없을 때만 stdin 의 cwd 를 쓴다.
# 섹션 추출·JSON 인코딩은 session_start.py 에서 한다 (셸에서 JSON 을 손으로 조립하지 않는다).
set -u

INPUT="$(cat)"
PY="$(command -v python3 || command -v python || true)"
[ -n "$PY" ] || exit 0

ROOT="${CLAUDE_PROJECT_DIR:-}"
if [ -z "$ROOT" ]; then
  ROOT="$(printf '%s' "$INPUT" | "$PY" -I -c 'import json,sys; print(json.load(sys.stdin).get("cwd",""))' 2>/dev/null || true)"
fi
[ -n "$ROOT" ] || exit 0

FILE="$ROOT/docs/handoff/HANDOFF.md"
[ -f "$FILE" ] || exit 0

HERE="$(cd "$(dirname "$0")" && pwd)"
exec "$PY" -I "$HERE/session_start.py" "$FILE"
