import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../domain/catalog_entry.dart';

class CatalogLoader {
  Future<List<CatalogEntry>> load() async {
    final raw = await rootBundle.loadString('assets/catalog/catalog_index.json');
    final decoded = jsonDecode(raw) as List;
    return decoded
        .map((e) => CatalogEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
