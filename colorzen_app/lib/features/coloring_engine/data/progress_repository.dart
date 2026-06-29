import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local-only progress storage for v1 (no accounts, no cloud sync — see
/// ARCHITECTURE.md's MVP note). Keyed by the artwork's asset base path.
class ProgressRepository {
  String _keyFor(String assetBasePath) => 'progress:$assetBasePath';

  Future<Set<int>> loadFilledRegionIds(String assetBasePath) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyFor(assetBasePath));
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as List;
    return decoded.map((e) => e as int).toSet();
  }

  Future<void> saveFilledRegionIds(
    String assetBasePath,
    Set<int> filledRegionIds,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyFor(assetBasePath),
      jsonEncode(filledRegionIds.toList()),
    );
  }
}
