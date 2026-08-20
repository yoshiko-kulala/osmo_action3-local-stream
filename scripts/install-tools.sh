#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

for command_name in curl git tar sha256sum; do
  require_command "$command_name"
done

GO_VERSION=1.25.6
GO_SHA256=f022b6aad78e362bcba9b0b94d09ad58c5a70c6ba3b7582905fababf5fe0181a
MEDIAMTX_VERSION=1.20.1
MEDIAMTX_SHA256=81b143f55a5d23d4a8c028d52869c14ea4a59919900528698fcc97a747fd69c6
OSMO_LIVE_COMMIT=77f4901acb14b76446e341d01f84a8c9c78c1116

CACHE_DIR="$PROJECT_DIR/.cache"
BIN_DIR="$PROJECT_DIR/bin"
mkdir -p "$CACHE_DIR" "$BIN_DIR"

go_archive="$CACHE_DIR/go${GO_VERSION}.linux-amd64.tar.gz"
if [[ ! -f "$go_archive" ]]; then
  curl -fL "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" -o "$go_archive"
fi
printf '%s  %s\n' "$GO_SHA256" "$go_archive" | sha256sum -c -

rm -rf "$CACHE_DIR/go.new"
mkdir -p "$CACHE_DIR/go.new"
tar -xzf "$go_archive" -C "$CACHE_DIR/go.new" --strip-components=1
rm -rf "$CACHE_DIR/go"
mv "$CACHE_DIR/go.new" "$CACHE_DIR/go"

mediamtx_archive="$CACHE_DIR/mediamtx_v${MEDIAMTX_VERSION}_linux_amd64.tar.gz"
if [[ ! -f "$mediamtx_archive" ]]; then
  curl -fL "https://github.com/bluenviron/mediamtx/releases/download/v${MEDIAMTX_VERSION}/mediamtx_v${MEDIAMTX_VERSION}_linux_amd64.tar.gz" -o "$mediamtx_archive"
fi
printf '%s  %s\n' "$MEDIAMTX_SHA256" "$mediamtx_archive" | sha256sum -c -
tar -xzf "$mediamtx_archive" -C "$BIN_DIR" mediamtx

source_dir="$CACHE_DIR/osmo-live-src"
if [[ ! -d "$source_dir/.git" ]]; then
  git clone https://github.com/KevinCowleys/osmo-live.git "$source_dir"
fi
git -C "$source_dir" fetch origin
git -C "$source_dir" checkout --detach "$OSMO_LIVE_COMMIT"

PATH="$CACHE_DIR/go/bin:$PATH" go -C "$source_dir" build -o "$BIN_DIR/osmo-live" .

"$CACHE_DIR/go/bin/go" version
"$BIN_DIR/mediamtx" --version
"$BIN_DIR/osmo-live" -h 2>&1 | head -n 2
echo "Installed tools under $BIN_DIR"
