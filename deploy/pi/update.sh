#!/usr/bin/env bash
# Installs the latest Cam's Candle release from GitHub: download, verify the
# checksum, unpack into releases/<version>, refresh the systemd units, switch
# the `current` symlink atomically, restart, and prune old releases.
#
#   sudo ./update.sh           # install the latest release if it's new
#   sudo ./update.sh --force   # reinstall even if already current
set -euo pipefail

REPO="${CANDLE_REPO:-jrwinget/cams-candle}"
ROOT="${CANDLE_ROOT:-/opt/cams-candle}"
ASSET="cams-candle-arm64.tar.gz"
BASE_URL="${CANDLE_BASE_URL:-https://github.com/${REPO}/releases/latest/download}"
KEEP=2  # current + one previous, for rollback

log() { echo "cams-candle-update: $*"; }

[[ $EUID -eq 0 ]] || { log "must run as root"; exit 1; }

# raspi-config's read-only overlay: newer releases use overlayroot=tmpfs,
# older ones boot=overlay. Writes would land in RAM and vanish on reboot.
if grep -qwE "overlayroot=tmpfs|boot=overlay" /proc/cmdline; then
  log "root filesystem is a read-only overlay; changes would be lost on reboot."
  log "disable the overlay (raspi-config > Performance > Overlay File System) to update."
  exit 0
fi

mkdir -p "$ROOT/releases"
# Work on the SD card, not /tmp (which may be RAM-backed on a 512 MB Pi).
work="$(mktemp -d -p "$ROOT" .incoming.XXXXXX)"
trap 'rm -rf "$work"' EXIT
cd "$work"

log "downloading ${BASE_URL}/${ASSET}"
curl -fsSL --retry 3 -o "$ASSET" "${BASE_URL}/${ASSET}"
curl -fsSL --retry 3 -o "${ASSET}.sha256" "${BASE_URL}/${ASSET}.sha256"
sha256sum --check --strict "${ASSET}.sha256"

mkdir bundle
tar -xzf "$ASSET" -C bundle --no-same-owner
version="$(cat bundle/VERSION)"
[[ "$version" =~ ^[A-Za-z0-9._-]+$ ]] || { log "bad VERSION '$version'"; exit 1; }
target="$ROOT/releases/$version"

if [[ "$(readlink -f "$ROOT/current" || true)" == "$target" && "${1:-}" != "--force" ]]; then
  log "already running $version"
  exit 0
fi

rm -rf "$target"
mv bundle "$target"
chmod -R a+rX "$target"
touch "$target"  # install time, used to pick which releases to prune

install -m 0644 "$target"/deploy/pi/systemd/* /etc/systemd/system/
systemctl daemon-reload

ln -sfn "releases/$version" "$ROOT/current.tmp"
mv -T "$ROOT/current.tmp" "$ROOT/current"
log "switched to $version"

# Restarting the app also restarts the kiosk (it Requires= the app).
systemctl try-restart candle-app.service

cd "$ROOT/releases"
ls -1t | { grep -vxF "$version" || true; } | tail -n +"$KEEP" | xargs -r rm -rf --
log "done"
