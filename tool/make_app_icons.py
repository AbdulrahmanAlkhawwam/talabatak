"""Builds the Android and iOS app icons from assets/images/helmet.png.

    python3 tool/make_app_icons.py

Needs Pillow. The icon is the design file's delivery helmet on its light tile.
"""
import json
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
PAPER = (242, 240, 239, 255)


def tile(size: int, logo: Image.Image, scale: float, radius: float | None, circle=False) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    mask = Image.new("L", (size * 4, size * 4), 0)
    draw = ImageDraw.Draw(mask)
    if circle:
        draw.ellipse((0, 0, size * 4 - 1, size * 4 - 1), fill=255)
    elif radius:
        draw.rounded_rectangle((0, 0, size * 4 - 1, size * 4 - 1), radius=radius * 4 * size, fill=255)
    else:
        draw.rectangle((0, 0, size * 4, size * 4), fill=255)
    img.paste(Image.new("RGBA", (size, size), PAPER), (0, 0), mask.resize((size, size), Image.LANCZOS))
    mark = logo.resize((int(size * scale),) * 2, Image.LANCZOS)
    offset = (size - mark.width) // 2
    img.alpha_composite(mark, (offset, offset))
    return img


def android(logo: Image.Image):
    res = ROOT / "android/app/src/main/res"
    for density, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        folder = res / f"mipmap-{density}"
        tile(px, logo, 0.72, 0.22).save(folder / "logo.webp", lossless=True)
        tile(px, logo, 0.64, None, circle=True).save(folder / "logo_round.webp", lossless=True)
        # Adaptive icon foreground: 108dp canvas, the mark inside the 66dp safe zone.
        fg = px * 108 // 48
        canvas = Image.new("RGBA", (fg, fg), (0, 0, 0, 0))
        mark = logo.resize((int(fg * 0.56),) * 2, Image.LANCZOS)
        canvas.alpha_composite(mark, ((fg - mark.width) // 2,) * 2)
        canvas.save(folder / "logo_foreground.webp", lossless=True)


def ios(logo: Image.Image):
    folder = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for image in json.loads((folder / "Contents.json").read_text())["images"]:
        size = round(float(image["size"].split("x")[0]) * int(image["scale"][0]))
        # iOS rounds the corners itself and refuses transparency.
        tile(size, logo, 0.72, None).convert("RGB").save(folder / image["filename"])


if __name__ == "__main__":
    helmet = Image.open(ROOT / "assets/images/helmet.png").convert("RGBA")
    android(helmet)
    ios(helmet)
    print("icons written")
