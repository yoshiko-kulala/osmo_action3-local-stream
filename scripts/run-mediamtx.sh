#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

binary="$PROJECT_DIR/bin/mediamtx"
if [[ ! -x "$binary" ]]; then
  echo "Run ./scripts/install-tools.sh first" >&2
  exit 1
fi

exec "$binary" "$PROJECT_DIR/config/mediamtx.yml"
