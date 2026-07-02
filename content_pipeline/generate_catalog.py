import json
from pathlib import Path

from convert import convert
from pixabay_client import PixabayError, fetch_image
from prompts import PROMPTS

GENERATED_DIR = Path("generated")
CATALOG_DIR = Path("output/catalog")


def run(limit: int | None = None) -> None:
    GENERATED_DIR.mkdir(parents=True, exist_ok=True)
    CATALOG_DIR.mkdir(parents=True, exist_ok=True)

    catalog_index = []
    entries = PROMPTS[:limit] if limit else PROMPTS

    for entry in entries:
        slug = entry["slug"]
        image_path = GENERATED_DIR / f"{slug}.png"
        artwork_dir = CATALOG_DIR / slug

        try:
            if not image_path.exists():
                print(f"Fetching: {slug} ({entry['title']})")
                image_bytes = fetch_image(entry["query"])
                image_path.write_bytes(image_bytes)

            print(f"Converting: {slug}")
            convert(str(image_path), str(artwork_dir), entry["difficulty"], 600)

            catalog_index.append({
                "slug": slug,
                "title": entry["title"],
                "category": entry["category"],
                "difficulty": entry["difficulty"],
            })
        except PixabayError as error:
            print(f"  SKIPPED {slug}: {error}")
        except ValueError as error:
            print(f"  SKIPPED {slug} (conversion): {error}")

    (CATALOG_DIR / "catalog_index.json").write_text(json.dumps(catalog_index, indent=2))
    print(f"\nDone: {len(catalog_index)}/{len(entries)} artworks in {CATALOG_DIR}")


if __name__ == "__main__":
    import sys

    limit_arg = int(sys.argv[1]) if len(sys.argv) > 1 else None
    run(limit_arg)
