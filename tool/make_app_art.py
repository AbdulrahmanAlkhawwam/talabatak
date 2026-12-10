"""Draws the app's bundled artwork from Noto Color Emoji (no stock photos).

    python3 tool/make_app_art.py

Writes assets/images/welcome.png (welcome screen) and
assets/images/food_pattern.png (faded backdrop on the login screens), and
recolours the logo to the red brand colour.
"""
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FONT = ImageFont.truetype("/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf", 109)


def emoji(char, size):
    tile = Image.new("RGBA", (160, 160), (0, 0, 0, 0))
    ImageDraw.Draw(tile).text((80, 80), char, font=FONT, embedded_color=True, anchor="mm")
    return tile.crop(tile.getbbox()).resize((size, size), Image.LANCZOS)


def welcome():
    w, h = 900, 760
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    # soft light disc behind the rider
    disc = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(disc).ellipse((110, 40, 790, 720), fill=(255, 255, 255, 46))
    img.alpha_composite(disc)
    for char, size, x, y, angle in [
        ("🍔", 150, 600, 70, 12), ("🍕", 130, 110, 140, -16),
        ("🥤", 120, 690, 380, 8), ("🍟", 120, 80, 430, -8),
    ]:
        sprite = emoji(char, size).rotate(angle, expand=True, resample=Image.BICUBIC)
        img.alpha_composite(sprite, (x, y))
    rider = emoji("🛵", 430)
    img.alpha_composite(rider, (235, 270))
    img.save(ROOT / "assets/images/welcome.png", optimize=True)


def pattern():
    w, h = 1080, 820
    rng = random.Random(7)
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    chars = "🍔🍕🌮🍣🍩🥗🍟🧁🥤🍜🥐🍗"
    step = 180
    for row, y in enumerate(range(-40, h, step)):
        for col, x in enumerate(range(-60 + (row % 2) * 90, w, step)):
            sprite = emoji(chars[(row * 5 + col) % len(chars)], rng.randint(86, 112))
            sprite = sprite.rotate(rng.randint(-25, 25), expand=True, resample=Image.BICUBIC)
            img.alpha_composite(sprite, (x + rng.randint(-14, 14), y + rng.randint(-14, 14)))
    # fade towards the bottom so the form sits on a clean background
    fade = Image.linear_gradient("L").resize((w, h)).point(lambda v: int((255 - v) * 0.30))
    alpha = Image.composite(img.getchannel("A"), Image.new("L", (w, h), 0), fade)
    alpha = alpha.point(lambda a: min(a, 255))
    img.putalpha(alpha)
    img.save(ROOT / "assets/images/food_pattern.png", optimize=True)


def logos():
    src = (ROOT / "assets/svgs/logo.svg").read_text()
    red = src.replace("#E7DC12", "#EF2E29").replace("#E95B00", "#9E1612")
    white = src.replace("#E7DC12", "#FFFFFF").replace("#E95B00", "#FFC9C4")
    (ROOT / "assets/svgs/logo.svg").write_text(red)
    (ROOT / "assets/svgs/logo_white.svg").write_text(white)


if __name__ == "__main__":
    welcome()
    pattern()
    logos()
    print("done")
