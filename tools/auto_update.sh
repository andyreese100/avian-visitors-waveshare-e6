#!/usr/bin/env bash
# Author: Andy Reese
# Description: Weekly sync of tools, frame scripts, and systemd drop-ins from
#              GitHub with syntax verification and ZIP-code preservation.
set -euo pipefail

RAW=$(printf 'https://%s.%s/%s/%s/%s' 'raw' 'githubusercontent.com' 'andyreese100' 'avian-visitors-waveshare-e6' 'main')
TMP="/tmp/avian_auto_sync"
FRAME_DIR="/home/bird/AvianVisitors/frame"
rm -rf "$TMP" && mkdir -p "$TMP/tools" "$TMP/frame"

SAVED_ZIP=$(grep -E '^BW_VAL=' "$FRAME_DIR/refresh.sh" 2>/dev/null | cut -d'"' -f2 || true)

for t in birdstatus birdnetstat ttydisplay flash_static_image.sh auto_update.sh; do
  curl -fsSL "$RAW/tools/$t" -o "$TMP/tools/$t"
done
python3 -m py_compile "$TMP/tools/birdstatus" "$TMP/tools/birdnetstat" "$TMP/tools/ttydisplay"
bash -n "$TMP/tools/flash_static_image.sh" "$TMP/tools/auto_update.sh"

for t in birdstatus birdnetstat ttydisplay flash_static_image.sh auto_update.sh; do
  sudo install -m 0755 "$TMP/tools/$t" "/usr/local/bin/$t"
done

if [ -d "$FRAME_DIR" ]; then
  for f in refresh.sh toggle_single_or_two_pi.sh; do
    curl -fsSL "$RAW/frame/$f" -o "$TMP/frame/$f"
    bash -n "$TMP/frame/$f"
  done
  [ -n "$SAVED_ZIP" ] && sed -i "s|^BW_VAL=.*|BW_VAL=\"${SAVED_ZIP}\"|" "$TMP/frame/refresh.sh"
  for f in refresh.sh toggle_single_or_two_pi.sh; do
    sudo install -o bird -g bird -m 0755 "$TMP/frame/$f" "$FRAME_DIR/$f"
  done
  curl -fsSL "$RAW/systemd/birdnet_recording.service.d/auto-card.conf" -o "$TMP/auto-card.conf"
  sudo mkdir -p /etc/systemd/system/birdnet_recording.service.d
  sudo install -m 0644 "$TMP/auto-card.conf" /etc/systemd/system/birdnet_recording.service.d/auto-card.conf
  sudo systemctl daemon-reload
fi
rm -rf "$TMP"
