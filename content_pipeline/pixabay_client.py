import os

import requests

API_URL = "https://pixabay.com/api/"


class PixabayError(RuntimeError):
    pass


def _api_key() -> str:
    key = os.environ.get("PIXABAY_API_KEY")
    if not key:
        raise PixabayError("PIXABAY_API_KEY is not set in the environment.")
    return key


def fetch_image(query: str) -> bytes:
    """Searches Pixabay for an illustration/vector matching query (these
    quantize far better than photos for color-by-number) and returns the
    image bytes, falling back to any image type if no illustration exists."""
    for image_type in ("illustration", "vector", "all"):
        response = requests.get(API_URL, params={
            "key": _api_key(),
            "q": query,
            "image_type": image_type,
            "safesearch": "true",
            "per_page": 5,
        }, timeout=30)
        response.raise_for_status()
        hits = response.json().get("hits", [])
        if hits:
            image_response = requests.get(hits[0]["largeImageURL"], timeout=60)
            image_response.raise_for_status()
            return image_response.content

    raise PixabayError(f"No results for '{query}' in any image type")
