"""Builds the Android and iOS app icons from assets/svgs/logo.svg.

    python3 tool/make_app_icons.py

Needs Google Chrome (to draw the SVG) and Pillow. The icon is the helmet on a
red rounded tile, as in the design file.
"""
import json
import shutil
import subprocess
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
RED = (239, 46, 41, 255)
CHROME = shutil.which("google-chrome") or shutil.which("chromium") or "google-chrome"


def render_logo(size: int) -> Image.Image:
    """The helmet on a transparent square, drawn by headless Chrome."""
    with tempfile.TemporaryDirectory() as tmp:
        page = Path(tmp) / "logo.html"
        out = Path(tmp) / "logo.png"
        svg = (ROOT / "assets/svgs/logo.svg").read_text()
        page.write_text(
            f'<html><body style="margin:0;background:transparent">'
            f'<div style="width:{size}px;height:{size}px">{svg.replace("<svg ", f"<svg width={size} height={size} ", 1)}</div>'
            f"</body></html>"
        )
        subprocess.run(
            [CHROME, "--headless=new", "--disable-gpu", "--no-sandbox", "--hide-scrollbars",
             "--default-background-color=00000000", f"--window-size={size},{size}",
             f"--screenshot={out}", page.as_uri()],
            check=True, capture_output=True,
        )
        return Image.open(out).convert("RGBA").crop((0, 0, size, size))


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
    img.paste(Image.new("RGBA", (size, size), RED), (0, 0), mask.resize((size, size), Image.LANCZOS))
    mark = logo.resize((int(size * scale),) * 2, Image.LANCZOS)
    offset = (size - mark.width) // 2
    img.alpha_composite(mark, (offset, offset))
    return img


def android(logo: Image.Image):
    res = ROOT / "android/app/src/main/res"
    for density, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        folder = res / f"mipmap-{density}"
        tile(px, logo, 0.78, 0.22).save(folder / "logo.webp", lossless=True)
        tile(px, logo, 0.70, None, circle=True).save(folder / "logo_round.webp", lossless=True)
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
        tile(size, logo, 0.78, None).convert("RGB").save(folder / image["filename"])


if __name__ == "__main__":
    big = render_logo(1024)
    android(big)
    ios(big)
    print("icons written")
