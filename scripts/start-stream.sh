#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

require_env OSMO_PASSWORD
binary="$PROJECT_DIR/bin/osmo-live"
if [[ ! -x "$binary" ]]; then
  echo "Run ./scripts/install-tools.sh first" >&2
  exit 1
fi

args=(
  -ssid "$OSMO_SSID"
  -password "$OSMO_PASSWORD"
  -rtmp "rtmp://$OSMO_PC_IP/live/action3"
  -res "$OSMO_RES"
  -fps "$OSMO_FPS"
  -bitrate "$OSMO_BITRATE"
  -steady "$OSMO_STEADY"
)
if [[ -n "${OSMO_DEVICE:-}" ]]; then
  args+=( -device "$OSMO_DEVICE" )
fi

exec "$binary" "${args[@]}"
