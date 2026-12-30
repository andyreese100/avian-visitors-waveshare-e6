#!/usr/bin/env bash
# Author: Andy Reese
# Description: Silently pulls tested updates from your repo with automatic rollback.
set -euo pipefail

cd /home/bird/AvianVisitors
[ -d .git ] || exit 0

PREV_SHA=$(git rev-parse HEAD)
git fetch origin main --quiet || exit 0
NEW_SHA=$(git rev-parse origin/main)
[ "$PREV_SHA" = "$NEW_SHA" ] && exit 0

git reset --hard "$NEW_SHA" --quiet

if ! bash -n frame/refresh.sh || ! python3 -m py_compile frame/shoot.py frame/main.py; then
  git reset --hard "$PREV_SHA" --quiet
  exit 1
fi

for t in birdstatus ttydisplay; do
  [ -f "tools/$t" ] && sudo cp "tools/$t" "/usr/local/bin/$t" && sudo chmod +x "/usr/local/bin/$t"
done
if [ -f systemd/birdnet_recording.service.d/auto-card.conf ]; then
  sudo cp systemd/birdnet_recording.service.d/auto-card.conf /etc/systemd/system/birdnet_recording.service.d/
  sudo systemctl daemon-reload
fi
