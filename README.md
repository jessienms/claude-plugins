# claude-plugins

> **Codex 사용자라면?** → [codex/README.md](codex/README.md) 를 참고하세요.

[jessienms](https://github.com/jessienms)의 Claude Code 플러그인 마켓플레이스입니다.

## 설치

먼저 마켓플레이스를 추가하세요:

```
/plugin marketplace add jessienms/claude-plugins
```

개별 플러그인 설치 방법은 아래 각 플러그인 문서를 참고하세요.

## 플러그인

| 플러그인 | 설명 |
|----------|------|
| [unity-worktree](plugins/unity-worktree/README.md) | Unity 프로젝트를 위한 영속적이고 재사용 가능한 git worktree 풀 — 브랜치를 전환해도 `Library/`/`Temp/`/`obj/` 캐시를 따뜻하게 유지 |
| [statusline](plugins/statusline/README.md) | 세션 이름/작업 폴더/모델/git 헤더와 컨텍스트·rate limit 그라데이션 게이지를 표시하는 게이지형 status line — 크로스 플랫폼 (jq 또는 PowerShell 폴백) |
| [google-chat-send](plugins/google-chat-send/README.md) | 팀 Google Chat Space로 메시지·알림 전송 — 용도별 named webhook, 중복 전송 방지, webhook 비밀 보호 |
| [csharp-solid-principles](plugins/csharp-solid-principles/README.md) | C# 예제로 SOLID 원칙(SRP/OCP/LSP/ISP/DIP)을 점검하는 체크리스트 스킬 — 원칙별 위반 예시·리팩터링·감지 패턴 (한국어) |
| [todo](plugins/todo/README.md) | 프로젝트 로컬 할 일 목록(`.claude/todo/todo.md`) — 목록은 제목만, 완료 항목은 항목당 파일 하나로 백업해 컨텍스트를 아낌. `/todo-list` 로 읽기 전용 패널 제공 |
| [wezterm-imgview](plugins/wezterm-imgview/README.md) | Claude 가 여는 이미지(스크린샷 등)를 WezTerm 위쪽 분할 창 하나에 띄우고 이전/다음으로 넘겨 봄 — WezTerm 밖에서는 아무 영향 없음 |
