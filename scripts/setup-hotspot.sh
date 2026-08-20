#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

require_command nmcli
require_env OSMO_PASSWORD

if (( ${#OSMO_PASSWORD} < 8 || ${#OSMO_PASSWORD} > 63 )); then
  echo "OSMO_PASSWORD must contain 8 to 63 characters" >&2
  exit 1
fi

wifi_iface="${OSMO_WIFI_IFACE:-}"
if [[ -z "$wifi_iface" ]]; then
  wifi_iface="$(nmcli -t -f DEVICE,TYPE device status | awk -F: '$2 == "wifi" {print $1; exit}')"
fi
if [[ -z "$wifi_iface" ]]; then
  echo "No Wi-Fi interface found; set OSMO_WIFI_IFACE in .env" >&2
  exit 1
fi

ap_supported="$(nmcli -g WIFI-PROPERTIES.AP device show "$wifi_iface")"
if [[ "$ap_supported" != "yes" ]]; then
  echo "$wifi_iface does not report AP mode support" >&2
  exit 1
fi

if ! nmcli -t -f NAME connection show | grep -Fxq "$OSMO_SSID"; then
  nmcli connection add type wifi ifname "$wifi_iface" con-name "$OSMO_SSID" autoconnect no ssid "$OSMO_SSID"
fi

nmcli connection modify "$OSMO_SSID" \
  connection.interface-name "$wifi_iface" \
  connection.autoconnect no \
  802-11-wireless.ssid "$OSMO_SSID" \
  802-11-wireless.mode ap \
  802-11-wireless.band bg \
  wifi-sec.key-mgmt wpa-psk \
  wifi-sec.psk "$OSMO_PASSWORD" \
  ipv4.method shared \
  ipv4.addresses "$OSMO_PC_IP/24" \
  ipv6.method disabled

nmcli connection up "$OSMO_SSID"
nmcli -f DEVICE,TYPE,STATE,CONNECTION device status
ip -brief addr show "$wifi_iface"
