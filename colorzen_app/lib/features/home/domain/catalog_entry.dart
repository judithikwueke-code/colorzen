class CatalogEntry {
  const CatalogEntry({
    required this.slug,
    required this.title,
    required this.category,
    required this.difficulty,
  });

  final String slug;
  final String title;
  final String category;
  final String difficulty;

  String get assetBasePath => 'assets/catalog/$slug';
  String get previewAssetPath => '$assetBasePath/preview.png';

  factory CatalogEntry.fromJson(Map<String, dynamic> json) => CatalogEntry(
        slug: json['slug'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        difficulty: json['difficulty'] as String,
      );
}
