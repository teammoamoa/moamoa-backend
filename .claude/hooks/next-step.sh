#!/bin/bash
# 현재 git 상태를 기반으로 워크플로우 단계를 판별하고 다음 추천 커맨드를 출력
#
# 사용처:
#   - SessionStart 훅에서 호출 (컨텍스트 주입)
#   - status line 연동
#
# 출력 형식 (stdout):
#   단계: <stage>  |  다음: <recommendation>
#
# 단계 판별 로직:
#   main + 작업 브랜치 없음        -> idle       -> /spec 또는 /issue
#   브랜치 있고 커밋/변경 없음      -> ready      -> /scaffold
#   스테이징 안 된 변경 있음        -> coding     -> /test, /review, /commit
#   커밋 있고 PR 없음              -> reviewable -> /review, /pr
#   PR 열려 있음                   -> pr-open    -> /journal

set -euo pipefail
cd "${CLAUDE_PROJECT_DIR:-.}"

# --- 기본 정보 수집 ---
branch=$(git branch --show-current 2>/dev/null || echo "")
main_branch="main"

# main 브랜치가 없으면 master 시도
if ! git rev-parse --verify "$main_branch" >/dev/null 2>&1; then
  if git rev-parse --verify "master" >/dev/null 2>&1; then
    main_branch="master"
  fi
fi

# 이슈 번호 추출 (브랜치명에서 #N 또는 /N 패턴)
issue_num=""
if [ -n "$branch" ]; then
  issue_num=$(echo "$branch" | grep -oE '[0-9]+' | head -1 || true)
fi

# --- 상태 계산 ---
has_uncommitted=false
has_commits_ahead=false
has_open_pr=false
commit_count=0

# 커밋되지 않은 변경 확인
if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
  has_uncommitted=true
fi

# main 대비 앞선 커밋 수
if [ -n "$branch" ] && [ "$branch" != "$main_branch" ]; then
  commit_count=$(git rev-list --count "${main_branch}..HEAD" 2>/dev/null || echo "0")
  if [ "$commit_count" -gt 0 ]; then
    has_commits_ahead=true
  fi
fi

# PR 존재 여부 (gh가 있을 때만, 캐시 파일 활용)
if command -v gh >/dev/null 2>&1 && [ -n "$branch" ] && [ "$branch" != "$main_branch" ]; then
  # 캐시 파일이 60초 이내면 재사용
  cache_key=$(echo "$branch" | tr '/' '-')
  cache_file="/tmp/moamoa-pr-cache-${cache_key}"
  if [ -f "$cache_file" ] && [ "$(( $(date +%s) - $(stat -f%m "$cache_file" 2>/dev/null || stat -c%Y "$cache_file" 2>/dev/null || echo 0) ))" -lt 60 ]; then
    has_open_pr=$(cat "$cache_file")
  else
    pr_state=$(gh pr view --json state -q '.state' 2>/dev/null || echo "NONE")
    if [ "$pr_state" = "OPEN" ]; then
      has_open_pr=true
    fi
    echo "$has_open_pr" > "$cache_file"
  fi
fi

# --- 단계 판별 ---
stage=""
recommendation=""

if [ -z "$branch" ] || [ "$branch" = "$main_branch" ]; then
  stage="idle"
  recommendation="/spec 또는 /issue 로 새 작업을 시작하세요"
elif [ "$has_uncommitted" = true ]; then
  stage="coding"
  if [ "$commit_count" -eq 0 ]; then
    recommendation="/test 로 테스트를 작성하고, /commit 으로 커밋하세요"
  else
    recommendation="/review, /commit 후 /pr 을 고려하세요"
  fi
elif [ "$has_open_pr" = true ]; then
  stage="pr-open"
  recommendation="/journal 로 세션 기록을 남기세요"
elif [ "$has_commits_ahead" = true ]; then
  stage="reviewable"
  recommendation="/review 후 /pr 로 PR을 생성하세요"
else
  # 브랜치는 있지만 변경도 커밋도 없음
  stage="ready"
  recommendation="/scaffold 로 코드 스캐폴딩을 시작하세요"
fi

# --- 출력 ---
output=""
if [ -n "$issue_num" ]; then
  output="#${issue_num} ${branch}"
else
  output="${branch}"
fi
output="${output}  |  단계: ${stage}  |  다음: ${recommendation}"

echo "$output"