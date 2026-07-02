import os
import time

import requests

MODEL = "black-forest-labs/flux-schnell"
API_BASE = "https://api.replicate.com/v1"


class ReplicateError(RuntimeError):
    pass


def _headers() -> dict:
    token = os.environ.get("REPLICATE_API_TOKEN")
    if not token:
        raise ReplicateError(
            "REPLICATE_API_TOKEN is not set in the environment. Set it before "
            "running generation — never hardcode it in source."
        )
    return {"Authorization": f"Bearer {token}", "Content-Type": "application/json"}


def generate_image(prompt: str, timeout_seconds: int = 90) -> bytes:
    """Runs a single Flux Schnell text-to-image prediction and returns the
    resulting PNG/JPEG bytes."""
    response = requests.post(
        f"{API_BASE}/models/{MODEL}/predictions",
        headers=_headers(),
        json={"input": {"prompt": prompt, "output_format": "png"}},
        timeout=30,
    )
    response.raise_for_status()
    prediction = response.json()

    get_url = prediction["urls"]["get"]
    deadline = time.time() + timeout_seconds
    while time.time() < deadline:
        poll = requests.get(get_url, headers=_headers(), timeout=30)
        poll.raise_for_status()
        prediction = poll.json()
        status = prediction["status"]
        if status == "succeeded":
            output = prediction["output"]
            image_url = output[0] if isinstance(output, list) else output
            image_response = requests.get(image_url, timeout=60)
            image_response.raise_for_status()
            return image_response.content
        if status == "failed" or status == "canceled":
            raise ReplicateError(f"Prediction {status}: {prediction.get('error')}")
        time.sleep(2)

    raise ReplicateError(f"Prediction did not finish within {timeout_seconds}s")
