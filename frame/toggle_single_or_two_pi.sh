#!/usr/bin/env bash
# Author: Andy Reese
# Description: Switches an AvianVisitors frame between Single-Pi All-in-One mode
#              and Two-Pi Client mode, updating BirdWeather fallback ZIP code.
set -euo pipefail

REFRESH_SH="/home/bird/AvianVisitors/frame/refresh.sh"
MODE="${1:-status}"
ZIP_CODE="${2:-43000}"

case "$MODE" in
  single-pi)
    sudo systemctl enable --now caddy php8.4-fpm birdnet_recording.service birdnet_analysis.service
    sed -i "s|^BW_VAL=.*|BW_VAL=\"${ZIP_CODE}\"|" "$REFRESH_SH"
    echo "Switched to SINGLE-PI ALL-IN-ONE mode (Fallback ZIP: ${ZIP_CODE})"
    ;;
  two-pi)
    sudo systemctl disable --now birdnet_recording.service birdnet_analysis.service 2>/dev/null || true
    sed -i "s|^BW_VAL=.*|BW_VAL=\"${ZIP_CODE}\"|" "$REFRESH_SH"
    echo "Switched to TWO-PI CLIENT mode (Fallback ZIP: ${ZIP_CODE})"
    ;;
  status)
    if systemctl is-active --quiet birdnet_analysis.service; then
      echo "Current Mode: SINGLE-PI ALL-IN-ONE"
    else
      echo "Current Mode: TWO-PI CLIENT"
    fi
    grep -E "^(BW_FLAG|BW_VAL)=" "$REFRESH_SH" || true
    ;;
  *)
    echo "Usage: $0 {single-pi|two-pi|status} [ZIP_CODE]"
    exit 1
    ;;
esac
