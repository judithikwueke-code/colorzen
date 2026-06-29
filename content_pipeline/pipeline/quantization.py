import numpy as np
from sklearn.cluster import KMeans

DIFFICULTY_COLOR_COUNTS = {
    "easy": 10,
    "medium": 20,
    "hard": 40,
    "expert": 80,
}


def quantize(image: np.ndarray, difficulty: str) -> tuple[np.ndarray, np.ndarray]:
    """K-Means color quantization. Returns (label_image HxW cluster index,
    palette Nx3 RGB array), per the difficulty tier's color count."""
    color_count = DIFFICULTY_COLOR_COUNTS[difficulty]
    height, width = image.shape[:2]
    pixels = image.reshape(-1, 3).astype(np.float32)

    kmeans = KMeans(n_clusters=color_count, n_init=4, random_state=42)
    labels = kmeans.fit_predict(pixels)
    palette = kmeans.cluster_centers_.clip(0, 255).astype(np.uint8)
    label_image = labels.reshape(height, width)
    return label_image, palette
