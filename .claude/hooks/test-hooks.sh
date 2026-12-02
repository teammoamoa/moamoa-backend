#!/bin/bash
# 훅 회귀 테스트 스크립트
# 사용법: bash .claude/hooks/test-hooks.sh
#
# 각 훅에 대해 pass/fail 케이스를 실행하고 결과를 집계한다.
# 임시 디렉토리에서 테스트용 파일을 생성하므로 프로젝트에 영향 없음.

set -uo pipefail

HOOKS_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$HOOKS_DIR/../.." && pwd)"

PASS=0
FAIL=0
ERRORS=""

# 색상
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

# --- 유틸리티 ---

assert_exit() {
  local test_name="$1"
  local expected="$2"
  local actual="$3"

  if [ "$actual" -eq "$expected" ]; then
    echo -e "  ${GREEN}PASS${NC} $test_name (exit $actual)"
    PASS=$((PASS + 1))
  else
    echo -e "  ${RED}FAIL${NC} $test_name (expected exit $expected, got $actual)"
    FAIL=$((FAIL + 1))
    ERRORS="${ERRORS}\n  - $test_name"
  fi
}

run_hook() {
  local hook="$1"
  local input="$2"
  echo "$input" | "$HOOKS_DIR/$hook" >/dev/null 2>/dev/null
  echo $?
}

# --- guard-env.sh ---

echo ""
echo "=== guard-env.sh ==="

rc=$(run_hook "guard-env.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/project/.env"}}')
assert_exit ".env 차단" 2 "$rc"

rc=$(run_hook "guard-env.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/project/.env.local"}}')
assert_exit ".env.local 차단" 2 "$rc"

rc=$(run_hook "guard-env.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/project/.env.production"}}')
assert_exit ".env.production 차단" 2 "$rc"

rc=$(run_hook "guard-env.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/project/src/.env"}}')
assert_exit "하위 경로 .env 차단" 2 "$rc"

rc=$(run_hook "guard-env.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/project/.env.example"}}')
assert_exit ".env.example 허용" 0 "$rc"

rc=$(run_hook "guard-env.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/project/.env.sample"}}')
assert_exit ".env.sample 허용" 0 "$rc"

rc=$(run_hook "guard-env.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/project/.env.template"}}')
assert_exit ".env.template 허용" 0 "$rc"

rc=$(run_hook "guard-env.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/project/src/Main.java"}}')
assert_exit "일반 파일 허용" 0 "$rc"

rc=$(run_hook "guard-env.sh" '{"tool_name":"Edit","tool_input":{"file_path":""}}')
assert_exit "빈 경로 허용" 0 "$rc"

# --- check-entity.sh ---

echo ""
echo "=== check-entity.sh ==="

TMPDIR_ENTITY=$(mktemp -d)
trap "rm -rf $TMPDIR_ENTITY" EXIT

# 올바른 Entity
cat > "$TMPDIR_ENTITY/GoodEntity.java" <<'JAVA'
@Entity
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class GoodEntity extends BaseEntity {
    private String name;
}
JAVA

rc=$(run_hook "check-entity.sh" "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$TMPDIR_ENTITY/GoodEntity.java\"}}")
assert_exit "올바른 Entity 통과" 0 "$rc"

# @Setter 사용
cat > "$TMPDIR_ENTITY/SetterEntity.java" <<'JAVA'
@Entity
@Setter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class SetterEntity extends BaseEntity {
    private String name;
}
JAVA

rc=$(run_hook "check-entity.sh" "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$TMPDIR_ENTITY/SetterEntity.java\"}}")
assert_exit "@Setter 차단" 2 "$rc"

# @NoArgsConstructor 누락
cat > "$TMPDIR_ENTITY/NoNoArgs.java" <<'JAVA'
@Entity
public class NoNoArgs extends BaseEntity {
    private String name;
}
JAVA

rc=$(run_hook "check-entity.sh" "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$TMPDIR_ENTITY/NoNoArgs.java\"}}")
assert_exit "@NoArgsConstructor 누락 차단" 2 "$rc"

