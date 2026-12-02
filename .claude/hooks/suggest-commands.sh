#!/bin/bash
# [PostToolUse] 작업 맥락에 따라 슬래시 커맨드 실행을 제안
# matcher: Bash
# 입력: stdin JSON { "tool_name", "tool_input": { "command": "..." } }
#
# 전략: 특정 명령 직후에 즉각적인 다음 단계를 제안

command -v jq >/dev/null || { echo "jq가 필요합니다" >&2; exit 2; }

input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // empty')
[ -z "$cmd" ] && exit 0

cd "${CLAUDE_PROJECT_DIR:-.}"

# --- 특정 명령 직후 즉각 제안 ---

# gh issue create 후 -> /branch 제안
if echo "$cmd" | grep -qE 'gh issue create'; then
  echo "이슈가 생성되었습니다. /branch {이슈번호} 로 작업 브랜치를 만드세요." >&2
  exit 2
fi

# git checkout -b 후 -> /scaffold 제안
if echo "$cmd" | grep -qE 'git checkout -b'; then
  echo "새 브랜치에서 작업을 시작합니다. /scaffold 로 코드 스캐폴딩을 진행하세요." >&2
  exit 2
fi

# gh pr create 후 -> /journal 제안
if echo "$cmd" | grep -qE 'gh pr create'; then
  echo "PR이 생성되었습니다. /journal 로 세션 기록을 남기세요." >&2
  exit 2
fi

# git commit 후 -> /review 또는 /pr 제안 (gh 호출 없이 로컬 판단)
if echo "$cmd" | grep -qE 'git commit '; then
  echo "커밋 완료. /review 후 /pr 로 PR을 생성하세요." >&2
  exit 2
fi

exit 0
