import cv2
import numpy as np
from shapely.geometry import Polygon

SIMPLIFY_TOLERANCE = 2.0


def vectorize_region(region_id_image: np.ndarray, region_id: int) -> list[dict]:
    """Extracts a region's boundary as one or more simplified polygons
    (with holes where applicable) via contour finding + Shapely
    simplification. Replaces jagged pixel-level edges with smooth lines —
    plain raster region boundaries look rough/fractal at any zoom level,
    which is part of why early conversions looked rougher than the source
    illustration. Returns a list of {"exterior": [[x,y],...], "holes": [...],
    "area": float} dicts (a region can have multiple disconnected pieces
    after the small-region merge step)."""
    mask = (region_id_image == region_id).astype(np.uint8)
    contours, hierarchy = cv2.findContours(mask, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_SIMPLE)
    if not contours:
        return []
    hierarchy = hierarchy[0]

    polygons = []
    for i, contour in enumerate(contours):
        if hierarchy[i][3] != -1:
            continue  # holes are attached to their parent below, not standalone
        if len(contour) < 3:
            continue

        exterior = contour.reshape(-1, 2).tolist()
        holes = []
        child = hierarchy[i][2]
        while child != -1:
            hole_contour = contours[child]
            if len(hole_contour) >= 3:
                holes.append(hole_contour.reshape(-1, 2).tolist())
            child = hierarchy[child][0]

        try:
            polygon = Polygon(exterior, holes)
            if not polygon.is_valid:
                polygon = polygon.buffer(0)
            simplified = polygon.simplify(SIMPLIFY_TOLERANCE, preserve_topology=True)
        except Exception:
            continue

        if simplified.is_empty or simplified.area < 1:
            continue

        pieces = [simplified] if simplified.geom_type == "Polygon" else list(simplified.geoms)
        for piece in pieces:
            if piece.is_empty or piece.area < 1:
                continue
            polygons.append({
                "exterior": [[round(x, 1), round(y, 1)] for x, y in piece.exterior.coords],
                "holes": [
                    [[round(x, 1), round(y, 1)] for x, y in ring.coords]
                    for ring in piece.interiors
                ],
                "area": piece.area,
            })

    return polygons


def representative_point(polygons: list[dict]) -> tuple[float, float]:
    """A point guaranteed inside the largest polygon piece of a region —
    robust label placement for concave/multi-part shapes, unlike a plain
    coordinate-mean centroid."""
    if not polygons:
        return (0.0, 0.0)
    largest = max(polygons, key=lambda p: p["area"])
    polygon = Polygon(largest["exterior"], largest["holes"])
    point = polygon.representative_point()
    return (point.x, point.y)