# BaseEntity 미상속 (경고만, 통과)
cat > "$TMPDIR_ENTITY/NoBase.java" <<'JAVA'
@Entity
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class NoBase {
    private String name;
}
JAVA

rc=$(run_hook "check-entity.sh" "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$TMPDIR_ENTITY/NoBase.java\"}}")
assert_exit "BaseEntity 미상속 경고만 (통과)" 0 "$rc"

# Java가 아닌 파일
rc=$(run_hook "check-entity.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/project/readme.md"}}')
assert_exit "Java 외 파일 통과" 0 "$rc"

# @Entity 없는 Java
cat > "$TMPDIR_ENTITY/NotEntity.java" <<'JAVA'
public class NotEntity {
    private String name;
}
JAVA

rc=$(run_hook "check-entity.sh" "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$TMPDIR_ENTITY/NotEntity.java\"}}")
assert_exit "@Entity 없으면 통과" 0 "$rc"

# --- check-package-structure.sh ---

echo ""
echo "=== check-package-structure.sh ==="

# 올바른 패키지 구조
rc=$(run_hook "check-package-structure.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/src/main/java/com/moahub/moamoa/domain/trip/entity/Trip.java"}}')
assert_exit "entity/ 경로 통과" 0 "$rc"

rc=$(run_hook "check-package-structure.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/src/main/java/com/moahub/moamoa/domain/trip/controller/TripController.java"}}')
assert_exit "controller/ 경로 통과" 0 "$rc"

rc=$(run_hook "check-package-structure.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/src/main/java/com/moahub/moamoa/domain/trip/service/TripService.java"}}')
assert_exit "service/ 경로 통과" 0 "$rc"

rc=$(run_hook "check-package-structure.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/src/main/java/com/moahub/moamoa/domain/trip/repository/TripRepository.java"}}')
assert_exit "repository/ 경로 통과" 0 "$rc"

rc=$(run_hook "check-package-structure.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/src/main/java/com/moahub/moamoa/domain/trip/dto/TripDto.java"}}')
assert_exit "dto/ 경로 통과" 0 "$rc"

rc=$(run_hook "check-package-structure.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/src/main/java/com/moahub/moamoa/domain/trip/exception/TripException.java"}}')
assert_exit "exception/ 경로 통과" 0 "$rc"

# 잘못된 패키지 구조
rc=$(run_hook "check-package-structure.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/src/main/java/com/moahub/moamoa/domain/trip/model/Trip.java"}}')
assert_exit "model/ 경로 차단" 2 "$rc"

rc=$(run_hook "check-package-structure.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/src/main/java/com/moahub/moamoa/domain/trip/util/TripUtil.java"}}')
assert_exit "util/ 경로 차단" 2 "$rc"

# 도메인 외 파일은 무시
rc=$(run_hook "check-package-structure.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/src/main/java/com/moahub/moamoa/global/config/AppConfig.java"}}')
assert_exit "global/ 패키지 통과" 0 "$rc"

rc=$(run_hook "check-package-structure.sh" '{"tool_name":"Edit","tool_input":{"file_path":"/project/readme.md"}}')
assert_exit "Java 외 파일 통과" 0 "$rc"

# --- guard-secret.sh ---

echo ""
echo "=== guard-secret.sh ==="

rc=$(run_hook "guard-secret.sh" '{"tool_name":"Bash","tool_input":{"command":"git add .env"}}')
assert_exit "git add .env 차단" 2 "$rc"

rc=$(run_hook "guard-secret.sh" '{"tool_name":"Bash","tool_input":{"command":"git add .env.local src/Main.java"}}')
assert_exit "git add .env.local 차단" 2 "$rc"

rc=$(run_hook "guard-secret.sh" '{"tool_name":"Bash","tool_input":{"command":"git add server.pem"}}')
assert_exit "git add .pem 차단" 2 "$rc"

rc=$(run_hook "guard-secret.sh" '{"tool_name":"Bash","tool_input":{"command":"git add private.key"}}')
assert_exit "git add .key 차단" 2 "$rc"

rc=$(run_hook "guard-secret.sh" '{"tool_name":"Bash","tool_input":{"command":"git add keystore.p12"}}')
assert_exit "git add .p12 차단" 2 "$rc"

