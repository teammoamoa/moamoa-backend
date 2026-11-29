#!/bin/bash
# [PostToolUse] Entity 컨벤션 검증
# matcher: Edit|Write

file="$CLAUDE_FILE_PATH"
if [ -z "$file" ] || ! echo "$file" | grep -qE '\.java$'; then
  exit 0
fi

# @Entity 파일이 아니면 통과
if ! grep -q '@Entity' "$file" 2>/dev/null; then
  exit 0
fi

# @Setter 사용 금지
if grep -q '@Setter' "$file" 2>/dev/null; then
  echo '⚠️ [하네스 경고] Entity에 @Setter가 감지되었습니다.'
  echo '  → 의미 있는 비즈니스 메서드로 상태를 변경하세요.'
  exit 1
fi

# @NoArgsConstructor 필수
if ! grep -q 'NoArgsConstructor' "$file" 2>/dev/null; then
  echo '⚠️ [하네스 경고] Entity에 @NoArgsConstructor(access = AccessLevel.PROTECTED)가 누락되었습니다.'
  exit 1
fi

# BaseEntity 상속 확인
if ! grep -q 'extends BaseEntity' "$file" 2>/dev/null; then
  echo '💡 [하네스 알림] Entity가 BaseEntity를 상속하지 않습니다. createdAt/updatedAt 자동 관리가 필요하면 상속하세요.'
fi
