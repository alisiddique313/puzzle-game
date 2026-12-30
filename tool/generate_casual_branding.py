#!/usr/bin/env python3
"""Generate casual 2048 Puzzle Game logo, mascot, icon, splash, and shortcut art."""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
LOGO_DIR = ROOT / "assets" / "logo"
ICON_DIR = ROOT / "assets" / "icon"
SPLASH_DIR = ROOT / "assets" / "splash"
ANDROID_DIR = ROOT / "tool" / "android"

BLUE = (28, 107, 224, 255)
DEPTH = (12, 48, 128, 255)
WHITE = (255, 255, 255, 255)
ORANGE = (255, 154, 46, 255)
CYAN = (46, 206, 255, 255)
PINK = (255, 86, 168, 255)
YELLOW = (255, 206, 64, 255)
GOLD = (255, 196, 48, 255)


def _font(size: int, black: bool = False) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    candidates = (
        Path("C:/Windows/Fonts/ariblk.ttf") if black else Path("C:/Windows/Fonts/impact.ttf"),
        Path("C:/Windows/Fonts/impact.ttf"),
        Path("C:/Windows/Fonts/arialbd.ttf"),
        Path("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"),
    )
    for path in candidates:
        if path.exists():
            return ImageFont.truetype(str(path), size=size)
    return ImageFont.load_default()


def _blue_canvas(size: tuple[int, int]) -> Image.Image:
    width, height = size
    image = Image.new("RGB", size, (28, 107, 224))
    draw = ImageDraw.Draw(image)
    for y in range(height):
        t = y / max(height - 1, 1)
        color = (
            int(48 + (18 - 48) * t),
            int(132 + (78 - 132) * t),
            int(240 + (196 - 240) * t),
        )
        draw.line([(0, y), (width, y)], fill=color)
    return image.convert("RGBA")


def _confetti(draw: ImageDraw.ImageDraw, width: int, height: int, count: int = 18) -> None:
    specks = [
        (255, 214, 64),
        (255, 92, 122),
        (86, 230, 170),
        (255, 168, 64),
        (186, 120, 255),
        (80, 210, 255),
        (255, 255, 255),
    ]
    rng_x = [0.08, 0.18, 0.31, 0.47, 0.62, 0.74, 0.86, 0.93, 0.12, 0.55, 0.28, 0.81, 0.4, 0.7, 0.22, 0.9, 0.5, 0.66]
    rng_y = [0.08, 0.16, 0.28, 0.12, 0.22, 0.09, 0.18, 0.32, 0.72, 0.78, 0.86, 0.7, 0.9, 0.84, 0.6, 0.55, 0.48, 0.66]
    for i in range(count):
        x = int(rng_x[i % len(rng_x)] * width)
        y = int(rng_y[i % len(rng_y)] * height)
        color = specks[i % len(specks)]
        w, h = (18, 10) if i % 2 == 0 else (12, 18)
        draw.rounded_rectangle((x, y, x + w, y + h), radius=3, fill=color)


def _text_size(font: ImageFont.ImageFont, text: str) -> tuple[int, int]:
    bbox = font.getbbox(text)
    return bbox[2] - bbox[0], bbox[3] - bbox[1]


def _draw_3d_text(
    base: Image.Image,
    text: str,
    center: tuple[int, int],
    font: ImageFont.ImageFont,
    fill: tuple[int, int, int],
    *,
    stroke: int = 16,
    depth: int = 18,
) -> None:
    overlay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    x, y = center
    for offset in range(depth, 0, -1):
        shade = (10, 40 + offset, 110 + offset, 255)
        draw.text(
            (x, y + offset),
            text,
            font=font,
            fill=shade,
            anchor="mm",
            stroke_width=stroke,
            stroke_fill=shade,
        )
    draw.text(
        (x, y),
        text,
        font=font,
        fill=WHITE,
        anchor="mm",
        stroke_width=stroke,
        stroke_fill=WHITE,
    )
    draw.text((x, y), text, font=font, fill=fill + (255,), anchor="mm")

    highlight = Image.new("RGBA", base.size, (0, 0, 0, 0))
    hdraw = ImageDraw.Draw(highlight)
    lighter = tuple(min(255, c + 55) for c in fill) + (255,)
    hdraw.text((x, y - 6), text, font=font, fill=lighter, anchor="mm")
    mask = Image.new("L", base.size, 0)
    mdraw = ImageDraw.Draw(mask)
    width, height = _text_size(font, text)
    mdraw.rectangle(
        (x - width, y - height, x + width, y - int(height * 0.08)),
        fill=160,
    )
    highlight.putalpha(Image.composite(highlight.split()[-1], Image.new("L", base.size, 0), mask))
    overlay.alpha_composite(highlight)
    base.alpha_composite(overlay)


