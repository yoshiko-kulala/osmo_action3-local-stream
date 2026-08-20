#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$PROJECT_DIR/.env"

if [[ -f "$ENV_FILE" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "$ENV_FILE"
  set +a
fi

OSMO_SSID="${OSMO_SSID:-OsmoRobot}"
OSMO_PC_IP="${OSMO_PC_IP:-10.42.0.1}"
OSMO_RES="${OSMO_RES:-1080}"
OSMO_FPS="${OSMO_FPS:-30}"
OSMO_BITRATE="${OSMO_BITRATE:-6000}"
OSMO_STEADY="${OSMO_STEADY:-1}"

require_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Required command not found: $1" >&2
    exit 1
  fi
}

require_env() {
  local name="$1"
  if [[ -z "${!name:-}" ]]; then
    echo "Set $name in $ENV_FILE" >&2
    exit 1
  fi
}
