import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/catalog_loader.dart';
import '../domain/catalog_entry.dart';

final catalogProvider = FutureProvider<List<CatalogEntry>>((ref) {
  return CatalogLoader().load();
});
