import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  static const String _keyPrefix = 'ai_calorie_tracker_v1_';
  static const String _tourPrefix = 'ai_calorie_tracker_tour_';
  static const String _pendingTourKey = '${_tourPrefix}pending_new_user';

  Future<void> saveJson(String key, Object value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_keyPrefix$key', jsonEncode(value));
  }

  Future<dynamic> readJson(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_keyPrefix$key');
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> setPendingNewUserTour(bool pending) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pendingTourKey, pending);
  }

  Future<bool> isPendingNewUserTour() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_pendingTourKey) ?? false;
  }

  Future<void> setTourCompleted(String userKey, bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    final normalized = userKey.trim().toLowerCase();
    await prefs.setBool('${_tourPrefix}done_$normalized', completed);
  }

  Future<bool> isTourCompleted(String userKey) async {
    final prefs = await SharedPreferences.getInstance();
    final normalized = userKey.trim().toLowerCase();
    return prefs.getBool('${_tourPrefix}done_$normalized') ?? false;
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_keyPrefix)).toList();
    for (final key in keys) {
      await prefs.remove(key);
    }
  }
}
