#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
RUNTIME_DIR="$BACKEND_DIR/.runtime"
FAILED=0

stop_service() {
  local name="$1"
  local jar="$2"
  local pid_file="$RUNTIME_DIR/$name.pid"

  if [[ ! -f "$pid_file" ]]; then
    printf '%-24s not tracked\n' "$name"
    return
  fi

  local pid
  pid="$(sed -n '1p' "$pid_file")"
  if [[ ! "$pid" =~ ^[0-9]+$ ]]; then
    printf '%-24s invalid PID file; not stopping anything\n' "$name" >&2
    FAILED=1
    return
  fi

  if ! kill -0 "$pid" 2>/dev/null; then
    printf '%-24s already stopped\n' "$name"
    unlink "$pid_file"
    return
  fi

  if ! ps -p "$pid" -o command= 2>/dev/null | grep -F -- "$jar" >/dev/null; then
    printf '%-24s PID %s does not match expected JAR; not stopping it\n' "$name" "$pid" >&2
    FAILED=1
    return
  fi

  kill "$pid"
  local attempt
  for attempt in {1..20}; do
    if ! kill -0 "$pid" 2>/dev/null; then
      printf '%-24s stopped\n' "$name"
      unlink "$pid_file"
      return
    fi
    sleep 1
  done

  printf '%-24s did not stop within 20 seconds\n' "$name" >&2
  FAILED=1
}

stop_service api-gateway "$BACKEND_DIR/services/api-gateway/target/api-gateway-0.1.0-SNAPSHOT.jar"
stop_service conversation-service "$BACKEND_DIR/services/conversation-service/target/conversation-service-0.1.0-SNAPSHOT.jar"
stop_service intelligence-service "$BACKEND_DIR/services/intelligence-service/target/intelligence-service-0.1.0-SNAPSHOT.jar"

exit "$FAILED"
