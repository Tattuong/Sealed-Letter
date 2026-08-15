#!/usr/bin/env python3
"""Sealed Letter — oxblood wax seal on walnut."""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "logo.png"
OUT_FG = ROOT / "assets" / "icon_foreground.png"

S = 1024
WALNUT = (26, 16, 10)
WALNUT_MID = (42, 26, 18)
OXBLOOD = (139, 30, 63)
OXBLOOD_DARK = (74, 14, 34)
OXBLOOD_LIGHT = (196, 74, 106)
GOLD = (201, 162, 39)
GOLD_LIGHT = (240, 215, 138)
CREAM = (243, 230, 200)


def load_font(size: int) -> ImageFont.ImageFont:
    for path in (
        "/System/Library/Fonts/Supplemental/Times New Roman Bold.ttf",
        "/Library/Fonts/Times New Roman Bold.ttf",
        "/System/Library/Fonts/NewYork.ttf",
        "/System/Library/Fonts/Supplemental/Georgia Bold.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
    ):
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            continue
    return ImageFont.load_default()


def scallop_points(cx: float, cy: float, r: float, n: int = 18) -> list[tuple[float, float]]:
    pts: list[tuple[float, float]] = []
    steps = n * 8
    for i in range(steps):
        a = i / steps * math.pi * 2 - math.pi / 2
        s = 1 + 0.055 * math.sin(a * n)
        pts.append((cx + math.cos(a) * r * s, cy + math.sin(a) * r * s))
    return pts


def radial_fill(size: int, inner: tuple[int, int, int], outer: tuple[int, int, int]) -> Image.Image:
    img = Image.new("RGB", (size, size))
    px = img.load()
    cx = cy = size / 2
    maxd = size * 0.62
    for y in range(size):
        for x in range(size):
            t = min(1.0, math.hypot(x - cx, y - cy) / maxd)
            px[x, y] = (
                int(inner[0] + (outer[0] - inner[0]) * t),
                int(inner[1] + (outer[1] - inner[1]) * t),
                int(inner[2] + (outer[2] - inner[2]) * t),
            )
    return img.convert("RGBA")


def draw_seal(canvas: Image.Image, cx: int, cy: int, r: int) -> None:
    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.polygon(scallop_points(cx + 8, cy + 14, r), fill=(0, 0, 0, 140))
    canvas.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(18)))

    body = radial_fill(S, OXBLOOD_LIGHT, OXBLOOD_DARK)
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).polygon(scallop_points(cx, cy, r), fill=255)
    seal = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    seal.paste(body, (0, 0))
    seal.putalpha(mask)
    canvas.alpha_composite(seal)

    d = ImageDraw.Draw(canvas)
    d.ellipse([cx - r * 0.62, cy - r * 0.62, cx + r * 0.62, cy + r * 0.62], outline=OXBLOOD_DARK + (180,), width=max(4, r // 28))
    d.ellipse([cx - r * 0.50, cy - r * 0.50, cx + r * 0.50, cy + r * 0.50], outline=GOLD + (200,), width=max(3, r // 40))

    font = load_font(int(r * 0.78))
    text = "S"
    bbox = d.textbbox((0, 0), text, font=font)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    d.text((cx - tw / 2 - bbox[0], cy - th / 2 - bbox[1] - r * 0.04), text, font=font, fill=CREAM)

    d.arc(
        [cx - r * 0.42, cy - r * 0.48, cx + r * 0.12, cy + r * 0.06],
        start=200,
        end=300,
        fill=GOLD_LIGHT + (90,),
        width=max(6, r // 22),
    )


def compose(*, with_bg: bool) -> Image.Image:
    canvas = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    if with_bg:
        bg = Image.new("RGB", (S, S), WALNUT)
        px = bg.load()
        for y in range(S):
            for x in range(S):
                t = (x + y) / (2 * S)
                px[x, y] = (
                    int(WALNUT_MID[0] + (WALNUT[0] - WALNUT_MID[0]) * t),
                    int(WALNUT_MID[1] + (WALNUT[1] - WALNUT_MID[1]) * t),
                    int(WALNUT_MID[2] + (WALNUT[2] - WALNUT_MID[2]) * t),
                )
        canvas.alpha_composite(bg.convert("RGBA"))

    cx = cy = S // 2
    r = int(S * (0.38 if with_bg else 0.34))
    draw_seal(canvas, cx, cy, r)
    return canvas


def main() -> None:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    compose(with_bg=True).convert("RGB").save(OUT, "PNG", optimize=True)
    compose(with_bg=False).save(OUT_FG, "PNG", optimize=True)
    print(f"Saved {OUT}")
    print(f"Saved {OUT_FG}")


if __name__ == "__main__":
    main()
