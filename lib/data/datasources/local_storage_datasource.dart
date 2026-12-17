import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/errors/failures.dart';

/// Thin wrapper over shared_preferences — the app's only storage.
/// On web this persists to browser localStorage; on native platforms to
/// the platform preferences store. Values are JSON documents.
class LocalStorageDataSource {
  LocalStorageDataSource(this._prefs);

  final SharedPreferences _prefs;

  /// Reads and decodes a JSON object, or returns null when absent.
  /// Corrupt data surfaces as a [StorageFailure] instead of crashing.
  Map<String, dynamic>? readObject(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      throw const StorageFailure('Stored value is not a JSON object.');
    } on FormatException catch (e) {
      throw StorageFailure('Corrupt stored data for "$key": ${e.message}');
    }
  }

  /// Reads and decodes a JSON array of objects (empty when absent).
  List<Map<String, dynamic>> readObjectList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
      throw const StorageFailure('Stored value is not a JSON array.');
    } on FormatException catch (e) {
      throw StorageFailure('Corrupt stored data for "$key": ${e.message}');
    }
  }

  Future<void> writeJson(String key, Object? value) async {
    final ok = await _prefs.setString(key, jsonEncode(value));
    if (!ok) throw StorageFailure('Could not write "$key" to local storage.');
  }

  Future<void> remove(String key) => _prefs.remove(key);

  bool contains(String key) => _prefs.containsKey(key);
}
