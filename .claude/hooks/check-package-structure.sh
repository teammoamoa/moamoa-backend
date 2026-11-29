#!/bin/bash
# [PostToolUse] 도메인 패키지 구조 검증
# matcher: Edit|Write

file="$CLAUDE_FILE_PATH"
if [ -z "$file" ] || ! echo "$file" | grep -qE '\.java$'; then
  exit 0
fi

# src/main 하위의 도메인 파일만 검사
dir=$(echo "$file" | sed 's|.*/src/main/java/com/moahub/moamoa/||')
if echo "$dir" | grep -qE '^domain/' && ! echo "$dir" | grep -qE '^domain/[^/]+/(controller|service|repository|entity|dto|exception)/'; then
  echo "⚠️ [하네스 경고] 패키지 구조가 컨벤션과 다릅니다: $dir"
  echo '  → domain/{도메인명}/(controller|service|repository|entity|dto|exception)/ 구조를 따르세요.'
  exit 1
fi
