#!/bin/bash
# [PreCommit] 코드 변경 시 문서 동반 여부 알림

# Java 소스 변경이 있는지 확인
if git diff --cached --name-only | grep -qE '^src/main/.*\.java$'; then
  # 문서(md, sql) 변경이 함께 있는지 확인
  if ! git diff --cached --name-only | grep -qE '\.(md|sql)$'; then
    echo '💡 [하네스 알림] 코드 변경이 감지되었지만 관련 문서가 함께 커밋되지 않습니다.'
    echo '  → 결정 기록(docs/decisions/) 또는 마이그레이션(db/migration/) 업데이트가 필요한지 확인하세요.'
    # 알림이므로 exit 0 (차단하지 않음)
  fi
fi