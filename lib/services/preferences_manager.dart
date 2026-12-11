import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_preferences.dart';

class PreferencesManager {
  PreferencesManager._();
  static final PreferencesManager instance = PreferencesManager._();
  static const String _storageKey = 'user_preferences_v1';
  UserPreferences _current = const UserPreferences();

  UserPreferences get current => _current;

  Future<UserPreferences> loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) {
        _current = UserPreferences.defaults();
        await savePreferences(_current);
      } else {
        _current = UserPreferences.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      }
      return _current;
    } catch (error) {
      throw Exception('Не вдалося завантажити налаштування: $error');
    }
  }

  Future<void> savePreferences(UserPreferences preferences) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(preferences.toJson()));
      _current = preferences;
    } catch (error) {
      throw Exception('Не вдалося зберегти налаштування: $error');
    }
  }

  Future<void> updatePreferences(UserPreferences preferences) =>
      savePreferences(preferences);

  Future<void> deletePreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
      _current = UserPreferences.defaults();
    } catch (error) {
      throw Exception('Не вдалося видалити налаштування: $error');
    }
  }

  String exportAsJson() => const JsonEncoder.withIndent('  ').convert(_current.toJson());

  Future<void> resetPreferences() async {
    await savePreferences(UserPreferences.defaults());
  }
}
