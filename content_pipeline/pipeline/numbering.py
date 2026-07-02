import numpy as np


def assign_palette_and_numbers(
    region_meta: dict,
    palette: np.ndarray,
    merge_threshold: float = 10.0,
) -> tuple[dict, list]:
    """Groups regions by their source color cluster, merges clusters that
    are perceptually near-identical (K-Means with more clusters than an
    image's real distinct colors otherwise spends the extras on barely-
    different shades — e.g. #FFFFFF vs #FEFEFE — which show up as separate,
    visually indistinguishable numbers), then assigns each remaining color a
    stable palette id/number and attaches colorId to every region. Returns
    (region_meta with colorLabel replaced by colorId, palette list for
    manifest.json)."""
    unique_color_labels = sorted({r["colorLabel"] for r in region_meta.values()})

    label_to_merged: dict[int, int] = {}
    representative_labels: list[int] = []
    for label in unique_color_labels:
        color = palette[label].astype(float)
        match = next(
            (
                rep
                for rep in representative_labels
                if np.linalg.norm(color - palette[rep].astype(float)) < merge_threshold
            ),
            None,
        )
        if match is None:
            representative_labels.append(label)
            label_to_merged[label] = label
        else:
            label_to_merged[label] = match

    final_labels = sorted(set(label_to_merged.values()))
    color_label_to_id = {label: index + 1 for index, label in enumerate(final_labels)}

    palette_list = []
    for label in final_labels:
        r, g, b = (int(c) for c in palette[label])
        color_id = color_label_to_id[label]
        palette_list.append({
            "id": color_id,
            "hex": f"#{r:02X}{g:02X}{b:02X}",
            "colorNumber": color_id,
        })

    for region in region_meta.values():
        original_label = region.pop("colorLabel")
        region["colorId"] = color_label_to_id[label_to_merged[original_label]]

    return region_meta, palette_list
