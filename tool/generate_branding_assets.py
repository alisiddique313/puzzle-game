#!/usr/bin/env python3
"""Generate Puzzle Game icon, splash, and short WAV audio assets."""

from __future__ import annotations

import math
import struct
import wave
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
ICON_DIR = ASSETS / "icon"
SPLASH_DIR = ASSETS / "splash"
AUDIO_DIR = ASSETS / "audio"
ANDROID_DIR = ROOT / "tool" / "android"


def _font(size: int, bold: bool = True) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    candidates = [
        Path("C:/Windows/Fonts/arialbd.ttf" if bold else "C:/Windows/Fonts/arial.ttf"),
        Path("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"),
        Path("/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"),
    ]
    for path in candidates:
        if path.exists():
            return ImageFont.truetype(str(path), size=size)
    return ImageFont.load_default()


def _lerp(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))  # type: ignore[return-value]


def _vertical_gradient(size: tuple[int, int], top: tuple[int, int, int], bottom: tuple[int, int, int]) -> Image.Image:
    width, height = size
    image = Image.new("RGB", size)
    pixels = image.load()
    for y in range(height):
        color = _lerp(top, bottom, y / max(height - 1, 1))
        for x in range(width):
            pixels[x, y] = color
    return image


def _rounded_rect(draw: ImageDraw.ImageDraw, box: tuple[int, int, int, int], radius: int, fill) -> None:
    draw.rounded_rectangle(box, radius=radius, fill=fill)


def generate_icon() -> None:
    size = 1024
    image = _vertical_gradient((size, size), (16, 8, 42), (58, 14, 96)).convert("RGBA")
    overlay = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    draw.ellipse((-80, -120, 700, 560), fill=(128, 52, 230, 80))
    draw.ellipse((360, 520, 1180, 1180), fill=(70, 18, 140, 90))
    image = Image.alpha_composite(image, overlay)

    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)
    glow_draw.rounded_rectangle((188, 250, 836, 898), radius=120, fill=(255, 176, 48, 110))
    glow = glow.filter(ImageFilter.GaussianBlur(42))
    image = Image.alpha_composite(image, glow)

    tile = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    tile_draw = ImageDraw.Draw(tile)
    tile_draw.rounded_rectangle((214, 276, 810, 872), radius=108, fill=(232, 132, 18, 255))
    tile_draw.rounded_rectangle((230, 292, 794, 856), radius=96, fill=(255, 176, 46, 255))
    tile_draw.rounded_rectangle((248, 308, 776, 470), radius=70, fill=(255, 214, 110, 255))
    tile_draw.rounded_rectangle((248, 430, 776, 838), radius=70, fill=(255, 176, 46, 255))
    image = Image.alpha_composite(image, tile)

    crown = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    crown_draw = ImageDraw.Draw(crown)
    crown_draw.polygon(
        [(356, 250), (412, 138), (512, 214), (612, 138), (668, 250), (640, 286), (384, 286)],
        fill=(255, 220, 92, 255),
    )
    crown_draw.ellipse((392, 118, 432, 158), fill=(255, 236, 160, 255))
    crown_draw.ellipse((492, 96, 532, 136), fill=(255, 246, 196, 255))
    crown_draw.ellipse((592, 118, 632, 158), fill=(255, 236, 160, 255))
    image = Image.alpha_composite(image, crown)

    text_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    text_draw = ImageDraw.Draw(text_layer)
    font = _font(196)
    text_draw.text((514, 604), "2048", font=font, fill=(92, 42, 8, 70), anchor="mm")
    text_draw.text((512, 598), "2048", font=font, fill=(255, 255, 255, 255), anchor="mm")
    image = Image.alpha_composite(image, text_layer)

    ICON_DIR.mkdir(parents=True, exist_ok=True)
    ANDROID_DIR.mkdir(parents=True, exist_ok=True)
    rgb = image.convert("RGB")
    rgb.save(ICON_DIR / "app_icon.png", "PNG")
    rgb.save(ANDROID_DIR / "puzzle_icon.png", "PNG")


