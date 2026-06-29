import cv2
import numpy as np


def preprocess(image: np.ndarray) -> np.ndarray:
    """Smooths small-detail noise before quantization so K-Means clusters
    on broad color regions instead of per-pixel noise/grain."""
    return cv2.bilateralFilter(image, d=9, sigmaColor=40, sigmaSpace=40)
