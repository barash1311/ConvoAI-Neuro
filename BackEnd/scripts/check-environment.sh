#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
source "$SCRIPT_DIR/lib/java.sh"
source "$SCRIPT_DIR/lib/local-env.sh"
FAILED=0

if ! load_convoai_local_env "$BACKEND_DIR/.env"; then
  exit 1
fi

pass() { printf 'OK   %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1" >&2; FAILED=1; }
optional() {
  if command -v "$1" >/dev/null 2>&1; then
    printf 'INFO optional tool available: %s\n' "$1"
  else
    printf 'INFO optional tool not available: %s\n' "$1"
  fi
}

if select_convoai_java; then
  pass "Java $CONVOAI_JAVA_MAJOR can compile the Java 21 release target ($CONVOAI_JAVA)"
  if (( CONVOAI_JAVA_MAJOR != 21 )); then
    printf 'INFO Java 21 LTS is the project baseline; selected runtime is Java %s\n' "$CONVOAI_JAVA_MAJOR"
  fi
else
  fail "no compatible JDK 21 through 27 is available"
fi

if [[ -x "$BACKEND_DIR/mvnw" && -f "$BACKEND_DIR/.mvn/wrapper/maven-wrapper.properties" ]]; then
  pass "Maven Wrapper is present"
else
  fail "Maven Wrapper is incomplete or not executable"
fi

for path in \
  "$BACKEND_DIR/shared/common-contracts" \
  "$BACKEND_DIR/services/api-gateway" \
  "$BACKEND_DIR/services/conversation-service" \
  "$BACKEND_DIR/services/intelligence-service"; do
  if [[ -d "$path" ]]; then
    pass "required directory: ${path#$BACKEND_DIR/}"
  else
    fail "missing required directory: ${path#$BACKEND_DIR/}"
  fi
done

ARCH="$(uname -m)"
case "$ARCH" in
  arm64|aarch64|x86_64|amd64) pass "supported architecture: $ARCH" ;;
  *) fail "unsupported architecture: $ARCH" ;;
esac

for port in "${GATEWAY_PORT:-8080}" "${CONVERSATION_SERVICE_PORT:-8081}" "${INTELLIGENCE_SERVICE_PORT:-8082}"; do
  if lsof -nP -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1; then
    fail "TCP port $port is already in use"
  else
    pass "TCP port $port is available"
  fi
done

optional docker
optional ollama

exit "$FAILED"
