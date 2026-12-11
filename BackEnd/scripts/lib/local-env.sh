#!/usr/bin/env bash

load_convoai_local_env() {
  local env_file="$1"
  local line
  local key
  local value

  [[ -f "$env_file" ]] || return 0

  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
    if [[ ! "$line" =~ ^([A-Z][A-Z0-9_]*)=(.*)$ ]]; then
      printf 'Invalid .env entry; expected KEY=VALUE: %s\n' "$line" >&2
      return 1
    fi
    key="${BASH_REMATCH[1]}"
    value="${BASH_REMATCH[2]}"
    case "$key" in
      APP_ENV|APP_VERSION|APP_PHASE|GATEWAY_PORT|CONVERSATION_SERVICE_PORT|INTELLIGENCE_SERVICE_PORT|GATEWAY_BIND_ADDRESS|CONVERSATION_BIND_ADDRESS|INTELLIGENCE_BIND_ADDRESS|FRONTEND_ORIGIN)
        export "$key=$value"
        ;;
      *)
        printf 'Unsupported key in .env: %s\n' "$key" >&2
        return 1
        ;;
    esac
  done < "$env_file"
}
