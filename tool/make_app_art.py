"""Draws the app's bundled artwork from Noto Color Emoji (no stock photos).

    python3 tool/make_app_art.py

Writes assets/images/welcome.png (welcome screen) and the plated dishes
under the login and sign-up titles (login_dish.png, register_dish.png).
The logo is the helmet from the design file, assets/images/helmet.png.
"""
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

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


def plate(w, h, food, size, garnish, seed, with_plate=True):
    """A dish (on a white plate unless it has its own) with loose ingredients around it."""
    rng = random.Random(seed)
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    cx, cy, r = w // 2, h // 2 + 30, int(size * 0.72)
    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    if not with_plate:
        r = 0
    ImageDraw.Draw(shadow).ellipse((cx - r, cy - r * 0.62 + 18, cx + r, cy + r * 0.62 + 18), fill=(0, 0, 0, 40))
    img.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(14)))
    d = ImageDraw.Draw(img)
    if with_plate:
        d.ellipse((cx - r, cy - r * 0.62, cx + r, cy + r * 0.62), fill=(252, 252, 250, 255), outline=(225, 222, 218, 255), width=6)
        d.ellipse((cx - r * 0.74, cy - r * 0.46, cx + r * 0.74, cy + r * 0.46), outline=(236, 233, 229, 255), width=4)
    for char, gsize, x, y in garnish:
        sprite = emoji(char, gsize).rotate(rng.randint(-30, 30), expand=True, resample=Image.BICUBIC)
        img.alpha_composite(sprite, (x, y))
    dish = emoji(food, size)
    img.alpha_composite(dish, (cx - size // 2, cy - size // 2 - 20))
    return img


def auth_art():
    """The dishes under the LOGIN and REGISTER titles (faded in the app)."""
    w, h = 1080, 760
    plate(w, h, "🍖", 360, [
        ("🌿", 120, 90, 120), ("🍅", 110, 840, 110), ("🧄", 90, 120, 560), ("🌶", 100, 860, 540),
        ("🍅", 80, 700, 40), ("🌿", 90, 250, 30),
    ], seed=3).save(ROOT / "assets/images/login_dish.png", optimize=True)
    plate(w, h, "🍝", 500, [
        ("🧀", 120, 90, 110), ("🍅", 110, 850, 120), ("🌿", 110, 110, 560), ("🧄", 90, 860, 560),
        ("🍅", 80, 260, 30), ("🌿", 90, 700, 40),
    ], seed=5, with_plate=False).save(ROOT / "assets/images/register_dish.png", optimize=True)


if __name__ == "__main__":
    welcome()
    auth_art()
    print("done")
