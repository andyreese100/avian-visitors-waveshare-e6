# Cloning & Customizing Multiple Gift Frames (Windows + WSL)

**Author:** Andy Reese

## 1. Master Image & Partition Expansion
1. Capture a golden `.img` backup from your working microSD card using Win32DiskImager or `dd`.
2. Flash the `.img` onto each target 32 GB microSD card.
3. Attach the SD card reader to WSL via `usbipd-win` and expand the `ext4` root partition (`growpart /dev/sdX 2 && resize2fs /dev/sdX2`).

## 2. Per-Frame Customization Checklist
Before gifting each frame, update the following values on the mounted root filesystem:
* **Hostname:** Update `/etc/hostname` and `/etc/hosts` (e.g., `birdpic-frame-2`).
* **Recipient Wi-Fi:** Add a NetworkManager profile in `/etc/NetworkManager/system-connections/<SSID>.nmconnection` (`chmod 600`, `chown root:root`) using exact case-sensitive SSID capitalization and 2.4 GHz support (Pi Zero 2 WH does not support 5 GHz Wi-Fi).
* **Geographic Location:** Update `LATITUDE` and `LONGITUDE` in `/home/bird/BirdNET-Pi/birdnet.conf` and `BW_VAL="<RECIPIENT_ZIP>"` in `/home/bird/AvianVisitors/frame/refresh.sh`.
* **Raspberry Pi Connect:** On first boot of each new Pi board, run `rpi-connect signin` so each board registers with its own unique hardware serial number.

* **Operating Mode:** Run `/home/bird/AvianVisitors/frame/toggle_single_or_two_pi.sh auto <RECIPIENT_ZIP>` so the frame automatically uses `birdnet.local` when at home and falls back to its local USB mic or regional BirdWeather when gifted.
