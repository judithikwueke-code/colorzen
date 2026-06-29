class RegionInfo {
  const RegionInfo({
    required this.regionId,
    required this.colorId,
    required this.pixelCount,
    required this.centroidX,
    required this.centroidY,
  });

  final int regionId;
  final int colorId;
  final int pixelCount;
  final double centroidX;
  final double centroidY;

  factory RegionInfo.fromJson(int regionId, Map<String, dynamic> json) =>
      RegionInfo(
        regionId: regionId,
        colorId: json['colorId'] as int,
        pixelCount: json['pixelCount'] as int,
        centroidX: (json['centroidX'] as num).toDouble(),
        centroidY: (json['centroidY'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'colorId': colorId,
        'pixelCount': pixelCount,
        'centroidX': centroidX,
        'centroidY': centroidY,
      };
}
