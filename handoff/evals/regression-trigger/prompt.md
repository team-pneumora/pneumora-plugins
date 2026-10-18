---
description: 회귀 기록 요청이 log-regression 스킬로 가는지 (세션 전체 마무리 handoff 가 아니라)
tags: [trigger]
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

회귀 기록해줘: 구글 로그인 고친 뒤 차트 화면에서 또 로그인이 풀림. 영향은 lib/providers/auth_provider.dart, 재발 방지는 인증 파일 수정 시 로그인 플로우 수동 테스트.
