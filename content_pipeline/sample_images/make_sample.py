"""Generates a synthetic test photo (not AI/licensed art) so the conversion
pipeline can be exercised end-to-end without needing a real source image or
an AI provider API key yet."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw


def make_sample(path: Path, size: int = 500) -> None:
    image = Image.new("RGB", (size, size), (135, 206, 235))
    draw = ImageDraw.Draw(image)

    draw.rectangle([0, size * 0.65, size, size], fill=(34, 139, 34))
    draw.ellipse([size * 0.55, size * 0.08, size * 0.85, size * 0.38], fill=(255, 215, 0))
    draw.polygon(
        [
            (size * 0.5, size * 0.25),
            (size * 0.2, size * 0.7),
            (size * 0.8, size * 0.7),
        ],
        fill=(160, 82, 45),
    )
    draw.ellipse([size * 0.1, size * 0.55, size * 0.3, size * 0.75], fill=(220, 20, 60))

    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path)


if __name__ == "__main__":
    make_sample(Path(__file__).parent / "sample_1.png")
    print("Wrote sample_1.png")
