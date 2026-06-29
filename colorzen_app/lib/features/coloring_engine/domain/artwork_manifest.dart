class PaletteColor {
  const PaletteColor({
    required this.id,
    required this.hex,
    required this.colorNumber,
  });

  final int id;
  final String hex;
  final int colorNumber;

  factory PaletteColor.fromJson(Map<String, dynamic> json) => PaletteColor(
        id: json['id'] as int,
        hex: json['hex'] as String,
        colorNumber: json['colorNumber'] as int,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'hex': hex,
        'colorNumber': colorNumber,
      };
}

class ArtworkManifest {
  const ArtworkManifest({
    required this.width,
    required this.height,
    required this.difficulty,
    required this.palette,
  });

  final int width;
  final int height;
  final String difficulty;
  final List<PaletteColor> palette;

  factory ArtworkManifest.fromJson(Map<String, dynamic> json) =>
      ArtworkManifest(
        width: json['width'] as int,
        height: json['height'] as int,
        difficulty: json['difficulty'] as String,
        palette: (json['palette'] as List)
            .map((e) => PaletteColor.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'width': width,
        'height': height,
        'difficulty': difficulty,
        'palette': palette.map((p) => p.toJson()).toList(),
      };
}
