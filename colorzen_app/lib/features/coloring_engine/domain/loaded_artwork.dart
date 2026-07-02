import 'package:flutter/material.dart';

import 'artwork_manifest.dart';
import 'vector_region.dart';

/// A decoded artwork ready for rendering: the manifest plus its regions,
/// each carrying simplified vector polygons (not a raster pixel buffer).
class LoadedArtwork {
  const LoadedArtwork({
    required this.manifest,
    required this.regions,
  });

  final ArtworkManifest manifest;
  final Map<int, VectorRegion> regions;

  PaletteColor paletteColorFor(int colorId) =>
      manifest.palette.firstWhere((p) => p.id == colorId);

  /// The topmost region whose path contains [point], or null if the tap
  /// landed outside every region (shouldn't normally happen since regions
  /// tile the whole canvas, but simplification can leave tiny gaps).
  VectorRegion? regionAt(Offset point) {
    for (final region in regions.values) {
      if (region.path.contains(point)) return region;
    }
    return null;
  }
}
