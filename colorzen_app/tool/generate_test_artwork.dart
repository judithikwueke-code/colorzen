// Dev-only script: hand-authors a tiny test artwork (manifest.json,
// regions.png, region_index.json) so the coloring engine can be built and
// tested before the real Python content pipeline exists. Run with:
//   dart run tool/generate_test_artwork.dart
import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;

const _width = 200;
const _height = 200;

const _palette = [
  {'id': 1, 'hex': '#E57373', 'colorNumber': 1},
  {'id': 2, 'hex': '#64B5F6', 'colorNumber': 2},
  {'id': 3, 'hex': '#81C784', 'colorNumber': 3},
  {'id': 4, 'hex': '#FFD54F', 'colorNumber': 4},
];

int _regionForPixel(int x, int y) {
  final left = x < _width ~/ 2;
  final top = y < _height ~/ 2;
  if (left && top) return 1;
  if (!left && top) return 2;
  if (left && !top) return 3;
  return 4;
}

Future<void> main() async {
  final outDir = Directory('assets/artworks/test_1');
  await outDir.create(recursive: true);

  final regionImage = img.Image(
    width: _width,
    height: _height,
    numChannels: 1,
  );
  final pixelCounts = <int, int>{};
  final xSums = <int, int>{};
  final ySums = <int, int>{};

  for (var y = 0; y < _height; y++) {
    for (var x = 0; x < _width; x++) {
      final regionId = _regionForPixel(x, y);
      regionImage.setPixelRgb(x, y, regionId, 0, 0);
      pixelCounts[regionId] = (pixelCounts[regionId] ?? 0) + 1;
      xSums[regionId] = (xSums[regionId] ?? 0) + x;
      ySums[regionId] = (ySums[regionId] ?? 0) + y;
    }
  }

  final pngBytes = img.encodePng(regionImage);
  await File('${outDir.path}/regions.png').writeAsBytes(pngBytes);

  final manifest = {
    'width': _width,
    'height': _height,
    'difficulty': 'easy',
    'palette': _palette,
  };
  await File('${outDir.path}/manifest.json')
      .writeAsString(jsonEncode(manifest));

  final regionIndex = {
    for (final entry in pixelCounts.entries)
      '${entry.key}': {
        'colorId': entry.key,
        'pixelCount': entry.value,
        'centroidX': xSums[entry.key]! / entry.value,
        'centroidY': ySums[entry.key]! / entry.value,
      },
  };
  await File('${outDir.path}/region_index.json')
      .writeAsString(jsonEncode(regionIndex));

  stdout.writeln('Wrote test artwork to ${outDir.path}');
}
