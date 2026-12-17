#!/usr/bin/env bash
# PostToolUse(Read) 훅 진입점.
# WezTerm 안에서 돌고, wezterm·pwsh 가 있을 때만 동작한다. 그 밖에선 아무것도 하지 않고 조용히 끝낸다.
[ "${CLAUDE_IMGVIEW:-1}" = "0" ] && exit 0
[ -n "$WEZTERM_PANE" ] || exit 0
command -v wezterm >/dev/null 2>&1 || exit 0
command -v pwsh >/dev/null 2>&1 || exit 0

# 훅 입력(JSON)은 stdin 으로 그대로 넘긴다
pwsh -NoProfile -NonInteractive -File "$(dirname "$0")/hook.ps1" >/dev/null 2>&1
exit 0
