"""Generate the in-app logo asset from web/logo.png.

Strips the border-connected background (black or white) to transparency,
trims margins, and downscales for use in the app bar.

Run from the repo root: python3 scripts/make_logo_asset.py
"""

import numpy as np
from PIL import Image
from scipy import ndimage

SRC = "web/logo.png"
OUT = "assets/images/logo.png"
TARGET_HEIGHT = 160
LIGHT_BG_THRESHOLD = 225
DARK_BG_THRESHOLD = 30


def main() -> None:
    rgb = np.array(Image.open(SRC).convert("RGB"))
    height, width = rgb.shape[:2]

    is_light = rgb.min(axis=2) >= LIGHT_BG_THRESHOLD
    is_dark = rgb.max(axis=2) <= DARK_BG_THRESHOLD
    is_background = is_light | is_dark
    labels, _ = ndimage.label(is_background)

    border = np.concatenate(
        [labels[0, :], labels[-1, :], labels[:, 0], labels[:, -1]]
    )
    border_labels = np.unique(border[border > 0])
    background = np.isin(labels, border_labels)

    alpha = np.where(background, 0, 255).astype(np.uint8)
    img = Image.fromarray(np.dstack([rgb, alpha]), mode="RGBA")

    img = img.crop(img.getchannel("A").getbbox())

    scale = TARGET_HEIGHT / img.height
    img = img.resize(
        (max(1, round(img.width * scale)), TARGET_HEIGHT),
        Image.LANCZOS,
    )
    img.save(OUT, optimize=True)
    print(f"{OUT}: {img.width}x{img.height} (source {width}x{height})")


if __name__ == "__main__":
    main()
