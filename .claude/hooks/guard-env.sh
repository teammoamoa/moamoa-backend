#!/bin/bash
# [PreToolUse] .env 파일 수정 차단
# matcher: Edit|Write

file="$CLAUDE_FILE_PATH"
if [ -n "$file" ] && echo "$file" | grep -qE '(\.env|\.env\..*)$'; then
  echo '🚫 [하네스 차단] .env 파일을 수정할 수 없습니다.'
  exit 1
fi