import 'package:flutter/material.dart';

import 'region_polygon.dart';

class VectorRegion {
  VectorRegion({
    required this.regionId,
    required this.colorId,
    required this.labelPosition,
    required this.polygons,
  });

  final int regionId;
  final int colorId;
  final Offset labelPosition;
  final List<RegionPolygon> polygons;

  /// Built once and cached: a region rarely has more than a handful of
  /// polygon pieces, but a path is rebuilt on every hit-test otherwise.
  late final Path path = _buildPath();

  Path _buildPath() {
    final path = Path()..fillType = PathFillType.evenOdd;
    for (final polygon in polygons) {
      if (polygon.exterior.isNotEmpty) {
        path.addPolygon(polygon.exterior, true);
      }
      for (final hole in polygon.holes) {
        path.addPolygon(hole, true);
      }
    }
    return path;
  }

  factory VectorRegion.fromJson(Map<String, dynamic> json) => VectorRegion(
        regionId: json['id'] as int,
        colorId: json['colorId'] as int,
        labelPosition: Offset(
          (json['labelX'] as num).toDouble(),
          (json['labelY'] as num).toDouble(),
        ),
        polygons: (json['polygons'] as List)
            .map((p) => RegionPolygon.fromJson(p as Map<String, dynamic>))
            .toList(),
      );
}
