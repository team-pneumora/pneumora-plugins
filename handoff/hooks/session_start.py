"""session_start.py — HANDOFF.md 에서 🎯·🔜·🧭 섹션을 뽑아 SessionStart additionalContext JSON 으로 출력.

사용: python -I session_start.py <HANDOFF.md 경로>
출력이 없으면(섹션 없음·읽기 실패) 아무것도 찍지 않고 0 으로 끝난다 — 호스트는 빈 출력을 무시한다.
"""
import datetime
import json
import os
import re
import sys

MAX_CHARS = 6000  # additionalContext 상한(10,000자) 아래로 — 재개에 필요한 세 섹션이면 충분하다
WANT = re.compile(r"^## .*(🎯|🔜|🧭|현재 목표|다음 단계|재개 지점)")


def main() -> int:
    # 한국어 Windows 콘솔(cp949)에서 UnicodeEncodeError 로 죽지 않도록
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    if len(sys.argv) < 2:
        return 0
    path = sys.argv[1]
    try:
        text = open(path, encoding="utf-8", errors="replace").read()
        mtime = os.path.getmtime(path)
    except OSError:
        return 0

    sections = re.split(r"(?m)^(?=## )", text)
    picked = [s.strip() for s in sections if WANT.match(s)]
    if not picked:
        return 0

    body = "\n\n".join(picked)
    if len(body) > MAX_CHARS:
        body = body[:MAX_CHARS].rstrip() + "\n…(이하 생략 — 전문은 파일 참조)"

    updated = datetime.datetime.fromtimestamp(mtime).strftime("%Y-%m-%d %H:%M")
    ctx = (
        f"[handoff] 이 프로젝트의 핸드오프 진입점 docs/handoff/HANDOFF.md (갱신 {updated}) 발췌다. "
        "사용자가 '이어서', 'handoff 읽고 진행', '남은 일 하자' 라고 하면 🔜 1번부터 착수한다. "
        "⚠️ 회귀 주의 섹션은 작업 전에 파일에서 직접 읽는다.\n\n" + body
    )
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": ctx}}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