def generate_splash() -> None:
    width, height = 1080, 1920
    image = _vertical_gradient((width, height), (10, 8, 32), (48, 10, 86)).convert("RGBA")
    overlay = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    draw.ellipse((-120, 1180, 1200, 2100), fill=(168, 48, 220, 90))
    draw.ellipse((200, 1320, 980, 1980), fill=(255, 120, 48, 40))
    image = Image.alpha_composite(image.filter(ImageFilter.GaussianBlur(0)), overlay)

    glow = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)
    glow_draw.ellipse((240, 430, 840, 980), fill=(255, 186, 48, 80))
    glow = glow.filter(ImageFilter.GaussianBlur(48))
    image = Image.alpha_composite(image, glow)

    crown = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    crown_draw = ImageDraw.Draw(crown)
    crown_draw.polygon(
        [(390, 560), (450, 450), (540, 530), (630, 450), (690, 560), (662, 604), (418, 604)],
        fill=(255, 214, 84, 255),
    )
    crown_draw.ellipse((432, 432, 468, 468), fill=(255, 236, 160, 255))
    crown_draw.ellipse((522, 412, 558, 448), fill=(255, 246, 196, 255))
    crown_draw.ellipse((612, 432, 648, 468), fill=(255, 236, 160, 255))
    image = Image.alpha_composite(image, crown)

    text_layer = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    text_draw = ImageDraw.Draw(text_layer)
    text_draw.text((540, 760), "2048", font=_font(220), fill=(255, 206, 72, 255), anchor="mm")
    text_draw.text((540, 900), "Puzzle Game", font=_font(64, bold=False), fill=(255, 255, 255, 230), anchor="mm")
    text_draw.text((540, 1680), "Play  ·  Merge  ·  Win", font=_font(42), fill=(255, 206, 90, 255), anchor="mm")
    image = Image.alpha_composite(image, text_layer)

    tiles = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    tiles_draw = ImageDraw.Draw(tiles)
    tiles_draw.rounded_rectangle((150, 1120, 310, 1280), radius=28, fill=(168, 92, 255, 255))
    tiles_draw.text((230, 1200), "16", font=_font(54), fill=(255, 255, 255, 255), anchor="mm")
    tiles_draw.rounded_rectangle((770, 1180, 950, 1360), radius=32, fill=(255, 196, 64, 255))
    tiles_draw.text((860, 1270), "128", font=_font(54), fill=(92, 48, 8, 255), anchor="mm")
    image = Image.alpha_composite(image, tiles)

    SPLASH_DIR.mkdir(parents=True, exist_ok=True)
    rgb = image.convert("RGB")
    rgb.save(SPLASH_DIR / "splash.png", "PNG")
    rgb.save(ANDROID_DIR / "puzzle_splash.png", "PNG")


def _write_wav(path: Path, samples: list[float], sample_rate: int = 22050) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "w") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(sample_rate)
        frames = b"".join(struct.pack("<h", max(-32767, min(32767, int(sample * 32767)))) for sample in samples)
        wav.writeframes(frames)


def _tone(frequency: float, duration: float, volume: float = 0.28, sample_rate: int = 22050) -> list[float]:
    total = int(sample_rate * duration)
    samples = []
    for i in range(total):
        t = i / sample_rate
        envelope = min(1.0, i / 180) * max(0.0, 1.0 - (i / total) ** 1.4)
        samples.append(math.sin(2 * math.pi * frequency * t) * volume * envelope)
    return samples


def generate_audio() -> None:
    AUDIO_DIR.mkdir(parents=True, exist_ok=True)
    _write_wav(AUDIO_DIR / "move.wav", _tone(420, 0.07, 0.18))
    merge = _tone(620, 0.08, 0.22) + _tone(880, 0.1, 0.2)
    _write_wav(AUDIO_DIR / "merge.wav", merge)
    win = _tone(523, 0.12, 0.22) + _tone(659, 0.12, 0.22) + _tone(784, 0.22, 0.24)
    _write_wav(AUDIO_DIR / "win.wav", win)
    lose = _tone(330, 0.16, 0.2) + _tone(247, 0.22, 0.18)
    _write_wav(AUDIO_DIR / "lose.wav", lose)

    sample_rate = 22050
    duration = 6.0
    total = int(sample_rate * duration)
    music = []
    notes = [196.00, 246.94, 293.66, 329.63, 392.00, 329.63, 293.66, 246.94]
    for i in range(total):
        t = i / sample_rate
        note = notes[int(t * 2) % len(notes)]
        pad = math.sin(2 * math.pi * note * t) * 0.08
        fifth = math.sin(2 * math.pi * note * 1.5 * t) * 0.04
        bass = math.sin(2 * math.pi * (note / 2) * t) * 0.05
        shimmer = math.sin(2 * math.pi * 784 * t) * 0.012 * (0.5 + 0.5 * math.sin(t * 3))
        fade = min(1.0, t / 0.4) * min(1.0, (duration - t) / 0.4)
        music.append((pad + fifth + bass + shimmer) * fade)
    _write_wav(AUDIO_DIR / "music.wav", music, sample_rate)


def main() -> None:
    generate_icon()
    generate_splash()
    generate_audio()
    print("Generated Puzzle Game branding and audio assets.")


if __name__ == "__main__":
    main()
