import 'package:flutter_test/flutter_test.dart';
import 'package:user_preferences_manager/models/user_preferences.dart';

void main() {
  test('UserPreferences serializes and restores all values', () {
    const original = UserPreferences(
      name: 'Test User', email: 'test@example.com', age: 21,
      registrationDate: '2026-12-11', themeMode: 'dark', fontSize: 20,
      language: 'English', compactMode: true, pushNotifications: false,
      emailNotifications: true, soundNotifications: false,
      reminderFrequency: 3, favoriteCategories: ['Work', 'Study'],
    );
    final restored = UserPreferences.fromJson(original.toJson());
    expect(restored.toJson(), original.toJson());
  });

  test('defaults contain valid font size and notification values', () {
    final defaults = UserPreferences.defaults();
    expect(defaults.fontSize, inInclusiveRange(12, 24));
    expect(defaults.reminderFrequency, greaterThan(0));
    expect(defaults.registrationDate, isNotEmpty);
  });
}