def _draw_crown(image: Image.Image, cx: int, cy: int, scale: float = 1.0) -> None:
    draw = ImageDraw.Draw(image)
    w = int(150 * scale)
    h = int(92 * scale)
    left, top = cx - w // 2, cy - h // 2
    points = [
        (left + int(8 * scale), top + h),
        (left + int(18 * scale), top + int(38 * scale)),
        (left + int(42 * scale), top + int(62 * scale)),
        (cx, top + int(18 * scale)),
        (left + w - int(42 * scale), top + int(62 * scale)),
        (left + w - int(18 * scale), top + int(38 * scale)),
        (left + w - int(8 * scale), top + h),
    ]
    shadow = [(x, y + int(8 * scale)) for x, y in points]
    draw.polygon(shadow, fill=(12, 48, 128, 255))
    draw.polygon(points, fill=GOLD)
    r = int(16 * scale)
    for px, py in (
        (left + int(18 * scale), top + int(34 * scale)),
        (cx, top + int(12 * scale)),
        (left + w - int(18 * scale), top + int(34 * scale)),
    ):
        draw.ellipse((px - r, py - r + int(6 * scale), px + r, py + r + int(6 * scale)), fill=(12, 48, 128, 255))
        draw.ellipse((px - r, py - r, px + r, py + r), fill=(255, 230, 120, 255))
    draw.rounded_rectangle(
        (left + int(10 * scale), top + h - int(18 * scale), left + w - int(10 * scale), top + h + int(8 * scale)),
        radius=8,
        fill=(240, 170, 32, 255),
    )


def _crop(image: Image.Image, pad: int = 28) -> Image.Image:
    bbox = image.getbbox()
    if bbox is None:
        return image
    left = max(0, bbox[0] - pad)
    top = max(0, bbox[1] - pad)
    right = min(image.width, bbox[2] + pad)
    bottom = min(image.height, bbox[3] + pad)
    return image.crop((left, top, right, bottom))


def generate_logo() -> Image.Image:
    image = Image.new("RGBA", (1400, 1100), (0, 0, 0, 0))
    digit_font = _font(280, black=True)
    word_font = _font(168, black=True)
    sub_font = _font(48, black=True)

    digits = [("2", ORANGE[:3]), ("0", CYAN[:3]), ("4", PINK[:3]), ("8", YELLOW[:3])]
    widths = [_text_size(digit_font, d)[0] for d, _ in digits]
    gap = 18
    total = sum(widths) + gap * 3
    x = (1400 - total) // 2
    digit_y = 430
    centers: list[int] = []
    for (digit, color), width in zip(digits, widths):
        cx = x + width // 2
        centers.append(cx)
        _draw_3d_text(image, digit, (cx, digit_y), digit_font, color, stroke=18, depth=20)
        x += width + gap

    _draw_crown(image, centers[1], 168, scale=1.15)
    _draw_3d_text(image, "PUZZLE", (700, 700), word_font, CYAN[:3], stroke=16, depth=16)

    draw = ImageDraw.Draw(image)
    draw.text((702, 848), "ADVENTURE MASTER", font=sub_font, fill=(12, 48, 128, 180), anchor="mm")
    draw.text((700, 844), "ADVENTURE MASTER", font=sub_font, fill=(236, 246, 255, 255), anchor="mm")

    cropped = _crop(image, pad=36)
    LOGO_DIR.mkdir(parents=True, exist_ok=True)
    cropped.save(LOGO_DIR / "logo.png", "PNG")
    return cropped


def generate_mascot() -> Image.Image:
    image = Image.new("RGBA", (900, 980), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)

    draw.ellipse((250, 868, 650, 948), fill=(8, 36, 96, 90))

    def limb(box: tuple[int, int, int, int], fill: tuple[int, int, int, int], radius: int = 36) -> None:
        shadow = (box[0], box[1] + 10, box[2], box[3] + 10)
        draw.rounded_rectangle(shadow, radius=radius, fill=(12, 48, 128, 255))
        draw.rounded_rectangle(box, radius=radius, fill=fill)

    limb((318, 748, 408, 888), (255, 132, 42, 255), 34)
    limb((492, 748, 582, 888), (255, 132, 42, 255), 34)
    draw.ellipse((292, 858, 430, 922), fill=(12, 48, 128, 255))
    draw.ellipse((294, 850, 428, 912), fill=(42, 96, 210, 255))
    draw.ellipse((470, 858, 608, 922), fill=(12, 48, 128, 255))
    draw.ellipse((472, 850, 606, 912), fill=(42, 96, 210, 255))

    limb((168, 390, 268, 560), (255, 168, 58, 255), 42)
    limb((632, 390, 732, 560), (255, 168, 58, 255), 42)
    draw.ellipse((146, 348, 258, 460), fill=(12, 48, 128, 255))
    draw.ellipse((150, 342, 254, 446), fill=(255, 186, 78, 255))
    draw.ellipse((642, 348, 754, 460), fill=(12, 48, 128, 255))
    draw.ellipse((646, 342, 750, 446), fill=(255, 186, 78, 255))

    draw.rounded_rectangle((214, 196, 686, 790), radius=92, fill=(12, 48, 128, 255))
    draw.rounded_rectangle((226, 176, 674, 768), radius=88, fill=(255, 146, 42, 255))
    draw.rounded_rectangle((258, 210, 642, 730), radius=70, fill=(255, 196, 78, 255))
    draw.ellipse((292, 236, 430, 292), fill=(255, 224, 140, 150))

    _draw_crown(image, 450, 132, scale=1.05)

    draw.ellipse((318, 330, 430, 454), fill=(255, 255, 255, 255))
    draw.ellipse((470, 330, 582, 454), fill=(255, 255, 255, 255))
    draw.ellipse((356, 368, 412, 430), fill=(36, 40, 70, 255))
    draw.ellipse((508, 368, 564, 430), fill=(36, 40, 70, 255))
    draw.ellipse((372, 378, 392, 398), fill=(255, 255, 255, 255))
    draw.ellipse((524, 378, 544, 398), fill=(255, 255, 255, 255))
    draw.ellipse((286, 468, 346, 512), fill=(255, 140, 110, 140))
    draw.ellipse((554, 468, 614, 512), fill=(255, 140, 110, 140))
    draw.arc((338, 448, 562, 600), 25, 155, fill=(150, 62, 28, 255), width=12)

    draw.rounded_rectangle((318, 640, 582, 716), radius=24, fill=(46, 186, 92, 255))
    draw.rounded_rectangle((326, 646, 574, 708), radius=20, fill=(62, 206, 108, 255))
    draw.text((450, 678), "2048", font=_font(48, black=True), fill=WHITE, anchor="mm")

    cropped = _crop(image, pad=24)
    LOGO_DIR.mkdir(parents=True, exist_ok=True)
    cropped.save(LOGO_DIR / "mascot.png", "PNG")
    return cropped


