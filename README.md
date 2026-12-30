# AvianVisitors Waveshare 7.3" E6 Color E-Ink Bird Frame

**Author:** Andy Reese  
**Upstream Base Project:** [Twarner491/AvianVisitors](https://github.com) & [BirdNET-Pi](https://github.com)

Standalone and two-Pi deployment scripts, hardware notes, systemd timers, and terminal diagnostics for running **AvianVisitors** on a **Waveshare 7.3-inch E6 Full-Color E-Paper Display (`800x480`)** powered by a **Raspberry Pi Zero 2 WH**.

## Hardware & Parts List
* **E-Ink Display & Solid Wood Frame:** Waveshare 7.3-inch E6 Full-Color E-Paper PhotoPainter (`800x480` resolution, 6-color Spectra E6 panel) — Amazon.
* **Single-Board Computer:** Raspberry Pi Zero 2 WH (pre-soldered 40-pin GPIO header) — **Vilros**.
* **USB Microphone:** Compact USB 2.0 omnidirectional plug-and-play microphone (`UAC 1.0 / HIDMediak`) — Amazon.
* **USB OTG Adapter:** Short Micro-USB male to USB-A female OTG host adapter cable — Amazon.
* **Storage & Power:** 32 GB Class 10 / A1 microSD card and 5V 2.5A Micro-USB power supply.

> **Hardware Wiring Note:** On the Raspberry Pi Zero 2 WH, the outer edge Micro-USB port labeled **`PWR IN`** has **no data pins**. Always plug your Micro-USB OTG adapter and USB microphone into the **inner Micro-USB port labeled `USB`** (closest to Mini-HDMI).

## Starting From Upstream AvianVisitors
1. Flash Raspberry Pi OS Lite (64-bit) using Raspberry Pi Imager (configure hostname, `bird` user, SSH, and 2.4 GHz Wi-Fi).
2. Install **BirdNET-Pi** and clone **AvianVisitors** into `/home/bird/AvianVisitors`.
3. Install the scripts and systemd units from this repository:
   ```bash
   sudo cp tools/* /usr/local/bin/ && sudo chmod +x /usr/local/bin/{birdstatus,birdnetstat,ttydisplay,flash_static_image.sh,auto_update.sh}
   sudo cp systemd/*.service systemd/*.timer /etc/systemd/system/
   sudo mkdir -p /etc/systemd/system/birdnet_recording.service.d
   sudo cp systemd/birdnet_recording.service.d/auto-card.conf /etc/systemd/system/birdnet_recording.service.d/
   sudo systemctl daemon-reload && sudo systemctl enable --now avian-frame.timer avian-update.timer
   ```

## Operating Modes (3-Tier Automatic Cascade)
By default (`auto`), `frame/refresh.sh` checks sources in priority order every 20 minutes:
1. **Tier 1 — Remote Station (`two-pi`):** If `http://birdnet.local` responds, pauses local BirdNET services to save RAM and renders from your network's primary BirdNET-Pi station.
2. **Tier 2 — Local USB Microphone (`single-pi`):** If `birdnet.local` is unreachable and a USB microphone is attached, starts local capture/analysis (`http://localhost`).
3. **Tier 3 — Regional Fallback (`birdweather`):** If neither is available, pulls nearby detections from BirdWeather using your configured ZIP code.

Switch or override modes anytime with `frame/toggle_single_or_two_pi.sh {auto|single-pi|two-pi|status} [ZIP_CODE]`.

## Audio, Wi-Fi & Placement Tuning
* **USB Mic Gain Calibration (`35%`):** High-sensitivity `HIDMediak` USB capsules clip (`RMS > 0.50`) at 85%+ gain. Set `'Mic'` capture gain to `35%` (`~7.5dB`) and use `systemd/birdnet_recording.service.d/auto-card.conf` (`Restart=always`, `RestartSec=5`) to auto-detect the ALSA card index and recover from USB power dips.
* **Disable PulseAudio Hijacking:** Mask `pulseaudio.socket` and `pulseaudio.service` under the `bird` user so `arecord` keeps exclusive access to `/dev/snd/pcmC*`.
* **Detection Threshold (`CONFIDENCE=0.50`):** For microphones mounted outdoors under a deck or indoors near a window, set `CONFIDENCE=0.50` in `/home/bird/BirdNET-Pi/birdnet.conf`.
* **Wi-Fi Router Compatibility (TP-Link / Wi-Fi 6/7):** The Raspberry Pi Zero 2 WH only supports **2.4 GHz** Wi-Fi and can fail authentication (`Authentication timed out`) on `WPA2/WPA3` transition-mode networks or when `wifi.powersave` is enabled. Disable power saving (`wifi.powersave = 2` in NetworkManager) and connect to a dedicated **2.4 GHz WPA2-PSK `IoT Network`**.

## Terminal Tools
* **`birdstatus`:** Displays uptime, configured ZIP/coordinates, Raspberry Pi Connect status, Wi-Fi signal, CPU temp/throttling, disk usage, USB mic gain/PID, and a table of active birds (supporting both local `birds.db` and `BirdWeather` fallback; pass `--today` for full-day stats).
* **`birdnetstat`:** Station health, services, capture PID, and full daily species table for standalone BirdNET-Pi servers.
* **`ttydisplay`:** Renders `/home/bird/AvianVisitors/frame/collage.png` in 24-bit RGB Unicode half-blocks inside an SSH or Raspberry Pi Connect shell.
* **`flash_static_image.sh`:** Pushes a custom static image (such as a holiday greeting) onto the e-ink display while pausing automatic refreshes.
* **`auto_update.sh`:** Runs weekly via `avian-update.timer` to pull new seasonal artwork and bugfixes from your GitHub repository with automatic rollback if syntax checks fail.
