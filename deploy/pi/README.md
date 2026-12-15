# Running Cam's Candle on a Raspberry Pi Zero 2 W

The Pi runs the real Shiny app headless on `127.0.0.1:3838`. WPE WebKit
(`cog`) draws it full screen, directly on the display (no desktop). Each
GitHub Release ships the app plus an arm64 R package library built in CI
against the same Debian/R as Raspberry Pi OS, so nothing compiles on the Pi.

```
GitHub tag v* ─▶ CI: test ─▶ build (arm64, Debian trixie) ─▶ Release asset
                                                               │
Pi: cams-candle-update.timer (daily) ─▶ update.sh ◀────────────┘
      /opt/cams-candle/current ─▶ candle-app (R/Shiny) ─▶ candle-kiosk (cog)
```

## 1. Flash the SD card

In Raspberry Pi Imager, choose **Raspberry Pi OS Lite (64-bit)**. Then, in OS
customisation:
- Set the hostname, user, Wi-Fi (2.4 GHz only on the Zero 2 W) and SSH.
- **Set the timezone.** The candle burns down by local date.

## 2. Boot config (on the SD card's boot partition)

`config.txt` (keep the existing `vc4-kms-v3d` line; these lines tune it):
```
dtoverlay=vc4-kms-v3d,cma-128
disable_overscan=1
dtoverlay=disable-bt
camera_auto_detect=0
```

`cmdline.txt` (append to the single existing line):
```
consoleblank=0 vt.global_cursor_default=0
```
If the display needs a forced mode, also append it there, for example
`video=HDMI-A-1:1024x600@60D`. Under KMS, the legacy `hdmi_*` settings are
ignored.

### Rotation and zoom

The kiosk rotates and zooms the page itself. The defaults are portrait
(`CANDLE_ROTATION=1`, i.e. 90° counter-clockwise) and 2× zoom, tuned for a
1024×600 panel mounted upright. To change them:
```sh
sudo systemctl edit candle-kiosk
# [Service]
# Environment=CANDLE_ROTATION=3 CANDLE_SCALE=1.5
```
Rotation uses 90° counter-clockwise steps: `0` is landscape, `1` and `3` are
the two portrait orientations, and `2` is upside down.

## 3. Install

```sh
curl -fsSLO https://raw.githubusercontent.com/jrwinget/cams-candle/main/deploy/pi/install.sh
less install.sh
sudo bash install.sh
```
This does the following:
- Installs `r-base-core`, `cog` and the OpenGL ES libraries WebKit renders
  with.
- Creates the `candle` (app) and `kiosk` (display) users.
- Pulls the latest release into `/opt/cams-candle/releases/<version>` and
  points `/opt/cams-candle/current` at it.
- Enables the app, the kiosk and a daily update timer.

The first start takes about 20–40 s, because R starts slowly on the Zero.

## Day to day

| Task | Command |
| --- | --- |
| Logs | `journalctl -u candle-app -u candle-kiosk -f` |
| Update now | `sudo systemctl start cams-candle-update` |
| Disable auto-update | `sudo systemctl disable --now cams-candle-update.timer` |
| Roll back | `cd /opt/cams-candle && ls releases` then `sudo ln -sfn releases/<prev> current && sudo systemctl restart candle-app` |

### Shipping a new version

From the repo, run `git tag v1.2.3 && git push origin v1.2.3`. CI runs the
tests, builds the bundle on a native arm64 runner and smoke-tests it. It
then publishes `cams-candle-arm64.tar.gz` and its `.sha256` file. The Pi
picks the release up at its next daily check. `update.sh` verifies the
checksum before switching.

## Optional: read-only root (protects the SD card from power cuts)

`sudo raspi-config` → Performance → Overlay File System → enable. All writes
then go to RAM and vanish on reboot, so `update.sh` refuses to run while the
overlay is on. Disable the overlay, update, and enable it again. Without
Wi-Fi at boot the clock can't sync. The app re-checks the date every hour,
so it corrects itself once the time syncs.

## Troubleshooting

- **Black screen:** run `journalctl -u candle-kiosk`. If cog picks the wrong
  DRM device, check `cog --help-platform-options` for the device option.
- **Fallback browser:** use `cage` with Chromium if cog misbehaves. Install
  them with `sudo apt install cage chromium`. Then set
  `ExecStart=/usr/bin/cage -- chromium --kiosk --ozone-platform=wayland http://127.0.0.1:3838/`
  in a drop-in (`sudo systemctl edit candle-kiosk`). Chromium uses roughly
  2–3× the memory of cog.
- **Stuttering flame:** the flame's `box-shadow`/`blur` animations repaint
  on the CPU. They can be reworked to animate only `transform`/`opacity`
  (not done yet; test on the device first).
- **Power:** use a 5 V / 2.5 A supply, and more if the screen is powered from
  the Pi. Brownouts corrupt SD cards. Fit a heatsink if the frame is closed.
