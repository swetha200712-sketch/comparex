import 'package:shared_preferences/shared_preferences.dart';

/// Persists saved/favourite scheme IDs locally on the device.
class LocalStorageService {
  LocalStorageService._();

  static const String _savedSchemesKey = 'comparex_saved_scheme_ids';

  static Future<Set<String>> loadSavedSchemes({
    Set<String> fallback = const {'pm-jay'},
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_savedSchemesKey);
      if (list == null) return Set<String>.from(fallback);
      return list.toSet();
    } catch (_) {
      return Set<String>.from(fallback);
    }
  }

  static Future<void> saveSchemes(Set<String> schemeIds) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_savedSchemesKey, schemeIds.toList());
    } catch (_) {
      // Ignore local storage errors gracefully
    }
  }
}
