#!/bin/bash
# [PreToolUse] main 직접 push 및 force push 차단
# matcher: Bash

cmd="$CLAUDE_BASH_COMMAND"
if [ -z "$cmd" ]; then
  exit 0
fi

# force push 차단
if echo "$cmd" | grep -qE 'git\s+push\s+.*(--force|--force-with-lease|-f)\b'; then
  echo '🚫 [하네스 차단] force push는 허용되지 않습니다.'
  exit 1
fi

# main 직접 push 차단
if echo "$cmd" | grep -qE 'git\s+push\s+origin\s+main\b'; then
  echo '🚫 [하네스 차단] main 브랜치에 직접 push할 수 없습니다. PR을 사용하세요.'
  exit 1
fi