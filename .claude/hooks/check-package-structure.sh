#!/bin/bash
# [PostToolUse] 도메인 패키지 구조 검증
# matcher: Edit|Write
# 입력: stdin JSON { "tool_name", "tool_input": { "file_path": "..." } }

command -v jq >/dev/null || { echo "jq가 필요합니다" >&2; exit 2; }

input=$(cat)
file=$(echo "$input" | jq -r '.tool_input.file_path // empty')

# Java 파일이 아니면 통과
[[ "$file" == *.java ]] || exit 0

# src/main 하위의 도메인 파일만 검사
rel=$(echo "$file" | sed 's|.*/src/main/java/com/moahub/moamoa/||')
echo "$rel" | grep -qE '^domain/' || exit 0

if ! echo "$rel" | grep -qE '^domain/[^/]+/(controller|service|repository|entity|dto|exception)/'; then
  echo "패키지 구조가 컨벤션과 다릅니다: $rel" >&2
  echo 'domain/{도메인명}/(controller|service|repository|entity|dto|exception)/ 구조를 따르세요.' >&2
  exit 2
fi