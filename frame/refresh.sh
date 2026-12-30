#!/usr/bin/env bash
# Author: Andy Reese
# Description: Refreshes the Waveshare 7.3" E6 e-ink collage from local BirdNET-Pi
#              or falls back automatically to BirdWeather regional detections.
set -euo pipefail

export HOME="/home/bird"
export USER="bird"
export PYTHONUSERBASE="/home/bird/.local"
export PATH="/home/bird/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

FRAME_DIR="/home/bird/AvianVisitors/frame"
OUT_IMG="$FRAME_DIR/collage.png"
TMP_IMG="/tmp/collage_new.png"
SRC_FILE="$FRAME_DIR/.bird_source"
BW_FLAG="--zip"
BW_VAL="43000"

cleanup() {
  sudo /usr/bin/systemctl start birdnet_analysis.service 2>/dev/null || true
}
trap cleanup EXIT
sudo /usr/bin/systemctl stop birdnet_analysis.service 2>/dev/null || true

if curl -4 -sf --max-time 15 http://localhost/ > /dev/null && arecord -l 2>/dev/null | grep -qi "USB"; then
  echo "local" > "$SRC_FILE"
  timeout -k 5 150s /usr/bin/python3 "$FRAME_DIR/shoot.py" \
    --url http://localhost \
    --out "$TMP_IMG" \
    --title "birdnet - heard recently" \
    --subtitle "" \
    --window-hours 2 \
    --bird-names \
    --count-exp 0.75 \
    --dsf 1
else
  echo "birdweather" > "$SRC_FILE"
  timeout -k 5 150s /usr/bin/python3 "$FRAME_DIR/shoot.py" \
    --bird-weather \
    "$BW_FLAG" "$BW_VAL" \
    --bw-days 1 \
    --out "$TMP_IMG" \
    --title "birdweather - nearby" \
    --subtitle "" \
    --bird-names \
    --count-exp 0.75 \
    --dsf 1
fi

sudo /usr/bin/systemctl start birdnet_analysis.service 2>/dev/null || true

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
