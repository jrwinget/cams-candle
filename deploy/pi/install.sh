#!/usr/bin/env bash
# One-time setup of a Raspberry Pi (Zero 2 W, Raspberry Pi OS Lite 64-bit,
# trixie) as a Cam's Candle frame. Safe to re-run.
#
#   curl -fsSLO https://raw.githubusercontent.com/jrwinget/cams-candle/main/deploy/pi/install.sh
#   less install.sh && sudo bash install.sh
set -euo pipefail

REPO="${CANDLE_REPO:-jrwinget/cams-candle}"
log() { echo "cams-candle-install: $*"; }

[[ $EUID -eq 0 ]] || { log "must run as root"; exit 1; }
[[ "$(uname -m)" == "aarch64" ]] || { log "needs 64-bit Raspberry Pi OS (aarch64)"; exit 1; }
. /etc/os-release
[[ "${VERSION_CODENAME:-}" == "trixie" ]] ||
  log "warning: built for Debian trixie; this is '${VERSION_CODENAME:-?}', the R library may not load"

log "installing packages"
apt-get update
# libgles2 etc.: WebKit renders with OpenGL ES; without it the web process
# crashes in a loop ("Couldn't open libGLESv2.so.2").
apt-get install --yes --no-install-recommends r-base-core cog curl ca-certificates \
  libgles2 libegl-mesa0 libgl1-mesa-dri libgbm1

log "creating users"
id candle &>/dev/null ||
  useradd --system --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin candle
id kiosk &>/dev/null ||
  useradd --system --create-home --home-dir /var/lib/candle-kiosk --shell /usr/sbin/nologin kiosk
usermod -aG video,render,input kiosk

log "installing the latest release"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "$here/update.sh" ]]; then
  bash "$here/update.sh" --force
else
  tmp="$(mktemp)"
  curl -fsSL -o "$tmp" "https://raw.githubusercontent.com/${REPO}/main/deploy/pi/update.sh"
  CANDLE_REPO="$REPO" bash "$tmp" --force
  rm -f "$tmp"
fi

log "enabling services"
systemctl disable --now getty@tty1.service || true
systemctl enable --now candle-app.service candle-kiosk.service cams-candle-update.timer

log "done. Logs: journalctl -u candle-app -u candle-kiosk -f"
