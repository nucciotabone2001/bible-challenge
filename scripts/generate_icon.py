#!/usr/bin/env python3
"""Generate a simple, native-looking App Icon for Bible Challenge.

Draws an open book with a bookmark cross on a rounded blue gradient tile, then
exports every size the macOS AppIcon set needs.
"""
import os
from PIL import Image, ImageDraw

OUT_DIR = "BibleChallenge/Assets.xcassets/AppIcon.appiconset"
MASTER = 1024


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def draw_master():
    img = Image.new("RGBA", (MASTER, MASTER), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Vertical gradient background (system-blue-ish).
    top = (28, 110, 240)
    bottom = (10, 64, 180)
    for y in range(MASTER):
        t = y / MASTER
        draw.line([(0, y), (MASTER, y)], fill=lerp(top, bottom, t))

    # Rounded-corner mask so the tile has soft corners.
    radius = int(MASTER * 0.22)
    mask = Image.new("L", (MASTER, MASTER), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, MASTER, MASTER], radius=radius, fill=255)
    img.putalpha(mask)

    draw = ImageDraw.Draw(img)

    # Open book: two pages meeting at a center spine.
    cx = MASTER / 2
    page_top = MASTER * 0.34
    page_bottom = MASTER * 0.70
    left = MASTER * 0.16
    right = MASTER * 0.84
    spine_lift = MASTER * 0.04

    white = (255, 255, 255, 255)
    shadow = (210, 220, 245, 255)

    # Left page.
    draw.polygon(
        [(left, page_top + spine_lift), (cx, page_top),
         (cx, page_bottom), (left, page_bottom + spine_lift)],
        fill=white,
    )
    # Right page.
    draw.polygon(
        [(cx, page_top), (right, page_top + spine_lift),
         (right, page_bottom + spine_lift), (cx, page_bottom)],
        fill=shadow,
    )

    # Text lines on each page.
    line_color = (150, 170, 210, 255)
    for i in range(5):
        y = page_top + spine_lift * 0.5 + (i + 1) * (page_bottom - page_top) / 7
        draw.line([(left + 30, y + spine_lift * 0.4), (cx - 30, y)], fill=line_color, width=10)
        draw.line([(cx + 30, y), (right - 30, y + spine_lift * 0.4)], fill=line_color, width=10)

    # Bookmark cross rising from the spine.
    cross_color = (255, 215, 90, 255)
    v_w = MASTER * 0.035
    v_top = MASTER * 0.20
    v_bottom = MASTER * 0.60
    draw.rectangle([cx - v_w, v_top, cx + v_w, v_bottom], fill=cross_color)
    h_y = MASTER * 0.31
    h_half = MASTER * 0.09
    draw.rectangle([cx - h_half, h_y - v_w, cx + h_half, h_y + v_w], fill=cross_color)

    return img


# (size in points, scale) -> filename
ICONS = [
    (16, 1), (16, 2),
    (32, 1), (32, 2),
    (128, 1), (128, 2),
    (256, 1), (256, 2),
    (512, 1), (512, 2),
]


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    master = draw_master()

    images = []
    for size, scale in ICONS:
        px = size * scale
        resized = master.resize((px, px), Image.LANCZOS)
        filename = f"icon_{size}x{size}@{scale}x.png"
        resized.save(os.path.join(OUT_DIR, filename))
        images.append({
            "size": f"{size}x{size}",
            "idiom": "mac",
            "filename": filename,
            "scale": f"{scale}x",
        })

    contents = {
        "images": images,
        "info": {"version": 1, "author": "xcode"},
    }
    import json
    with open(os.path.join(OUT_DIR, "Contents.json"), "w") as f:
        json.dump(contents, f, indent=2)
    print(f"Wrote {len(images)} icon images + Contents.json to {OUT_DIR}")


if __name__ == "__main__":
    main()
