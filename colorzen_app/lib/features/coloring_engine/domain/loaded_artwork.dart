import 'artwork_manifest.dart';
import 'region_info.dart';

/// A decoded artwork ready for rendering: the manifest, a flat row-major
/// buffer of region IDs (one per pixel), and per-region metadata.
class LoadedArtwork {
  const LoadedArtwork({
    required this.manifest,
    required this.regionBuffer,
    required this.regions,
  });

  final ArtworkManifest manifest;

  /// Row-major, length == width * height. Value 0 means "no region"
  /// (background/outline pixel, never fillable).
  final List<int> regionBuffer;

  final Map<int, RegionInfo> regions;

  int regionIdAt(int x, int y) => regionBuffer[y * manifest.width + x];

  PaletteColor paletteColorFor(int colorId) =>
      manifest.palette.firstWhere((p) => p.id == colorId);
}
