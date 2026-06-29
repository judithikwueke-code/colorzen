import json
from pathlib import Path

import numpy as np
from PIL import Image


def export_artwork(
    output_dir: Path,
    width: int,
    height: int,
    difficulty: str,
    palette_list: list,
    region_id_image: np.ndarray,
    region_meta: dict,
) -> None:
    max_region_id = int(region_id_image.max())
    if max_region_id > 255:
        raise ValueError(
            f"{max_region_id} regions exceeds the 8-bit region buffer the app "
            "currently decodes (max 255) — raise min_region_pixels or lower "
            "the difficulty tier's color count for this image."
        )

    output_dir.mkdir(parents=True, exist_ok=True)

    manifest = {
        "width": width,
        "height": height,
        "difficulty": difficulty,
        "palette": palette_list,
    }
    (output_dir / "manifest.json").write_text(json.dumps(manifest))

    region_index = {
        str(region_id): {
            "colorId": meta["colorId"],
            "pixelCount": meta["pixelCount"],
            "centroidX": meta["centroidX"],
            "centroidY": meta["centroidY"],
        }
        for region_id, meta in region_meta.items()
    }
    (output_dir / "region_index.json").write_text(json.dumps(region_index))

    Image.fromarray(region_id_image.astype(np.uint8), mode="L").save(
        output_dir / "regions.png"
    )
