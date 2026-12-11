#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
RUNTIME_DIR="$BACKEND_DIR/.runtime"
source "$SCRIPT_DIR/lib/java.sh"
source "$SCRIPT_DIR/lib/local-env.sh"

if ! select_convoai_java; then
  printf 'No compatible JDK found. Install Java 21 LTS or provide JAVA_HOME for JDK 21-27.\n' >&2
  exit 1
fi

load_convoai_local_env "$BACKEND_DIR/.env"

if [[ "${APP_ENV:-local}" != "local" ]]; then
  printf 'start-local.sh only accepts APP_ENV=local\n' >&2
  exit 1
fi

GATEWAY_PORT="${GATEWAY_PORT:-8080}"
CONVERSATION_SERVICE_PORT="${CONVERSATION_SERVICE_PORT:-8081}"
INTELLIGENCE_SERVICE_PORT="${INTELLIGENCE_SERVICE_PORT:-8082}"
LOCAL_JAVA_OPTS="${LOCAL_JAVA_OPTS:--Xms64m -Xmx256m}"

GATEWAY_JAR="$BACKEND_DIR/services/api-gateway/target/api-gateway-0.1.0-SNAPSHOT.jar"
CONVERSATION_JAR="$BACKEND_DIR/services/conversation-service/target/conversation-service-0.1.0-SNAPSHOT.jar"
INTELLIGENCE_JAR="$BACKEND_DIR/services/intelligence-service/target/intelligence-service-0.1.0-SNAPSHOT.jar"

for jar in "$GATEWAY_JAR" "$CONVERSATION_JAR" "$INTELLIGENCE_JAR"; do
  if [[ ! -f "$jar" ]]; then
    printf 'Missing executable JAR: %s\nRun ./scripts/build.sh first.\n' "$jar" >&2
    exit 1
  fi
done

mkdir -p "$RUNTIME_DIR"

is_our_process() {
  local pid="$1"
  local jar="$2"
  kill -0 "$pid" 2>/dev/null && ps -p "$pid" -o command= 2>/dev/null | grep -F -- "$jar" >/dev/null
}

for name in api-gateway conversation-service intelligence-service; do
  pid_file="$RUNTIME_DIR/$name.pid"
  if [[ -f "$pid_file" ]]; then
    pid="$(sed -n '1p' "$pid_file")"
    jar_var=""
    case "$name" in
      api-gateway) jar_var="$GATEWAY_JAR" ;;
      conversation-service) jar_var="$CONVERSATION_JAR" ;;
      intelligence-service) jar_var="$INTELLIGENCE_JAR" ;;
    esac
    if [[ "$pid" =~ ^[0-9]+$ ]] && is_our_process "$pid" "$jar_var"; then
      printf '%s is already running with PID %s\n' "$name" "$pid" >&2
      exit 1
    fi
    unlink "$pid_file"
  fi
done

for port in "$GATEWAY_PORT" "$CONVERSATION_SERVICE_PORT" "$INTELLIGENCE_SERVICE_PORT"; do
  if lsof -nP -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1; then
    printf 'Required port %s is already in use\n' "$port" >&2
    exit 1
  fi
done

STARTED_NAMES=()
STARTED_PIDS=()
STARTED_JARS=()

cleanup_started() {
  local index
  for ((index=${#STARTED_PIDS[@]}-1; index>=0; index--)); do
    if is_our_process "${STARTED_PIDS[$index]}" "${STARTED_JARS[$index]}"; then
      kill "${STARTED_PIDS[$index]}" 2>/dev/null || true
    fi
    [[ ! -f "$RUNTIME_DIR/${STARTED_NAMES[$index]}.pid" ]] || unlink "$RUNTIME_DIR/${STARTED_NAMES[$index]}.pid"
  done
}

start_service() {
  local name="$1"
  local jar="$2"
  local port="$3"
  local health_url="http://127.0.0.1:$port/actuator/health"
  local java_options=()
  read -r -a java_options <<< "$LOCAL_JAVA_OPTS"

  "$CONVOAI_JAVA" "${java_options[@]}" -jar "$jar" --spring.profiles.active=local > "$RUNTIME_DIR/$name.log" 2>&1 &
  local pid=$!
  printf '%s\n' "$pid" > "$RUNTIME_DIR/$name.pid"
  STARTED_NAMES+=("$name")
  STARTED_PIDS+=("$pid")
  STARTED_JARS+=("$jar")

  local attempt
  for attempt in {1..30}; do
    if ! kill -0 "$pid" 2>/dev/null; then
      printf '%s exited during startup; see %s\n' "$name" "$RUNTIME_DIR/$name.log" >&2
      return 1
    fi
    if curl --fail --silent --connect-timeout 1 --max-time 2 "$health_url" | grep -q '"status":"UP"'; then
      printf 'Started %-24s PID=%s port=%s\n' "$name" "$pid" "$port"
      return 0
    fi
    sleep 1
  done

  printf '%s did not become healthy within 30 seconds; see %s\n' "$name" "$RUNTIME_DIR/$name.log" >&2
  return 1
}

trap 'cleanup_started' ERR INT TERM
start_service api-gateway "$GATEWAY_JAR" "$GATEWAY_PORT"
start_service conversation-service "$CONVERSATION_JAR" "$CONVERSATION_SERVICE_PORT"
start_service intelligence-service "$INTELLIGENCE_JAR" "$INTELLIGENCE_SERVICE_PORT"
trap - ERR INT TERM

printf 'All Phase 01 services are healthy. Logs and PID files are in %s\n' "$RUNTIME_DIR"
