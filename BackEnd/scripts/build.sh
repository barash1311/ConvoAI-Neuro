#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
source "$SCRIPT_DIR/lib/java.sh"

if ! select_convoai_java; then
  printf 'No compatible JDK found. Install Java 21 LTS or provide JAVA_HOME for JDK 21-27.\n' >&2
  exit 1
fi

cd "$BACKEND_DIR"
JAVA_HOME="$CONVOAI_JAVA_HOME" exec ./mvnw clean package "$@"
