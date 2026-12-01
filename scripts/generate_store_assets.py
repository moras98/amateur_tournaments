#!/usr/bin/env python3
"""Genera el feature graphic 1024x500 de Google Play (y una variante 1024x500
para usos propios) a partir de los assets de marca.

Uso:  python3 scripts/generate_store_assets.py

Salida:
  store/play-feature-graphic-1024x500.png

Diseño: degradado de marca (verde profundo → verde/lime), la marca blanca a la
izquierda y el wordmark + tagline a la derecha. Sin texto que prometa algo que
la app no haga. Requiere Pillow + numpy.
"""

from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ICON = ROOT / "assets" / "icon_white.png"
FONT = ROOT / "assets" / "fonts" / "PlusJakartaSans-Variable.ttf"
OUT = ROOT / "store" / "play-feature-graphic-1024x500.png"

W, H = 1024, 500
SCALE = 2  # render at 2x and downscale for smooth edges


def gradient(width: int, height: int) -> Image.Image:
    """Diagonal brand sweep: #0E5C3A → #1B8A5A → #3FB877."""
    stops = [
        (0.0, (14, 92, 58)),
        (0.55, (27, 138, 90)),
        (1.0, (63, 184, 119)),
    ]
    x = np.linspace(0.0, 1.0, width, dtype=np.float32)[None, :]
    y = np.linspace(0.0, 1.0, height, dtype=np.float32)[:, None]
    t = (x + y) / 2.0

    arr = np.zeros((height, width, 3), dtype=np.float32)
    for channel in range(3):
        points = [(pos, color[channel]) for pos, color in stops]
        arr[..., channel] = np.interp(
            t, [p[0] for p in points], [p[1] for p in points]
        )
    return Image.fromarray(arr.round().astype(np.uint8), "RGB").convert("RGBA")


def add_glow(base: Image.Image) -> None:
    """Soft white glow top-right + a faint ring, for depth."""
    w, h = base.size
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(glow)
    cx, cy, r = int(w * 0.92), int(h * 0.08), int(w * 0.55)
    for i in range(18, 0, -1):
        alpha = int(3 + 10 * (1 - i / 18))
        radius = r * i / 18
        draw.ellipse(
            [cx - radius, cy - radius, cx + radius, cy + radius],
            outline=(255, 255, 255, alpha),
            width=max(1, int(2 * SCALE)),
        )
    base.alpha_composite(glow)


def fit(img: Image.Image, box: int) -> Image.Image:
    scale = box / max(img.size)
    return img.resize(
        (round(img.width * scale), round(img.height * scale)), Image.LANCZOS
    )


def main() -> None:
    if not ICON.exists():
        raise SystemExit(f"Falta {ICON}")
    if not FONT.exists():
        raise SystemExit(f"Falta {FONT}")

    base = gradient(W * SCALE, H * SCALE)
    add_glow(base)

    icon = fit(Image.open(ICON).convert("RGBA"), 210 * SCALE)
    icon_x = 92 * SCALE
    icon_y = (H * SCALE - icon.height) // 2
    base.alpha_composite(icon, (icon_x, icon_y))

    draw = ImageDraw.Draw(base)
    wordmark = ImageFont.truetype(str(FONT), 118 * SCALE)
    wordmark.set_variation_by_name("Bold")
    tagline = ImageFont.truetype(str(FONT), 31 * SCALE)
    tagline.set_variation_by_name("SemiBold")

    text_x = icon_x + icon.width + 54 * SCALE
    # Wordmark baseline sits slightly above the vertical center; the tagline
    # below it. Both are white on the brand field.
    draw.text((text_x, 128 * SCALE), "tande", font=wordmark, fill=(255, 255, 255, 255))
    draw.text(
        (text_x + 4 * SCALE, 282 * SCALE),
        "Torneos amateur cerca tuyo",
        font=tagline,
        fill=(255, 255, 255, 225),
    )
    # A small underline accent anchors the wordmark.
    draw.rounded_rectangle(
        [
            text_x + 4 * SCALE,
            262 * SCALE,
            text_x + 150 * SCALE,
            268 * SCALE,
        ],
        radius=3 * SCALE,
        fill=(255, 255, 255, 150),
    )

    final = base.resize((W, H), Image.LANCZOS).convert("RGB")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    final.save(OUT, optimize=True)
    print(f"Wrote {OUT.relative_to(ROOT)} ({W}x{H})")


if __name__ == "__main__":
    main()
