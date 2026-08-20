#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

url="http://127.0.0.1:8889/live/action3"
if command -v xdg-open >/dev/null 2>&1; then
  xdg-open "$url" >/dev/null 2>&1 &
  echo "Opened $url"
else
  echo "Open this URL in a WebRTC-capable browser: $url"
fi