def _rounded_icon(draw_fn) -> Image.Image:
    image = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((8, 12, 248, 252), radius=48, fill=(12, 48, 128, 255))
    draw.rounded_rectangle((8, 8, 248, 248), radius=48, fill=(255, 255, 255, 255))
    inner = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(inner), inner)
    image.alpha_composite(inner)
    return image


def generate_shortcuts() -> None:
    def stats(draw: ImageDraw.ImageDraw, image: Image.Image) -> None:
        colors = [ORANGE, CYAN, PINK, YELLOW, (86, 196, 92, 255), (90, 140, 255, 255)]
        tiles = [(48, 52), (108, 52), (168, 52), (48, 112), (108, 112), (168, 112), (48, 172), (108, 172), (168, 172)]
        values = ["2", "4", "8", "16", "32", "64", "128", "256", "★"]
        for i, ((x, y), value) in enumerate(zip(tiles, values)):
            draw.rounded_rectangle((x, y, x + 44, y + 44), radius=10, fill=colors[i % len(colors)])
            draw.text((x + 22, y + 22), value, font=_font(16, black=True), fill=WHITE, anchor="mm")

    def help_icon(draw: ImageDraw.ImageDraw, image: Image.Image) -> None:
        draw.rounded_rectangle((48, 48, 208, 208), radius=28, fill=ORANGE)
        draw.rounded_rectangle((58, 58, 198, 198), radius=22, fill=YELLOW)
        draw.text((128, 128), "?", font=_font(110, black=True), fill=(120, 52, 12, 255), anchor="mm")

    LOGO_DIR.mkdir(parents=True, exist_ok=True)
    _rounded_icon(stats).save(LOGO_DIR / "stats_icon.png", "PNG")
    _rounded_icon(help_icon).save(LOGO_DIR / "help_icon.png", "PNG")


def generate_icon(logo: Image.Image) -> None:
    image = _blue_canvas((1024, 1024))
    _confetti(ImageDraw.Draw(image), 1024, 1024, count=14)
    mark = logo.copy()
    mark.thumbnail((860, 860), Image.Resampling.LANCZOS)
    image.alpha_composite(mark, ((1024 - mark.width) // 2, (1024 - mark.height) // 2))
    ICON_DIR.mkdir(parents=True, exist_ok=True)
    ANDROID_DIR.mkdir(parents=True, exist_ok=True)
    rgb = image.convert("RGB")
    rgb.save(ICON_DIR / "app_icon.png", "PNG")
    rgb.save(ANDROID_DIR / "puzzle_icon.png", "PNG")


def generate_splash(logo: Image.Image, mascot: Image.Image) -> None:
    image = _blue_canvas((1080, 1920))
    _confetti(ImageDraw.Draw(image), 1080, 1920, count=18)
    mark = logo.copy()
    mark.thumbnail((900, 760), Image.Resampling.LANCZOS)
    image.alpha_composite(mark, ((1080 - mark.width) // 2, 220))
    buddy = mascot.copy()
    buddy.thumbnail((520, 620), Image.Resampling.LANCZOS)
    image.alpha_composite(buddy, ((1080 - buddy.width) // 2, 1080))
    SPLASH_DIR.mkdir(parents=True, exist_ok=True)
    rgb = image.convert("RGB")
    rgb.save(SPLASH_DIR / "splash.png", "PNG")
    rgb.save(ANDROID_DIR / "puzzle_splash.png", "PNG")


def main() -> None:
    logo = generate_logo()
    mascot = generate_mascot()
    generate_shortcuts()
    generate_icon(logo)
    generate_splash(logo, mascot)
    print("Generated casual Puzzle Game logo, mascot, icon, splash, and shortcuts.")


if __name__ == "__main__":
    main()
