import 'package:flutter/material.dart';

import '../domain/loaded_artwork.dart';

const _unfilledColor = Color(0xFFE0E0E0);
const _strokeColor = Colors.black87;

/// Draws each region as a vector path (Shapely-simplified, smooth edges —
/// not a decoded raster buffer): fills first, then strokes on top so every
/// boundary stays crisp regardless of fill order, then number labels for
/// unfilled regions last.
class ColoringCanvasPainter extends CustomPainter {
  ColoringCanvasPainter({
    required this.artwork,
    required this.filledRegionIds,
  });

  final LoadedArtwork artwork;
  final Set<int> filledRegionIds;

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = _strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final region in artwork.regions.values) {
      final isFilled = filledRegionIds.contains(region.regionId);
      final fillColor = isFilled
          ? _colorFromHex(artwork.paletteColorFor(region.colorId).hex)
          : _unfilledColor;
      canvas.drawPath(region.path, Paint()..color = fillColor);
    }

    for (final region in artwork.regions.values) {
      canvas.drawPath(region.path, strokePaint);
    }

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
        region.labelPosition -
            Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  Color _colorFromHex(String hex) =>
      Color(int.parse(hex.substring(1), radix: 16) | 0xFF000000);

  @override
  bool shouldRepaint(covariant ColoringCanvasPainter oldDelegate) {
    return oldDelegate.filledRegionIds != filledRegionIds ||
        oldDelegate.artwork != artwork;
  }
}
