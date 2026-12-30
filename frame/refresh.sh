#!/usr/bin/env bash
# Author: Andy Reese
# Description: 3-tier e-ink frame refresh (auto: birdnet.local -> local USB mic -> BirdWeather)
#              with manual override support via toggle_single_or_two_pi.sh.
set -euo pipefail

export HOME="/home/bird"
export USER="bird"
export PYTHONUSERBASE="/home/bird/.local"
export PATH="/home/bird/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

FRAME_DIR="/home/bird/AvianVisitors/frame"
OUT_IMG="$FRAME_DIR/collage.png"
TMP_IMG="/tmp/collage_new.png"
SRC_FILE="$FRAME_DIR/.bird_source"
MODE_FILE="$FRAME_DIR/.frame_mode"
REMOTE_URL="http://birdnet.local"
BW_FLAG="--zip"
BW_VAL="43000"

MODE="auto"
[ -f "$MODE_FILE" ] && MODE=$(tr -d '[:space:]' < "$MODE_FILE")

USE_SOURCE=""
if [ "$MODE" = "two-pi" ]; then
  curl -4 -sf --max-time 8 "$REMOTE_URL/" > /dev/null && USE_SOURCE="two-pi" || USE_SOURCE="birdweather"
elif [ "$MODE" = "single-pi" ]; then
  USE_SOURCE="local"
else
  if curl -4 -sf --max-time 5 "$REMOTE_URL/" > /dev/null; then
    USE_SOURCE="two-pi"
  elif arecord -l 2>/dev/null | grep -qi "USB"; then
    USE_SOURCE="local"
  else
    USE_SOURCE="birdweather"
  fi
fi

if [ "$USE_SOURCE" = "local" ]; then
  sudo /usr/bin/systemctl start caddy php8.4-fpm birdnet_recording.service 2>/dev/null || true
  cleanup() { sudo /usr/bin/systemctl start birdnet_analysis.service 2>/dev/null || true; }
  trap cleanup EXIT
  sudo /usr/bin/systemctl stop birdnet_analysis.service 2>/dev/null || true

  if curl -4 -sf --max-time 15 http://localhost/ > /dev/null; then
    echo "local" > "$SRC_FILE"
    timeout -k 5 150s /usr/bin/python3 "$FRAME_DIR/shoot.py" --url http://localhost --out "$TMP_IMG" --title "birdnet - heard recently" --subtitle "" --window-hours 2 --bird-names --count-exp 0.75 --dsf 1
  else
    USE_SOURCE="birdweather"
  fi
  sudo /usr/bin/systemctl start birdnet_analysis.service 2>/dev/null || true
else
  sudo /usr/bin/systemctl stop birdnet_recording.service birdnet_analysis.service 2>/dev/null || true
fi

if [ "$USE_SOURCE" = "two-pi" ]; then
  echo "two-pi" > "$SRC_FILE"
  timeout -k 5 150s /usr/bin/python3 "$FRAME_DIR/shoot.py" --url "$REMOTE_URL" --out "$TMP_IMG" --title "birdnet - heard recently" --subtitle "" --window-hours 2 --bird-names --count-exp 0.75 --dsf 1
elif [ "$USE_SOURCE" = "birdweather" ]; then
  echo "birdweather" > "$SRC_FILE"
  timeout -k 5 150s /usr/bin/python3 "$FRAME_DIR/shoot.py" --bird-weather "$BW_FLAG" "$BW_VAL" --bw-days 1 --out "$TMP_IMG" --title "birdweather - nearby" --subtitle "" --bird-names --count-exp 0.75 --dsf 1
fi

if [ -s "$TMP_IMG" ]; then
  OLD_HASH=$(sha256sum "$OUT_IMG" 2>/dev/null | awk '{print $1}' || true)
  NEW_HASH=$(sha256sum "$TMP_IMG" | awk '{print $1}')
  if [ "$OLD_HASH" != "$NEW_HASH" ]; then
    mv "$TMP_IMG" "$OUT_IMG"
    /usr/bin/python3 -u "$FRAME_DIR/main.py"
  else
    rm -f "$TMP_IMG"
    echo "No change in bird collage; skipping e-ink flash."
  fi
fi
