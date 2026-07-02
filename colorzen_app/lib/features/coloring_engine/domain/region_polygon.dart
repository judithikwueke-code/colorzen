import 'package:flutter/material.dart';

/// A simplified vector polygon (Shapely-smoothed, not raw pixel boundary)
/// for one piece of a region, with optional holes for donut-shaped areas
/// (e.g. a bicycle wheel's open frame triangle).
class RegionPolygon {
  const RegionPolygon({required this.exterior, required this.holes});

  final List<Offset> exterior;
  final List<List<Offset>> holes;

  factory RegionPolygon.fromJson(Map<String, dynamic> json) {
    return RegionPolygon(
      exterior: _toOffsets(json['exterior'] as List),
      holes: (json['holes'] as List)
          .map((hole) => _toOffsets(hole as List))
          .toList(),
    );
  }

  static List<Offset> _toOffsets(List points) {
    return points.map((point) {
      final coords = point as List;
      return Offset((coords[0] as num).toDouble(), (coords[1] as num).toDouble());
    }).toList();
  }
}
