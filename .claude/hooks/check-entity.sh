#!/bin/bash
# [PostToolUse] Entity 컨벤션 검증
# matcher: Edit|Write
# 입력: stdin JSON { "tool_name", "tool_input": { "file_path": "..." } }

command -v jq >/dev/null || { echo "jq가 필요합니다" >&2; exit 2; }

input=$(cat)
file=$(echo "$input" | jq -r '.tool_input.file_path // empty')

# Java 파일이 아니면 통과
[[ "$file" == *.java ]] || exit 0

# @Entity 파일이 아니면 통과
grep -q '@Entity' "$file" 2>/dev/null || exit 0

# @Setter 사용 금지 (차단)
if grep -q '@Setter' "$file" 2>/dev/null; then
  echo "Entity에 @Setter 금지: $file" >&2
  echo '의미 있는 비즈니스 메서드로 상태를 변경하세요.' >&2
  exit 2
fi

# @NoArgsConstructor(access = AccessLevel.PROTECTED) 필수 (차단)
if ! grep -q 'NoArgsConstructor' "$file" 2>/dev/null; then
  echo "Entity에 @NoArgsConstructor(access = AccessLevel.PROTECTED) 누락: $file" >&2
  exit 2
fi

# BaseEntity 상속 확인 (알림만, 차단하지 않음)
if ! grep -q 'extends BaseEntity' "$file" 2>/dev/null; then
  echo "[알림] Entity가 BaseEntity를 상속하지 않습니다. createdAt/updatedAt 자동 관리가 필요하면 상속하세요: $file" >&2
  exit 0
fi