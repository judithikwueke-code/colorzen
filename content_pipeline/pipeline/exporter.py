import json
from pathlib import Path


def export_artwork(
    output_dir: Path,
    width: int,
    height: int,
    difficulty: str,
    palette_list: list,
    regions_export: list,
) -> None:
    output_dir.mkdir(parents=True, exist_ok=True)
    manifest = {
        "width": width,
        "height": height,
        "difficulty": difficulty,
        "palette": palette_list,
        "regions": regions_export,
    }
    (output_dir / "manifest.json").write_text(json.dumps(manifest))
