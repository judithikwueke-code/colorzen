import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../domain/artwork_manifest.dart';
import '../domain/loaded_artwork.dart';
import '../domain/vector_region.dart';

/// Loads a pipeline-generated artwork from app assets. [assetBasePath] is
/// the folder containing a single manifest.json with width/height/palette
/// and the regions' simplified vector polygons (e.g. "assets/catalog/fox").
class ArtworkLoader {
  Future<LoadedArtwork> load(String assetBasePath) async {
    final json = jsonDecode(
      await rootBundle.loadString('$assetBasePath/manifest.json'),
    ) as Map<String, dynamic>;

    final manifest = ArtworkManifest.fromJson(json);
    final regions = <int, VectorRegion>{};
    for (final regionJson in json['regions'] as List) {
      final region = VectorRegion.fromJson(regionJson as Map<String, dynamic>);
      regions[region.regionId] = region;
    }

    return LoadedArtwork(manifest: manifest, regions: regions);
  }
}
