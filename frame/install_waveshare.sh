#!/bin/bash
# Modified by: Andy Reese
set -e

echo "=== System Pre-requisites & Interface Configuration ==="
# Enable SPI and I2C hardware interfaces
sudo raspi-config nonint do_spi 0
sudo raspi-config nonint do_i2c 0

# Install critical python libraries and system utilities
sudo apt-get update
sudo apt-get install -y python3-pip python3-spidev python3-gpiozero python3-pil python3-smbus git

echo "=== Installing Waveshare Python Drivers ==="
# Clean clone and global install of the official Waveshare e-Paper driver library
rm -rf /tmp/waveshare-epd
git clone --depth 1 https://github.com /tmp/waveshare-epd
cd /tmp/waveshare-epd/RaspberryPi_JetsonNano/python
sudo python3 setup.py install
cd ~/AvianVisitors/frame

echo "=== Modifying Display Script for Waveshare 7.3\" E6 ==="
# Backup the default driver file if it exists
if [ -f main.py ]; then
    cp main.py main.py.bak
fi

# Overwrite main.py with the specialized Waveshare E6 logic
cat << 'MAIN_EOF' > main.py
#!/usr/bin/env python3
import sys
import os
import time
from PIL import Image, ImageDraw, ImageFont
import smbus
from waveshare_epd import epd7in3e

def get_battery_voltage():
    try:
        bus = smbus.SMBus(1)
        # Standard Waveshare photo frame ADC I2C address
        address = 0x48 
        raw_data = bus.read_word_data(address, 0x00)
        voltage = ((raw_data & 0xFF) << 8 | (raw_data >> 8)) * 0.002
        percentage = min(100, max(0, int((voltage - 3.4) / (4.2 - 3.4) * 100)))
        return f"Battery: {percentage}% ({voltage:.2f}V)"
    except Exception:
        return "Power: External (USB-C)"

def main():
    try:
        print("Initializing Waveshare 7.3inch E6 Panel...")
        epd = epd7in3e.EPD()
        epd.init()
        
        # 800x480 Dimensions
        width = epd.width
        height = epd.height
        
        # Look for the generated image file from Avian Visitors pipeline
        img_path = os.path.expanduser("~/AvianVisitors/frame/collage.png")
        if os.path.exists(img_path):
            image = Image.open(img_path).convert("RGB")
            # Enforce strict resizing to match screen target aspect ratio
            image = image.resize((width, height), Image.Resampling.LANCZOS)
        else:
            # Fallback canvas if pipeline image is missing
            image = Image.new("RGB", (width, height), white)
            
        # Inject our Battery Power Overlay
        draw = ImageDraw.Draw(image)
        try:
            font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 14)
        except IOError:
            font = ImageFont.load_default()
            
        battery_text = get_battery_voltage()
        # Draw background container box for visibility
        draw.rectangle([(620, 10), (790, 32)], fill=(255, 255, 255))
        draw.text((630, 13), battery_text, fill=(0, 0, 0), font=font)
        
        print("Sending buffer to E6 Display...")
        epd.display(epd.getbuffer(image))
        
        print("Going into deep sleep mode...")
        epd.sleep()
        
    except IOError as e:
        print(f"IOError encountered: {e}")
    except KeyboardInterrupt:
        print("Exiting...")
        epd7in3e.epdconfig.module_exit()
        exit()

if __name__ == "__main__":
    main()
MAIN_EOF

chmod +x main.py

echo "=== Creating Systemd Background Service ==="
# Automatically links the script execution to an automated startup runner
sudo cat << 'SERVICE_EOF' > /etc/systemd/system/avian-frame.service
[Unit]
Description=Avian Visitors Waveshare Frame Service
After=network.target

[Service]
Type=simple
User=pi
WorkingDirectory=/home/pi/AvianVisitors/frame
ExecStart=/usr/bin/python3 /home/pi/AvianVisitors/frame/main.py
Restart=on-failure
RestartSec=30

[Install]
WantedBy=multi-user.target
SERVICE_EOF

sudo systemctl daemon-reload
sudo systemctl enable avian-frame.service

echo "=== Installation Completed Successfully! ==="
