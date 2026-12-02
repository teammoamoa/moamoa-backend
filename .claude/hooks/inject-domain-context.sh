#!/bin/bash
# [UserPromptSubmit] 모든 사용자 입력에 실행, 도메인 키워드 감지 시 관련 문서 경로 주입
# 이벤트: UserPromptSubmit (matcher 없음 - 모든 입력 대상)
#
# stdout으로 출력한 내용이 Claude 컨텍스트에 추가됨
# 타임아웃이 짧으니 외부 호출(gh) 없이 로컬 파일만 확인

set -uo pipefail

input=$(cat)

# jq가 없으면 통과
command -v jq >/dev/null || exit 0

# 사용자 입력 텍스트 추출
prompt=$(echo "$input" | jq -r '.prompt // empty')
[ -z "$prompt" ] && exit 0

cd "${CLAUDE_PROJECT_DIR:-.}"

matched_docs=""

# 키워드 매칭 함수: 프롬프트에 키워드가 하나라도 있으면 문서 추가
check_domain() {
  local spec="$1"
  local decisions="$2"
  shift 2
  local keywords=("$@")

  for kw in "${keywords[@]}"; do
    if echo "$prompt" | grep -qi "$kw" 2>/dev/null; then
      if [ -f "$spec" ]; then
        matched_docs="${matched_docs}  - ${spec}\n"
      fi
      if [ -n "$decisions" ]; then
        IFS=',' read -ra dnums <<< "$decisions"
        for dnum in "${dnums[@]}"; do
          dfile=$(ls docs/decisions/${dnum}-*.md 2>/dev/null | head -1)
          if [ -n "$dfile" ]; then
            matched_docs="${matched_docs}  - ${dfile}\n"
          fi
        done
      fi
      return 0
    fi
  done
  return 1
}

# 도메인별 매핑 (decision 번호는 수동 관리 -- 새 decision 추가 시 여기도 갱신)
check_domain "docs/spec/domain/auth.md" "0007" \
  "인증" "로그인" "OAuth" "JWT" "토큰" "회원" "auth" "login" "token"

check_domain "docs/spec/domain/trip.md" "0004" \
  "여행" "trip" "LEADER" "멤버" "참여"

check_domain "docs/spec/domain/expense.md" "" \
  "지출" "expense" "정산금" "분할" "splitType" "EQUAL" "CUSTOM"

check_domain "docs/spec/domain/group-account.md" "0003" \
  "모임통장" "통장" "잔액" "입금" "출금" "groupaccount" "contribution" "withdrawal"

check_domain "docs/spec/domain/settlement.md" "" \
  "정산" "settlement" "이체" "transfer" "송금"

check_domain "docs/spec/domain/memory.md" "" \
  "추억" "사진" "메모리" "memory" "photo" "S3"

check_domain "docs/spec/domain/notification.md" "" \
  "알림" "notification" "푸시" "FCM"

check_domain "docs/spec/domain/route.md" "0005,0006" \
  "경로" "루트" "route" "지도" "경유지" "AI추천"

check_domain "docs/spec/API_SPECIFICATION.md" "0002" \
  "API" "엔드포인트" "endpoint" "컨트롤러" "controller"

# 중복 제거 후 출력
if [ -n "$matched_docs" ]; then
  unique_docs=$(echo -e "$matched_docs" | sort -u | grep -v '^$')
  echo "[관련 문서] 작업 전 아래 문서를 확인하세요:"
  echo "$unique_docs"
fi

exit 0
