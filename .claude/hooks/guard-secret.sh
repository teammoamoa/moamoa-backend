#!/bin/bash
# [PreCommit] 민감 파일 커밋 차단

if git diff --cached --name-only | grep -qE '(\.env|\.env\..+|credentials|secret|\.pem|\.key|\.p12)'; then
  echo '🚫 [하네스 차단] 민감 파일이 커밋에 포함되어 있습니다.'
  echo '  → .env, 인증서, 키 파일은 커밋할 수 없습니다.'
  exit 1
fi