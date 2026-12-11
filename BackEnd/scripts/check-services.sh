#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
source "$SCRIPT_DIR/lib/local-env.sh"

if ! load_convoai_local_env "$BACKEND_DIR/.env"; then
  exit 1
fi

GATEWAY_PORT="${GATEWAY_PORT:-8080}"
CONVERSATION_SERVICE_PORT="${CONVERSATION_SERVICE_PORT:-8081}"
INTELLIGENCE_SERVICE_PORT="${INTELLIGENCE_SERVICE_PORT:-8082}"
FAILED=0

check_service() {
  local name="$1"
  local url="$2"
  local response

  if ! response="$(curl --fail --silent --show-error --connect-timeout 1 --max-time 3 "$url" 2>/dev/null)"; then
    printf '%-24s UNAVAILABLE (%s)\n' "$name" "$url"
    FAILED=1
    return
  fi

  if printf '%s' "$response" | grep -q '"status":"UP"'; then
    printf '%-24s RUNNING\n' "$name"
  else
    printf '%-24s UNEXPECTED RESPONSE: %s\n' "$name" "$response"
    FAILED=1
  fi
}

check_service api-gateway "http://127.0.0.1:$GATEWAY_PORT/actuator/health"
check_service conversation-service "http://127.0.0.1:$CONVERSATION_SERVICE_PORT/actuator/health"
check_service intelligence-service "http://127.0.0.1:$INTELLIGENCE_SERVICE_PORT/actuator/health"

exit "$FAILED"
