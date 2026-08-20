#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

for command_name in nmcli ip bluetoothctl rfkill; do
  require_command "$command_name"
done

echo "== NetworkManager devices =="
nmcli -f DEVICE,TYPE,STATE,CONNECTION device status

echo
echo "== Saved NetworkManager connections =="
nmcli -f NAME,UUID,TYPE,DEVICE connection show

echo
echo "== Addresses =="
ip -brief addr

echo
echo "== Radio blocks =="
rfkill list

echo
echo "== Bluetooth controller =="
bluetoothctl show

wifi_iface="${OSMO_WIFI_IFACE:-}"
if [[ -z "$wifi_iface" ]]; then
  wifi_iface="$(nmcli -t -f DEVICE,TYPE device status | awk -F: '$2 == "wifi" {print $1; exit}')"
fi
if [[ -z "$wifi_iface" ]]; then
  echo "No Wi-Fi interface found" >&2
  exit 1
fi

echo
echo "== Wi-Fi capabilities: $wifi_iface =="
nmcli -f GENERAL.DEVICE,WIFI-PROPERTIES.AP,WIFI-PROPERTIES.2GHZ,WIFI-PROPERTIES.5GHZ device show "$wifi_iface"