rc=$(run_hook "guard-secret.sh" '{"tool_name":"Bash","tool_input":{"command":"git add credentials.json"}}')
assert_exit "git add credentials.json 차단" 2 "$rc"

rc=$(run_hook "guard-secret.sh" '{"tool_name":"Bash","tool_input":{"command":"git add .env.example"}}')
assert_exit "git add .env.example 허용" 0 "$rc"

rc=$(run_hook "guard-secret.sh" '{"tool_name":"Bash","tool_input":{"command":"git add src/Main.java"}}')
assert_exit "git add 일반 파일 허용" 0 "$rc"

rc=$(run_hook "guard-secret.sh" '{"tool_name":"Bash","tool_input":{"command":"ls -la"}}')
assert_exit "git 외 명령 허용" 0 "$rc"

# --- suggest-commands.sh ---

echo ""
echo "=== suggest-commands.sh ==="

rc=$(run_hook "suggest-commands.sh" '{"tool_name":"Bash","tool_input":{"command":"gh issue create --title test"}}')
assert_exit "gh issue create -> /branch 제안 (exit 2)" 2 "$rc"

rc=$(run_hook "suggest-commands.sh" '{"tool_name":"Bash","tool_input":{"command":"git checkout -b feat/test"}}')
assert_exit "git checkout -b -> /scaffold 제안 (exit 2)" 2 "$rc"

rc=$(run_hook "suggest-commands.sh" '{"tool_name":"Bash","tool_input":{"command":"gh pr create --title test"}}')
assert_exit "gh pr create -> /journal 제안 (exit 2)" 2 "$rc"

rc=$(run_hook "suggest-commands.sh" '{"tool_name":"Bash","tool_input":{"command":"git commit -m \"fix: bug\""}}')
assert_exit "git commit -> /review 제안 (exit 2)" 2 "$rc"

rc=$(run_hook "suggest-commands.sh" '{"tool_name":"Bash","tool_input":{"command":"./gradlew test"}}')
assert_exit "일반 명령 통과 (exit 0)" 0 "$rc"

rc=$(run_hook "suggest-commands.sh" '{"tool_name":"Bash","tool_input":{"command":""}}')
assert_exit "빈 명령 통과 (exit 0)" 0 "$rc"

# --- inject-domain-context.sh ---

echo ""
echo "=== inject-domain-context.sh ==="

# stdout에 출력이 있는지만 확인 (항상 exit 0)
inject_has_output() {
  local input="$1"
  local output
  output=$(echo "$input" | CLAUDE_PROJECT_DIR="$PROJECT_DIR" "$HOOKS_DIR/inject-domain-context.sh" 2>/dev/null)
  [ -n "$output" ] && echo 1 || echo 0
}

has=$(inject_has_output '{"prompt":"여행 일정을 추가해줘"}')
assert_exit "여행 키워드 매칭" 1 "$has"

has=$(inject_has_output '{"prompt":"인증 토큰이 만료됐어"}')
assert_exit "인증 키워드 매칭" 1 "$has"

has=$(inject_has_output '{"prompt":"정산 기능을 만들어줘"}')
assert_exit "정산 키워드 매칭" 1 "$has"

has=$(inject_has_output '{"prompt":"모임통장 잔액 확인"}')
assert_exit "모임통장 키워드 매칭" 1 "$has"

has=$(inject_has_output '{"prompt":"hello world"}')
assert_exit "무관 프롬프트 무출력" 0 "$has"

has=$(inject_has_output '{"prompt":""}')
assert_exit "빈 프롬프트 무출력" 0 "$has"

# --- 결과 요약 ---

echo ""
echo "==============================="
TOTAL=$((PASS + FAIL))
echo -e "  총 ${TOTAL}개 테스트: ${GREEN}${PASS} PASS${NC}, ${RED}${FAIL} FAIL${NC}"

if [ "$FAIL" -gt 0 ]; then
  echo -e "\n${RED}실패 목록:${NC}${ERRORS}"
  echo ""
  exit 1
else
  echo ""
  exit 0
fi