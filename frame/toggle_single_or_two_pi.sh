#!/usr/bin/env bash
# Author: Andy Reese
# Description: Sets AvianVisitors frame mode (auto, single-pi, or two-pi)
#              and updates the regional BirdWeather fallback ZIP code.
set -euo pipefail

FRAME_DIR="/home/bird/AvianVisitors/frame"
REFRESH_SH="$FRAME_DIR/refresh.sh"
MODE_FILE="$FRAME_DIR/.frame_mode"
CMD="${1:-status}"
ZIP_CODE="${2:-}"

update_zip() {
  [ -n "$ZIP_CODE" ] && sed -i "s|^BW_VAL=.*|BW_VAL=\"${ZIP_CODE}\"|" "$REFRESH_SH"
}

case "$CMD" in
  auto)
    echo "auto" > "$MODE_FILE"
    update_zip
    echo "Frame mode set to AUTO (birdnet.local -> local USB mic -> BirdWeather)"
    ;;
  single-pi)
    echo "single-pi" > "$MODE_FILE"
    sudo systemctl enable --now caddy php8.4-fpm birdnet_recording.service birdnet_analysis.service
    update_zip
    echo "Frame mode forced to SINGLE-PI ALL-IN-ONE"
    ;;
  two-pi)
    echo "two-pi" > "$MODE_FILE"
    sudo systemctl disable --now birdnet_recording.service birdnet_analysis.service 2>/dev/null || true
    update_zip
    echo "Frame mode forced to TWO-PI CLIENT (http://birdnet.local)"
    ;;
  status)
    CUR_MODE="auto"
    [ -f "$MODE_FILE" ] && CUR_MODE=$(tr -d '[:space:]' < "$MODE_FILE")
    echo "Configured Mode : ${CUR_MODE^^}"
    [ -f "$FRAME_DIR/.bird_source" ] && echo "Active Source   : $(tr '[:lower:]' '[:upper:]' < "$FRAME_DIR/.bird_source")"
    grep -E "^(BW_FLAG|BW_VAL)=" "$REFRESH_SH" || true
    ;;
  *)
    echo "Usage: $0 {auto|single-pi|two-pi|status} [ZIP_CODE]"
    exit 1
    ;;
esac
