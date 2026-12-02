#!/bin/bash
# [PreToolUse] .env 파일 수정 차단
# matcher: Edit|Write
# 입력: stdin JSON { "tool_name", "tool_input": { "file_path": "..." } }
# .env.example은 허용

command -v jq >/dev/null || { echo "jq가 필요합니다" >&2; exit 2; }

input=$(cat)
file=$(echo "$input" | jq -r '.tool_input.file_path // empty')

# 템플릿/예시 파일은 허용
if [ -n "$file" ] && echo "$file" | grep -qE '\.(example|sample|template)$'; then
  exit 0
fi

if [ -n "$file" ] && echo "$file" | grep -qE '(^|/)\.env(\..+)?$'; then
  echo '.env 파일을 수정할 수 없습니다.' >&2
  exit 2
fi
