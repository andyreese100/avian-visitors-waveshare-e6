# AvianVisitors Waveshare 7.3" E6 Color E-Ink Bird Frame

**Author:** Andy Reese  
**Upstream Base Project:** [Twarner491/AvianVisitors](https://github.com) & [BirdNET-Pi](https://github.com)

Standalone and two-Pi deployment scripts, hardware notes, systemd timers, and terminal diagnostics for running **AvianVisitors** on a **Waveshare 7.3-inch E6 Full-Color E-Paper Display (`800x480`)** powered by a **Raspberry Pi Zero 2 WH**.

## Hardware & Parts List
* **E-Ink Display & Solid Wood Frame:** Waveshare 7.3-inch E6 Full-Color E-Paper PhotoPainter (`800x480` resolution, 6-color Spectra E6 panel) â€” Amazon.
* **Single-Board Computer:** Raspberry Pi Zero 2 WI (pre-soldered 40-pin GPIO header) â€” **Vilros**.
* **USB Microphone:** Compact USB 2.0 omnidirectional plug-and-play microphone (`UAC 1.0 / HIDMediak`) â€” Amazon.
* **USB OTG Adapter:** Short Micro-USB male to USB-A female OTG host adapter cable â€” Amazon.
* **Storage & Power:** 32 GB Class 10 / A1 microSD card and 5V 2.5A Micro-USB power supply.

> **Hardware Wiring Note:** On the Raspberry Pi Zero 2 WH, the outer edge Micro-USB port labeled **`PWR IN`** has **no data pins**. Always plug your Micro-USB OTG adapter and USB microphone into the **inner Micro-USB port labeled `USB`** (closest to Mini-HDMI).

## Starting From Upstream AvianVisitors
1. Flash Raspberry Pi OS Lite (64-bit) using Raspberry Pi Imager (configure hostname, `bird` user, SSH, and 2.4 GHz Wi-Fi).
2. Install **BirdNET-Pi** and clone **AvianVisitors** into `/home/bird/AvianVisitors`.
3. Install the scripts and systemd units from this repository:
   ```bash
   sudo cp tools/* /usr/local/bin/ && sudo chmod +x /usr/local/bin/{birdstatus,ttydisplay,flash_static_image.sh,auto_update.sh}
   sudo cp systemd/*.service systemd/*.timer /etc/systemd/system/
   sudo mkdir -p /etc/systemd/system/birdnet_recording.service.d
   sudo cp systemd/birdnet_recording.service.d/auto-card.conf /etc/systemd/system/birdnet_recording.service.d/
   sudo systemctl daemon-reload && sudo systemctl enable --now avian-frame.timer avian-update.timer
   ```

## Audio, Wi-Fi & Placement Tuning
* **USB Mic Gain Calibration (`35%`)¢¢¢†–v‚×6Vç6—F—f—G’„”DÖVF–¶U4"67VÆW26Æ—†$Õ2âãS’BƒRR²v–ââ6WBrtÖ–2rr6GW&Rv–âFò3RV†ãrãVF&’æBW6R7—7FVÖBö&—&FæWE÷&V6÷&F–ærç6W'f–6RæBöWFòÖ6&Bæ6öæf†&W7F'CÖÇv—6Â&W7F'E6V3ÓV’FòWFòÖFWFV7BF†RÅ46&B–æFW‚æB&V6÷fW"g&öÒU4"÷vW"F—2à¢¢¢¤F—6&ÆRVÇ6TVF–ò†–¦6¶–æs¢¢¢Ö6²VÇ6VVF–òç6ö6¶WFæBVÇ6VVF–òç6W'f–6VVæFW"F†R&—&FW6W"6ò&V6÷&FW6W2öFWb÷6æB÷6Ô2¦W†6ÇW6—fVÇ’à¢¢¢¤FWFV7F–öâF‡&W6†öÆB†4ôäd”DTàôSÓãS“¢¢¢f÷"Ö–7&÷†öæW2÷WFFö÷'2VæFW"FV6²÷"–æFö÷'2æV"v–æF÷rÂ6WB4ôäd”DTàôSÓãS–âö†öÖRö&—&Bô&—&DäUBÕ’ö&—&FæWBæ6öæfà¢¢¢¥v’Ôf’&÷WFW"6ö×F–&–Æ—G’…EÔÆ–æ²òv’Ôf’bór“¢¢¢F†R&7&W''’’¦W&ò"t‚öæÇ’7W÷'G2¢£"ãBt‡¢¢¢v’Ôf’æB6âf–ÂWF†VçF–6F–öâ†WF†VçF–6F–öâF–ÖVB÷WF’öâu"õu6G&ç6—F–öâÖÖöFRæWGv÷&·2÷"v†Vâv–f’ç÷vW'6fV—2Væ&ÆVBâF—6&ÆR÷vW"6f–ær†v–f’ç÷vW'6fRÒ&–âæWGv÷&´ÖævW"’æB6öææV7BFòFVF–6FVB¢£"ãBt‡¢u"Õ4²–õBæWGv÷&¶¢¢à ¢22FW&Ö–æÂFööÇ0¢¢¢¦&—&G7FGW6¢£¢F—7Æ—2WF–ÖRÂ6öæf–wW&VB¤•ö6ö÷&F–æFW2Â&7&W''’’6öææV7B7FGW2Âv’Ôf’6–væÂÂ5RFV×÷F‡&÷GFÆ–ærÂF—6²W6vRÂU4"Ö–2v–âõ”BÂæBF&ÆRöb7F—fR&—&G2†Æö6Â&—&G2æF&b&—&EvVF†W&’à¢¢¢¦GG–F—7Æ–¢£¢&VæFW'2ö†öÖRö&—&Bôf–åf—6—F÷'2ög&ÖRö6öÆÆvRçæv–â#BÖ&—B$t"Væ–6öFR†ÆbÖ&Æö6·2–ç6–FRâ54‚÷"&7&W''’’6öææV7B6†VÆÂà¢¢¢¦fÆ6…÷7FF–5ö–ÖvRç6†¢£¢W6†W27W7FöÒ7FF–2–ÖvRöçFòF†RRÖ–æ²F—7Æ’v†–ÆRW6–ærWFöÖF–2&Vg&W6†W2à¢¢¢¦WFõ÷WFFRç6†¢£¢'Vç2vVV¶Ç’f–f–â×WFFRçF–ÖW&FòVÆÂæWr6V6öæÂ'Gv÷&²æB'Vvf—†W2g&öÒ–÷W"v—D‡V"&W÷6—F÷'’v—F‚WFöÖF–2&öÆÆ&6²–b7–çF‚6†V6·2f–Âà 
## Audio, Wi-Fi & Placement Tuning
* **USB Mic Gain Calibration (`35%`)¢¢¢†–v‚×6Vç6—F—f—G’„”DÖVF–¶U4"67VÆW26Æ—†$Õ2âãS’BƒRR²v–ââ6WBrtÖ–2rr6GW&Rv–âFò3RV†ãrãVF&’æBW6R7—7FVÖBö&—&FæWE÷&V6÷&F–ærç6W'f–6RæBöWFòÖ6&Bæ6öæf†&W7F'CÖÇv—6Â&W7F'E6V3ÓV’FòWFòÖFWFV7BF†RÅ46&B–æFW‚æB&V6÷fW"g&öÒU4"÷vW"F—2à¢¢¢¤F—6&ÆRVÇ6TVF–ò†–¦6¶–æs¢¢¢Ö6²VÇ6VVF–òç6ö6¶WFæBVÇ6VVF–òç6W'f–6VVæFW"F†R&—&FW6W"6ò&V6÷&FW6W2öFWb÷6æB÷6Ô2¦W†6ÇW6—fVÇ’à
## Audio, Wi-Fi & Placement Tuning
* **USB Mic Gain Calibration (`35%`):** High-sensitivity `HIDMediak` USB capsules clip (`RMS > 0.50`) at 85%+ gain. Set `'Mic'` capture gain to `35%` (`~7.5dB`) and use `systemd/birdnet_recording.service.d/auto-card.conf` (`Restart=always`, `RestartSec=5`) to auto-detect the ALSA card index and recover from USB power dips.
* **Disable PulseAudio Hijacking:** Mask `pulseaudio.socket` and `pulseaudio.service` under the `bird` user so `arecord` keeps exclusive access to `/dev/snd/pcmC*`.
* **Detection Threshold (`CONFIDENCE=0.50`):** For microphones mounted outdoors under a deck or indoors near a window, set `CONFIDENCE=0.50` in `/home/bird/BirdNET-Pi/birdnet.conf`.
* **Wi-Fi Router Compatibility (TP-Link / Wi-Fi 6/7):** The Raspberry Pi Zero 2 WH only supports **2.4 GHz** Wi-Fi and can fail authentication (`Authentication timed out`) on `WPA2/WPA3` transition-mode networks or when `wifi.powersave` is enabled. Disable power saving (`wifi.powersave = 2` in NetworkManager) and connect to a dedicated **2.4 GHz WPA2-PSK `IoT Network`**.

## Terminal Tools
* **`birdstatus`:** Displays uptime, configured ZIP/coordinates, Raspberry Pi Connect status, Wi-Fi signal, CPU temp/throttling, disk usage, USB mic gain/PID, and a table of active birds (supporting both local `birds.db` and `BirdWeather` fallback).
* **`ttydisplay`:** Renders `/home/bird/AvianVisitors/frame/collage.png` in 24-bit RGB Unicode half-blocks inside an SSH or Raspberry Pi Connect shell.
* **`flash_static_image.sh`:** Pushes a custom static image (such as a holiday greeting) onto the e-ink display while pausing automatic refreshes.
* **`auto_update.sh`:** Runs weekly via `avian-update.timer` to pull new seasonal artwork and bugfixes from your GitHub repository with automatic rollback if syntax checks fail.
