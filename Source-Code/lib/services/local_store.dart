import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Offline-first key/value store backed by [SharedPreferences].
///
/// Everything CaregiverCare remembers between launches is stored on the device
/// as JSON or primitive values. Nothing is uploaded to a server.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStore> open() async {
    return LocalStore(await SharedPreferences.getInstance());
  }

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  bool? getBool(String key) => _prefs.getBool(key);

  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  int? getInt(String key) => _prefs.getInt(key);

  Future<void> setInt(String key, int value) => _prefs.setInt(key, value);

  /// Decodes a JSON array of objects. Returns an empty list when the value is
  /// missing or corrupted so a bad write can never crash the app.
  List<Map<String, dynamic>> getJsonList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map) Map<String, dynamic>.from(item),
      ];
    } on FormatException {
      return const [];
    }
  }

  /// Convenience wrapper that also exposes whether a key has been written.
  bool hasKey(String key) => _prefs.containsKey(key);

  Future<void> setJsonList(String key, List<Map<String, dynamic>> value) =>
      _prefs.setString(key, jsonEncode(value));

  Future<void> remove(String key) => _prefs.remove(key);
}
