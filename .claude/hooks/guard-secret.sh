#!/bin/bash
# [PreToolUse] 민감 파일 커밋 차단 (보조 방어선)
# matcher: Bash
# 입력: stdin JSON { "tool_name", "tool_input": { "command": "..." } }
#
# 주 방어선은 .githooks/pre-commit (git 레벨에서 차단)
# 이 훅은 Claude가 git add로 민감 파일을 스테이징하려는 것도 잡아냄

command -v jq >/dev/null || { echo "jq가 필요합니다" >&2; exit 2; }

input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // empty')

# git add 명령에서 민감 파일 패턴 확인
if echo "$cmd" | grep -qE 'git add'; then
  # .env.example, .env.sample, .env.template은 허용
  # .env, .env.local, .env.production 등은 차단
  cleaned=$(echo "$cmd" | sed -E 's/\.env\.(example|sample|template)//g')
  if echo "$cleaned" | grep -qE '\.env(\s|$|\.)'; then
    echo '민감 파일을 스테이징하려 합니다. .env 파일은 커밋할 수 없습니다.' >&2
    exit 2
  fi
  if echo "$cmd" | grep -qE '\.(pem|key|p12)(\s|$)|credentials\.json'; then
    echo '민감 파일을 스테이징하려 합니다. 인증서/키 파일은 커밋할 수 없습니다.' >&2
    exit 2
  fi
fi

# git commit 시 스테이징된 파일도 확인 (add와 commit이 별도 명령일 때)
if echo "$cmd" | grep -qE 'git commit'; then
  # 템플릿/예시 파일은 제외하고 .env* 패턴 확인
  SENSITIVE=$(git diff --cached --name-only 2>/dev/null | grep -E '\.env' | grep -vE '\.(example|sample|template)$' || true)
  SENSITIVE="${SENSITIVE}$(git diff --cached --name-only 2>/dev/null | grep -E '\.(pem|key|p12)$|credentials\.json$' || true)"
  if [ -n "$SENSITIVE" ]; then
    echo "민감 파일이 스테이징되어 있습니다:" >&2
    echo "$SENSITIVE" | sed 's/^/  - /' >&2
    exit 2
  fi
fi
