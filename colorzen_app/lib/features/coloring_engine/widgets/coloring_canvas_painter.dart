import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../domain/loaded_artwork.dart';

/// Renders the current fill state of an artwork. Builds a full-resolution
/// pixel buffer on every repaint, which is fine for the small hand-authored
/// MVP test artwork; large pipeline-generated artworks will need the tiled,
/// partial-repaint renderer described in ARCHITECTURE.md before they ship.
class ColoringCanvasPainter extends CustomPainter {
  ColoringCanvasPainter({
    required this.artwork,
    required this.filledRegionIds,
    required this.image,
  });

  final LoadedArtwork artwork;
  final Set<int> filledRegionIds;
  final ui.Image image;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImage(image, Offset.zero, Paint());

    for (final region in artwork.regions.values) {
      if (filledRegionIds.contains(region.regionId)) continue;
      final palette = artwork.paletteColorFor(region.colorId);
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${palette.colorNumber}',
          style: const TextStyle(
            color: Colors.black54,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(
          region.centroidX - textPainter.width / 2,
          region.centroidY - textPainter.height / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ColoringCanvasPainter oldDelegate) {
    return oldDelegate.image != image;
  }
}

/// Builds a [ui.Image] from the artwork's current fill state: filled
/// regions show their true color, unfilled regions show a light neutral
/// tint so the outline shape is still visible.
Future<ui.Image> renderArtworkImage(
  LoadedArtwork artwork,
  Set<int> filledRegionIds,
) {
  final width = artwork.manifest.width;
  final height = artwork.manifest.height;
  final pixels = Uint8ListSink(width * height * 4);

  bool isBoundary(int x, int y, int regionId) {
    final hasRight = x + 1 < width;
    final hasDown = y + 1 < height;
    if (hasRight && artwork.regionBuffer[y * width + (x + 1)] != regionId) {
      return true;
    }
    if (hasDown && artwork.regionBuffer[(y + 1) * width + x] != regionId) {
      return true;
    }
    return false;
  }

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = y * width + x;
      final regionId = artwork.regionBuffer[i];
      Color color;
      if (regionId == 0) {
        color = Colors.white;
      } else if (isBoundary(x, y, regionId)) {
        color = Colors.black87;
      } else if (filledRegionIds.contains(regionId)) {
        final region = artwork.regions[regionId];
        final palette = region == null
            ? null
            : artwork.paletteColorFor(region.colorId);
        color = palette == null
            ? Colors.grey
            : Color(
                int.parse(palette.hex.substring(1), radix: 16) | 0xFF000000);
      } else {
        color = Colors.grey.shade300;
      }
      pixels.setPixel(i, color);
    }
  }

  final completer = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    pixels.bytes,
    width,
    height,
    ui.PixelFormat.rgba8888,
    completer.complete,
  );
  return completer.future;
}

class Uint8ListSink {
  Uint8ListSink(int length) : bytes = Uint8List(length);

  final Uint8List bytes;

  void setPixel(int pixelIndex, Color color) {
    final offset = pixelIndex * 4;
    bytes[offset] = (color.r * 255).round();
    bytes[offset + 1] = (color.g * 255).round();
    bytes[offset + 2] = (color.b * 255).round();
    bytes[offset + 3] = 255;
  }
}
