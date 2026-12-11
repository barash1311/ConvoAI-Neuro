#!/usr/bin/env bash

select_convoai_java() {
  local candidates=()
  local candidate
  local version_output
  local major

  if [[ -n "${JAVA_HOME:-}" ]]; then
    candidates+=("$JAVA_HOME/bin/java")
  fi
  if command -v java >/dev/null 2>&1; then
    candidates+=("$(command -v java)")
  fi
  candidates+=(
    "/opt/homebrew/opt/openjdk/bin/java"
    "/usr/local/opt/openjdk/bin/java"
  )

  for candidate in "${candidates[@]}"; do
    [[ -x "$candidate" ]] || continue
    version_output="$($candidate -version 2>&1 | head -n 1)"
    major="$(printf '%s\n' "$version_output" | sed -E 's/.*version "([0-9]+).*/\1/')"
    if [[ "$major" =~ ^[0-9]+$ ]] && (( major >= 21 && major < 28 )); then
      CONVOAI_JAVA="$candidate"
      CONVOAI_JAVA_MAJOR="$major"
      CONVOAI_JAVA_HOME="$(cd "$(dirname "$candidate")/.." && pwd)"
      export CONVOAI_JAVA CONVOAI_JAVA_MAJOR CONVOAI_JAVA_HOME
      return 0
    fi
  done

  return 1
}
