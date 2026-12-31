#!/usr/bin/env python3
# Modified by: Andy Reese
import sys
import os
import time
from datetime import datetime
from PIL import Image, ImageDraw, ImageFont, ImageChops, ImageEnhance
import smbus
import RPi.GPIO as GPIO

sys.path.append('/usr/local/lib/python3.13/dist-packages/epaper/e-Paper/RaspberryPi_JetsonNano/python/lib')
from waveshare_epd import epd7in3e

def get_battery_voltage():
    try:
        bus = smbus.SMBus(1)
        address = 0x48
        raw_data = bus.read_word_data(address, 0x00)
        voltage = ((raw_data & 0xFF) << 8 | (raw_data >> 8)) * 0.002
        percentage = min(100, max(0, int((voltage - 3.4) / (4.2 - 3.4) * 100)))
        return f"Battery: {percentage}% ({voltage:.2f}V)"
    except Exception:
        return "Power: External (USB-C)"

def tighten_layout(img, target_w, target_h):
    """Trim outer margins and collapse empty vertical gap between title and birds."""
    bg_color = img.getpixel((0, 0))
    bg = Image.new("RGB", img.size, bg_color)
    diff = ImageChops.difference(img, bg).point(lambda p: 255 if p > 18 else 0)
    bbox = diff.getbbox()
    if not bbox:
        return img.resize((target_w, target_h), Image.Resampling.LANCZOS)

    pad = 14
    x0, y0, x1, y1 = bbox
    cropped = img.crop((
        max(0, x0 - pad),
        max(0, y0 - pad),
        min(img.width, x1 + pad),
        min(img.height, y1 + pad),
    ))

    c_bg = Image.new("RGB", cropped.size, bg_color)
    c_diff = ImageChops.difference(cropped, c_bg).point(lambda p: 255 if p > 18 else 0).convert("L")
    w, h = cropped.size
    header_end = 0
    birds_start = 0
    in_header = False

    for y in range(h):
        row_has_ink = c_diff.crop((0, y, w, y + 1)).getbbox() is not None
        if not in_header and row_has_ink:
            in_header = True
        elif in_header and not row_has_ink and header_end == 0:
            header_end = y
        elif header_end > 0 and row_has_ink:
            birds_start = y
            break

    if header_end > 0 and (birds_start - header_end) > 16:
        header_band = cropped.crop((0, 0, w, header_end + 8))
        birds_band = cropped.crop((0, max(0, birds_start - 8), w, h))
        stitched = Image.new("RGB", (w, header_band.height + birds_band.height), bg_color)
        stitched.paste(header_band, (0, 0))
        stitched.paste(birds_band, (0, header_band.height))
        cropped = stitched

    return cropped.resize((target_w, target_h), Image.Resampling.LANCZOS)

def main():
    try:
        GPIO.setmode(GPIO.BCM)
        GPIO.setwarnings(False)
        GPIO.setup(27, GPIO.OUT)
        GPIO.output(27, GPIO.HIGH)
        time.sleep(0.5)

        epd = epd7in3e.EPD()
        epd.RST_PIN = 22
        epd.DC_PIN = 6
        epd.CS_PIN = 13
        epd.BUSY_PIN = 19
        epd.init()

        width, height = epd.width, epd.height
        img_path = "/home/bird/AvianVisitors/frame/collage.png"

        if os.path.exists(img_path):
            raw_image = Image.open(img_path).convert("RGB")
            image = tighten_layout(raw_image, width, height)
        else:
            image = Image.new("RGB", (width, height), (245, 245, 245))

        # Snap off-white paper to pure white first so background has zero dithering dots
        px = image.load()
        for y in range(image.height):
            for x in range(image.width):
                r, g, b = px[x, y]
                if r > 205 and g > 200 and b > 190:
                    px[x, y] = (255, 255, 255)

        image = ImageEnhance.Color(image).enhance(1.85)
        image = ImageEnhance.Contrast(image).enhance(1.2)

        draw = ImageDraw.Draw(image)
        try:
            font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 14)
        except IOError:
            font = ImageFont.load_default()

        battery_text = get_battery_voltage()
        draw.rectangle([(620, 10), (790, 32)], fill=(255, 255, 255))
        draw.text((630, 13), battery_text, fill=(0, 0, 0), font=font)

        mtime = os.path.getmtime(img_path) if os.path.exists(img_path) else time.time()
        ts_text = "Refreshed: " + datetime.fromtimestamp(mtime).strftime("%b %-d, %-I:%M %p")
        tw = int(draw.textlength(ts_text, font=font))
        draw.rectangle([(790 - tw - 18, 448), (790, 470)], fill=(255, 255, 255))
        draw.text((790 - tw - 9, 451), ts_text, fill=(0, 0, 0), font=font)

        src_file = "/home/bird/AvianVisitors/frame/.bird_source"
        src_mode = open(src_file).read().strip() if os.path.exists(src_file) else "local"
        if src_mode == "birdweather":
            src_text = "Source: BirdWeather (Local Offline)"
            sw = int(draw.textlength(src_text, font=font))
            draw.rectangle([(10, 448), (10 + sw + 18, 470)], fill=(255, 255, 255))
            draw.text((19, 451), src_text, fill=(0, 0, 0), font=font)

        image = image.rotate(180)
        epd.display(epd.getbuffer(image))
        epd.sleep()
        GPIO.output(27, GPIO.LOW)
    finally:
        GPIO.cleanup()

if __name__ == "__main__":
    main()
