#!/usr/bin/env bash
# Author: Andy Reese
# Description: Pushes a custom static image (e.g., holiday greeting) onto the
#              Waveshare 7.3" E6 e-ink display without triggering auto-refresh.
set -euo pipefail

IMG_IN="${1:-}"
if [ -z "$IMG_IN" ] || [ ! -f "$IMG_IN" ]; then
  echo "Usage: $0 /path/to/image.png"
  exit 1
fi

sudo systemctl stop avian-frame.timer avian-frame.service 2>/dev/null || true
python3 -c "from PIL import Image; Image.open('$IMG_IN').convert('RGB').resize((800, 480)).save('/home/bird/AvianVisitors/frame/collage.png')"
/usr/bin/python3 -u /home/bird/AvianVisitors/frame/main.py
echo "Static image flashed. Run 'sudo systemctl start avian-frame.timer' before shutdown to resume automatic updates."
