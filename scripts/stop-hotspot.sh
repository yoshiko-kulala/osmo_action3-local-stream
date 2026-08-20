#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
require_command nmcli
nmcli connection down "$OSMO_SSID"
