import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;

import '../domain/artwork_manifest.dart';
import '../domain/loaded_artwork.dart';
import '../domain/region_info.dart';

/// Loads a hand-authored or pipeline-generated artwork from app assets.
/// [assetBasePath] is the folder containing manifest.json, regions.png,
/// and region_index.json (e.g. "assets/artworks/test_1").
class ArtworkLoader {
  Future<LoadedArtwork> load(String assetBasePath) async {
    final manifestJson = jsonDecode(
      await rootBundle.loadString('$assetBasePath/manifest.json'),
    ) as Map<String, dynamic>;
    final manifest = ArtworkManifest.fromJson(manifestJson);

    final regionIndexJson = jsonDecode(
      await rootBundle.loadString('$assetBasePath/region_index.json'),
    ) as Map<String, dynamic>;
    final regions = regionIndexJson.map(
      (key, value) => MapEntry(
        int.parse(key),
        RegionInfo.fromJson(int.parse(key), value as Map<String, dynamic>),
      ),
    );

    final pngBytes = await rootBundle.load('$assetBasePath/regions.png');
    final decoded = img.decodePng(pngBytes.buffer.asUint8List());
    if (decoded == null) {
      throw FormatException('Could not decode regions.png at $assetBasePath');
    }

    final buffer = List<int>.filled(manifest.width * manifest.height, 0);
    for (var y = 0; y < manifest.height; y++) {
      for (var x = 0; x < manifest.width; x++) {
        buffer[y * manifest.width + x] = decoded.getPixel(x, y).r.toInt();
      }
    }

    return LoadedArtwork(
      manifest: manifest,
      regionBuffer: buffer,
      regions: regions,
    );
  }
}
