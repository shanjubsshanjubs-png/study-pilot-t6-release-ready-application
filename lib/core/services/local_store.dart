import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper around SharedPreferences (localStorage on the web).
/// Every method is safe to call before [init]; it simply does nothing.
class LocalStore {
  LocalStore._();

  static final LocalStore instance = LocalStore._();

  static const String tasksKey = 'tasks_v1';
  static const String syncQueueKey = 'sync_queue_v1';
  static const String remoteCacheKey = 'remote_cache_v1';
  static const String remoteUpdatedKey = 'remote_updated';
  static const String notificationsKey = 'notifications_v1';
  static const String remindersEnabledKey = 'reminders_enabled';
  static const String leadMinutesKey = 'reminder_lead_minutes';
  static const String lastSyncedKey = 'last_synced';

  SharedPreferences? _prefs;

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      _prefs = null;
    }
  }

  List<Map<String, dynamic>>? readList(String key) {
    final raw = _prefs?.getString(key);
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw);
      if (data is List) {
        return data.whereType<Map<String, dynamic>>().toList();
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> writeList(String key, List<Map<String, dynamic>> value) async {
    await _prefs?.setString(key, jsonEncode(value));
  }

  String? readString(String key) => _prefs?.getString(key);

  Future<void> writeString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  bool? readBool(String key) => _prefs?.getBool(key);

  Future<void> writeBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  int? readInt(String key) => _prefs?.getInt(key);

  Future<void> writeInt(String key, int value) async {
    await _prefs?.setInt(key, value);
  }
}
