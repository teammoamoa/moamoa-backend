#!/bin/bash
# [Stop] 턴 종료 시 문서 미수정 검사
# matcher: Stop
#
# src/main Java 파일이 변경됐는데 관련 docs/spec/domain/ 문서를
# 건드리지 않았으면 exit 2로 종료를 막고 안내
#
# 입력: stdin JSON { "stop_hook_active": bool, ... }
# exit 2 + stderr -> Claude에게 "아직 끝낼 수 없는 이유"로 전달
#
# 무한 반복 방지: stop_hook_active가 true면 통과

set -euo pipefail

input=$(cat)

# 무한 반복 방지: 이미 한 번 막힌 뒤 재시도면 통과
if command -v jq >/dev/null 2>&1; then
  stop_active=$(echo "$input" | jq -r '.stop_hook_active // false')
  if [ "$stop_active" = "true" ]; then
    exit 0
  fi
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

# 작업 트리에서 변경된 파일 (untracked 포함, 개별 파일 단위)
ALL_CHANGED=$(git status --porcelain -uall 2>/dev/null | awk '{print $NF}')

# Java 소스 변경이 없으면 통과
echo "$ALL_CHANGED" | grep -qE '^src/main/.*\.java$' || exit 0

# 도메인 디렉토리명 -> 문서 파일명 매핑
domain_to_doc() {
  case "$1" in
    groupaccount) echo "group-account" ;;
    *) echo "$1" ;;
  esac
}

# 변경된 도메인 추출
changed_domains=$(echo "$ALL_CHANGED" | sed -n 's|^src/main/.*/domain/\([^/]*\)/.*\.java$|\1|p' | sort -u)

missing_docs=""
for domain in $changed_domains; do
  doc_name=$(domain_to_doc "$domain")
  doc_path="docs/spec/domain/${doc_name}.md"
  if [ -f "$doc_path" ]; then
    # 문서가 이미 변경 목록에 있으면 건너뛰기
    echo "$ALL_CHANGED" | grep -qxF "$doc_path" && continue
    missing_docs="${missing_docs}  - ${doc_path}\n"
  fi
done

# 도메인 외 소스(global, config 등)도 변경됐으면 API 명세 확인
if echo "$ALL_CHANGED" | grep -qE '^src/main/.*/controller/.*\.java$'; then
  if [ -f "docs/spec/API_SPECIFICATION.md" ]; then
    # API 명세가 이미 변경 목록에 있으면 건너뛰기
    if ! echo "$ALL_CHANGED" | grep -qxF "docs/spec/API_SPECIFICATION.md"; then
      missing_docs="${missing_docs}  - docs/spec/API_SPECIFICATION.md (API 변경 감지)\n"
    fi
  fi
fi

if [ -n "$missing_docs" ]; then
  echo "Java 소스가 변경됐지만 관련 문서가 업데이트되지 않았습니다." >&2
  echo "아래 문서를 확인하고 필요하면 업데이트하세요:" >&2
  echo -e "$missing_docs" >&2
  echo "문서 변경이 불필요하면 사용자에게 확인하세요." >&2
  exit 2
fi

exit 0
