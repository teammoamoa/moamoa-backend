#!/bin/bash
# [SessionStart] 세션 시작 시 현재 작업 컨텍스트를 자동 주입
# matcher: startup|resume|compact (settings.json 기준)
#
# stdout으로 출력한 내용이 Claude의 컨텍스트로 들어감
# 느린 작업(gh)은 여기서만 실행하고, 결과를 캐시해서 다른 훅이 재사용

set -euo pipefail
cd "${CLAUDE_PROJECT_DIR:-.}"

echo "=== 세션 컨텍스트 ==="
echo ""

# --- 1. 현재 단계 (next-step.sh 재사용) ---
step_output=""
if [ -f ".claude/hooks/next-step.sh" ]; then
  step_output=$(bash .claude/hooks/next-step.sh 2>/dev/null || echo "")
fi
if [ -n "$step_output" ]; then
  echo "[워크플로우] $step_output"
  echo ""
fi

# --- 2. 현재 브랜치의 이슈 체크리스트 ---
branch=$(git branch --show-current 2>/dev/null || echo "")
issue_num=""
if [ -n "$branch" ]; then
  issue_num=$(echo "$branch" | grep -oE '[0-9]+' | head -1 || true)
fi

if [ -n "$issue_num" ] && command -v gh >/dev/null 2>&1; then
  echo "[이슈 #${issue_num} 체크리스트]"
  # 체크리스트 항목만 추출 (- [ ] 또는 - [x])
  checklist=$(gh issue view "$issue_num" --json body -q '.body' 2>/dev/null | grep -E '^\s*- \[[ x]\]' || echo "")
  if [ -n "$checklist" ]; then
    echo "$checklist"
  else
    echo "  (체크리스트 없음)"
  fi
  echo ""
fi

# --- 3. 최근 journal의 "다음에 할 일" ---
latest_journal=$(ls docs/journal/[0-9]*.md 2>/dev/null | sort -r | head -1 || true)
if [ -n "$latest_journal" ]; then
  # "다음" 또는 "TODO" 또는 "할 일" 섹션 추출
  next_todo=$(awk '/^##.*([Dd]다음|TODO|할.일|다음에|Next)/{found=1; next} found && /^##/{exit} found{print}' "$latest_journal" 2>/dev/null | head -10)
  if [ -n "$next_todo" ]; then
    journal_name=$(basename "$latest_journal")
    echo "[이전 세션 할 일] (${journal_name})"
    echo "$next_todo"
    echo ""
  fi
fi

# --- 4. 최근 decisions 목록 (최신 5개) ---
decisions=$(ls docs/decisions/[0-9]*.md 2>/dev/null | sort -r | head -5 || true)
if [ -n "$decisions" ]; then
  echo "[최근 결정 사항]"
  for f in $decisions; do
    title=$(grep -m1 '^# ' "$f" 2>/dev/null | sed 's/^# *//')
    echo "  - $(basename "$f"): $title"
  done
  echo ""
fi

echo "=== 세션 컨텍스트 끝 ==="
