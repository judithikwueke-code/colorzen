import cv2
import numpy as np
from scipy.ndimage import distance_transform_edt


def detect_regions(
    label_image: np.ndarray,
    min_region_pixels: int | None = None,
) -> tuple[np.ndarray, dict]:
    """Connected-component labeling per color cluster, dropping/merging
    components smaller than min_region_pixels into their nearest neighbor.
    Defaults to ~0.3% of the image area, since smaller slivers (typically
    blended-edge artifacts from noise reduction, not real shapes) end up too
    small to tap on a touchscreen even if kept as their own region/color.
    Returns (region_id_image HxW, region_id -> {colorLabel, pixelCount,
    centroidX, centroidY})."""
    height, width = label_image.shape
    if min_region_pixels is None:
        min_region_pixels = max(60, int(height * width * 0.003))
    region_id_image = np.zeros((height, width), dtype=np.int32)
    region_meta: dict[int, dict] = {}
    next_region_id = 1

    num_color_labels = int(label_image.max()) + 1
    for color_label in range(num_color_labels):
        mask = (label_image == color_label).astype(np.uint8)
        num_components, components = cv2.connectedComponents(mask, connectivity=8)
        for component_id in range(1, num_components):
            component_mask = components == component_id
            pixel_count = int(component_mask.sum())
            if pixel_count < min_region_pixels:
                continue

            ys, xs = np.where(component_mask)
            region_id_image[component_mask] = next_region_id
            region_meta[next_region_id] = {
                "colorLabel": color_label,
                "pixelCount": pixel_count,
                "centroidX": float(xs.mean()),
                "centroidY": float(ys.mean()),
            }
            next_region_id += 1

    region_id_image = _fill_dropped_pixels(region_id_image)
    _recompute_pixel_counts(region_id_image, region_meta)
    return region_id_image, region_meta


def _fill_dropped_pixels(region_id_image: np.ndarray) -> np.ndarray:
    """Propagates the nearest assigned region ID into pixels left at 0
    after dropping sub-threshold components, so every pixel ends up
    belonging to some region."""
    unassigned = region_id_image == 0
    if not unassigned.any():
        return region_id_image
    _, indices = distance_transform_edt(unassigned, return_indices=True)
    return region_id_image[tuple(indices)]


def _recompute_pixel_counts(region_id_image: np.ndarray, region_meta: dict) -> None:
    for region_id, meta in region_meta.items():
        meta["pixelCount"] = int((region_id_image == region_id).sum())
