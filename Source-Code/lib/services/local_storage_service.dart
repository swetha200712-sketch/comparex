import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scheme.dart';

/// Represents a saved side-by-side comparison session.
class ComparisonHistoryEntry {
  const ComparisonHistoryEntry({
    required this.schemeIds,
    required this.schemeNames,
    required this.timestamp,
  });

  final List<String> schemeIds;
  final List<String> schemeNames;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'schemeIds': schemeIds,
        'schemeNames': schemeNames,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ComparisonHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ComparisonHistoryEntry(
      schemeIds: List<String>.from(json['schemeIds'] as List? ?? const []),
      schemeNames: List<String>.from(json['schemeNames'] as List? ?? const []),
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

/// Persists user profile details, saved schemes, active comparison selection,
/// comparison history, and document checklists locally on the device.
class LocalStorageService {
  LocalStorageService._();

  static const String _savedSchemesKey = 'comparex_saved_scheme_ids';
  static const String _compareIdsKey = 'comparex_compare_scheme_ids';
  static const String _profileKey = 'comparex_citizen_profile';
  static const String _historyKey = 'comparex_comparison_history';
  static const String _checkedDocsPrefix = 'comparex_docs_';

  // --- Profile Details ---
  static Future<CitizenProfile> loadProfile({
    CitizenProfile fallback = const CitizenProfile(),
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_profileKey);
      if (raw == null || raw.isEmpty) return fallback;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return CitizenProfile(
        name: (map['name'] as String?) ?? fallback.name,
        age: (map['age'] as num?)?.toInt() ?? fallback.age,
        gender: (map['gender'] as String?) ?? fallback.gender,
        occupation: (map['occupation'] as String?) ?? fallback.occupation,
        annualIncome: (map['annualIncome'] as num?)?.toDouble() ?? fallback.annualIncome,
        state: (map['state'] as String?) ?? fallback.state,
        district: (map['district'] as String?) ?? fallback.district,
        location: (map['location'] as String?) ?? fallback.location,
        familySize: (map['familySize'] as num?)?.toInt() ?? fallback.familySize,
      );
    } catch (_) {
      return fallback;
    }
  }

  static Future<void> saveProfile(CitizenProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'name': profile.name,
        'age': profile.age,
        'gender': profile.gender,
        'occupation': profile.occupation,
        'annualIncome': profile.annualIncome,
        'state': profile.state,
        'district': profile.district,
        'location': profile.location,
        'familySize': profile.familySize,
      });
      await prefs.setString(_profileKey, payload);
    } catch (_) {
      // Ignore local storage errors gracefully
    }
  }

  // --- Saved / Favourite Schemes ---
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

  // --- Selected Compare IDs ---
  static Future<Set<String>> loadCompareIds({
    Set<String> fallback = const {'pm-jay', 'pmay'},
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_compareIdsKey);
      if (list == null) return Set<String>.from(fallback);
      return list.take(3).toSet();
    } catch (_) {
      return Set<String>.from(fallback);
    }
  }

  static Future<void> saveCompareIds(Set<String> compareIds) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_compareIdsKey, compareIds.take(3).toList());
    } catch (_) {
      // Ignore local storage errors gracefully
    }
  }

  // --- Comparison History ---
  static Future<List<ComparisonHistoryEntry>> loadComparisonHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getStringList(_historyKey);
      if (rawList == null) return <ComparisonHistoryEntry>[];
      return rawList
          .map((item) => ComparisonHistoryEntry.fromJson(jsonDecode(item) as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <ComparisonHistoryEntry>[];
    }
  }

  static Future<void> saveComparisonHistory(List<ComparisonHistoryEntry> entries) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = entries.take(15).map((e) => jsonEncode(e.toJson())).toList();
      await prefs.setStringList(_historyKey, encoded);
    } catch (_) {
      // Ignore local storage errors gracefully
    }
  }

  // --- Required Document Checklists ---
  static Future<Set<String>> loadCheckedDocs(String schemeId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('$_checkedDocsPrefix$schemeId');
      return list == null ? <String>{} : list.toSet();
    } catch (_) {
      return <String>{};
    }
  }

  static Future<void> saveCheckedDocs(String schemeId, Set<String> docs) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('$_checkedDocsPrefix$schemeId', docs.toList());
    } catch (_) {
      // Ignore local storage errors gracefully
    }
  }
}
