import argparse
from pathlib import Path

import cv2

from pipeline.exporter import export_artwork
from pipeline.numbering import assign_palette_and_numbers
from pipeline.preprocessing import preprocess
from pipeline.quantization import DIFFICULTY_COLOR_COUNTS, quantize
from pipeline.region_detection import detect_regions


def _resize_to_max_dimension(image, max_dimension: int):
    height, width = image.shape[:2]
    scale = max_dimension / max(height, width)
    if scale >= 1:
        return image
    new_size = (int(width * scale), int(height * scale))
    return cv2.resize(image, new_size, interpolation=cv2.INTER_AREA)


def convert(image_path: str, output_dir: str, difficulty: str, max_dimension: int) -> None:
    image = cv2.imread(image_path)
    if image is None:
        raise SystemExit(f"Could not read image: {image_path}")
    image = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
    image = _resize_to_max_dimension(image, max_dimension)

    preprocessed = preprocess(image)
    label_image, palette = quantize(preprocessed, difficulty)
    region_id_image, region_meta = detect_regions(label_image)
    region_meta, palette_list = assign_palette_and_numbers(region_meta, palette)

    height, width = region_id_image.shape
    export_artwork(
        Path(output_dir), width, height, difficulty, palette_list, region_id_image, region_meta
    )
    print(
        f"Exported {len(region_meta)} regions, {len(palette_list)} colors "
        f"({width}x{height}) to {output_dir}"
    )


def main() -> None:
    parser = argparse.ArgumentParser(description="Convert a photo into a ColorZen artwork.")
    parser.add_argument("image_path")
    parser.add_argument("output_dir")
    parser.add_argument("--difficulty", choices=DIFFICULTY_COLOR_COUNTS.keys(), default="easy")
    parser.add_argument("--max-dimension", type=int, default=500)
    args = parser.parse_args()
    convert(args.image_path, args.output_dir, args.difficulty, args.max_dimension)


if __name__ == "__main__":
    main()
