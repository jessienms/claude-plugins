---
description: 이미지를 WezTerm 위쪽 뷰어 창에 띄웁니다
argument-hint: <이미지 경로> [...]
allowed-tools: Bash(pwsh:*)
---

다음 명령을 그대로 한 번 실행하고, 출력 한 줄(열림·갱신·건너뜀)만 사용자에게 알려 줍니다. 이미지를 Read 로 따로 열지 않습니다.

```
pwsh -NoProfile -File "${CLAUDE_PLUGIN_ROOT}/scripts/show.ps1" $ARGUMENTS
```

인자가 비어 있으면, 이 대화에서 가장 최근에 다룬 이미지 파일 경로를 인자로 넣어 실행합니다. 그런 경로가 없으면 실행하지 말고 경로를 물어봅니다.
