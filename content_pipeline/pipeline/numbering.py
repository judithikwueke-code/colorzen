import numpy as np


def assign_palette_and_numbers(
    region_meta: dict,
    palette: np.ndarray,
) -> tuple[dict, list]:
    """Groups regions by their source color cluster, assigns each unique
    color a stable palette id/number, and attaches colorId to every region.
    Returns (region_meta with colorLabel replaced by colorId, palette list
    for manifest.json)."""
    unique_color_labels = sorted({r["colorLabel"] for r in region_meta.values()})
    color_label_to_id = {label: index + 1 for index, label in enumerate(unique_color_labels)}

    palette_list = []
    for label in unique_color_labels:
        r, g, b = (int(c) for c in palette[label])
        color_id = color_label_to_id[label]
        palette_list.append({
            "id": color_id,
            "hex": f"#{r:02X}{g:02X}{b:02X}",
            "colorNumber": color_id,
        })

    for region in region_meta.values():
        region["colorId"] = color_label_to_id[region.pop("colorLabel")]

    return region_meta, palette_list
