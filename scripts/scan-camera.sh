#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

binary="$PROJECT_DIR/bin/osmo-live"
if [[ ! -x "$binary" ]]; then
  echo "Run ./scripts/install-tools.sh first" >&2
  exit 1
fi

# osmo-live currently validates these flags before scan; placeholder values are not sent.
exec "$binary" -scan -ssid placeholder -password placeholder -rtmp rtmp://127.0.0.1/live/action3
